import { expect, test, type Page } from '@playwright/test'
import bundled from '../src/releases.json' with { type: 'json' }
import { github, repository } from '../src/releases'

const api = `https://api.github.com/repos/${repository}`
const snapshot = {
  tag_name: bundled.latest.tag, published_at: bundled.latest.published, draft: false, prerelease: false,
  assets: bundled.latest.assets.map(file => ({ ...file, state: 'uploaded' })),
}
const next = {
  ...snapshot, tag_name: 'v2.9.0', published_at: '2030-02-01T00:00:00Z',
  assets: [
    { name: 'New Build-windows-x86_64.zip', size: 204_000_000, state: 'uploaded' },
    { name: 'New Build-windows-x86_64.zip.sha256', size: 111, state: 'uploaded' },
    { name: 'Incomplete-linux-x86_64.zip', size: 2, state: 'starter' },
  ],
}

function refreshButton(page: Page) {
  return page.getByRole('button', { name: 'Check GitHub for updates' })
}

test('rate limiting preserves the bundled ZIPs, checksums and V2 source tags', async ({ page }) => {
  await page.route(`${api}/**`, r => r.fulfill({ status: 403 }))
  await page.goto('/#download')
  await expect(page.getByRole('status')).toContainText('GitHub couldn’t refresh')
  await expect(page.locator('#download h2')).toBeInViewport()
  const download = `${github}/releases/download/${snapshot.tag_name}/`
  for (const asset of snapshot.assets) {
    await expect(page.locator(`.download-card a[href="${download}${asset.name}"]`)).toHaveCount(1)
  }
  await page.locator('summary').click()
  const rows = page.locator('.history-list li')
  await expect(rows).toHaveCount(bundled.tags.length)
  await expect(rows.filter({ hasText: 'v2.2.2' })).toContainText('Source only')
  await expect(page.getByRole('link', { name: 'Source ZIP for v2.2.2' }))
    .toHaveAttribute('href', `${github}/archive/refs/tags/v2.2.2.zip`)
  await expect(page.locator('.versions button')).toHaveCount(0)
  await expect(page.locator('.versions summary')).toContainText(`(${bundled.tags.length})`)
  expect(bundled.tags.every(tag => tag.startsWith('v2.'))).toBe(true)
})

test('GitHub Latest controls the cards, paginated history includes previews and tags only once', async ({ page }) => {
  const preview = { ...next, tag_name: 'v2.10.0-beta', prerelease: true }
  const draft = { ...next, tag_name: 'v2.11.0', draft: true }
  await page.route(`${api}/**`, async route => {
    const { pathname, searchParams } = new URL(route.request().url())
    if (pathname.endsWith('/latest')) return route.fulfill({ json: next })
    const tags = pathname.endsWith('/tags')
    if (searchParams.get('page') === '2') {
      return route.fulfill({ json: tags
        ? [{ name: 'v1.9.0' }, { name: 'v2.0.0' }, { name: snapshot.tag_name }]
        : [snapshot, { ...snapshot, tag_name: 'v1.8.5' }] })
    }
    await route.fulfill({
      headers: {
        'access-control-expose-headers': 'Link',
        link: `<https://api.github.com${pathname}?per_page=100&page=2>; rel="next"`,
      },
      json: tags ? [{ name: next.tag_name }, { name: 'v2.2.2' }] : [draft, preview, next],
    })
  })
  await page.goto('/')
  await expect(page.locator('.release-meta')).toContainText('Latest v2.9.0')
  const cards = page.locator('.download-grid')
  const link = `${github}/releases/download/v2.9.0/New%20Build-windows-x86_64.zip`
  await expect(cards.locator('.primary')).toHaveAttribute('href', link)
  await expect(cards.locator('.primary')).toContainText('204 MB')
  await expect(cards.locator('.checksum')).toHaveAttribute('href', link + '.sha256')
  await expect(cards).toContainText('No Linux ZIP')
  await expect(cards).toContainText('No macOS ZIP')
  await page.locator('summary').click()
  const rows = page.locator('.history-list li')
  await expect(rows).toHaveCount(5)
  await expect(rows.first()).toContainText('Pre-release')
  await expect(rows.last()).toContainText('v2.0.0')
  await expect(rows.filter({ hasText: /v1\.|v2\.11\.0/ })).toHaveCount(0)
  await expect(rows.filter({ hasText: snapshot.tag_name }).getByRole('link', { name: /for Linux/ })).toHaveCount(1)
})

test('a repository-wide Latest outside V2 leaves the newest stable V2 build on the cards', async ({ page }) => {
  const other = { ...snapshot, tag_name: 'v1.8.5', published_at: '2030-03-01T00:00:00Z' }
  const preview = { ...next, tag_name: 'v2.10.0-beta', published_at: '2030-02-20T00:00:00Z', prerelease: true }
  await page.route(`${api}/**`, route => {
    const path = new URL(route.request().url()).pathname
    if (path.endsWith('/latest')) return route.fulfill({ json: other })
    return route.fulfill({ json: path.endsWith('/tags')
      ? [{ name: other.tag_name }, { name: 'v20.0.0' }, { name: 'nightly' }]
      : [other, preview, snapshot, next] })
  })
  await page.goto('/#versions')
  await expect(page.locator('.release-meta')).toContainText('Latest v2.9.0')
  await expect(page.locator('.version-tag')).toHaveText([preview.tag_name, next.tag_name, snapshot.tag_name])
  await expect(page.locator('.download-grid .primary')).toHaveAttribute('href', /v2\.9\.0/)
  await expect(page.getByRole('status')).toHaveCount(0)
  const cached = await page.evaluate(() => localStorage.getItem('ko:releases:v2'))
  expect(cached).toContain(next.tag_name)
  expect(cached).not.toMatch(/v1\.|v20\.|nightly/)
})

test('previously cached mixed history cannot reappear offline', async ({ page }) => {
  await page.addInitScript(catalog => {
    const mixed = { ...catalog, tags: [...catalog.tags, 'v1.8.5'] }
    const entry = JSON.stringify({ checked: Date.now(), catalog: mixed })
    localStorage.setItem('ko:releases:v1', entry)
    localStorage.setItem('ko:releases:v2', entry)
  }, bundled)
  await page.route(`${api}/**`, route => route.abort())
  await page.goto('/#versions')
  await expect(page.getByRole('status')).toBeVisible()
  await expect(page.locator('.version-tag')).toHaveText(bundled.tags)
  await expect(page.locator('a[href*="v1."]')).toHaveCount(0)
})

test('refreshes a cached catalog at 15 minutes, handles connection loss and retries', async ({ page }) => {
  let version = snapshot
  let online = true
  let checks = 0
  await page.clock.install({ time: new Date('2030-02-02T00:00:00Z') })
  await page.route(`${api}/**`, async route => {
    if (!online) return route.abort()
    const path = new URL(route.request().url()).pathname
    if (path.endsWith('/latest')) {
      checks++
      return route.fulfill({ json: version })
    }
    await route.fulfill({ json: path.endsWith('/tags') ? [{ name: snapshot.tag_name }] : [version, snapshot] })
  })
  await page.goto('/')
  await expect.poll(() => page.evaluate(() => localStorage.length)).toBe(1)
  await page.clock.fastForward('14:00')
  version = next
  await page.reload()
  await expect(page.locator('.release-meta')).toContainText(snapshot.tag_name)
  expect(checks).toBe(1)
  await page.clock.fastForward('01:01')
  await expect(page.locator('.release-meta')).toContainText('Latest v2.9.0')
  expect(checks).toBe(2)

  online = false
  await refreshButton(page).click()
  await expect(page.locator('.release-meta')).toContainText('Saved v2.9.0')
  await expect(page.locator('.download-card .primary')).toHaveAttribute('href', /v2\.9\.0/)
  online = true
  await refreshButton(page).click()
  await expect(page.locator('.release-meta')).toContainText('Latest v2.9.0')
  await expect(page.getByRole('status')).toHaveCount(0)
})

test('a new build is still available when just the history service fails', async ({ page }) => {
  await page.route(`${api}/**`, route => route.request().url().endsWith('/latest')
    ? route.fulfill({ json: next })
    : route.fulfill({ status: 502 }))
  await page.goto('/#versions')
  await expect(page.locator('.release-meta')).toContainText('Latest ' + next.tag_name)
  await expect(page.getByRole('status')).toBeVisible()
  await expect(page.locator('.history-list')).toBeInViewport()
  const rows = page.locator('.history-list li')
  await expect(rows).toHaveCount(bundled.tags.length + 1)
  await expect(rows.filter({ hasText: snapshot.tag_name })).toContainText('Linux')
})
