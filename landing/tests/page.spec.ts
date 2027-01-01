import { test, expect } from '@playwright/test'
import AxeBuilder from '@axe-core/playwright'

test.beforeEach(async ({ page }) => {
  // Page checks use the offline catalog. No release or download is contacted.
  await page.route('https://api.github.com/**', route => route.fulfill({ status: 503 }))
  await page.goto('/')
  await expect(page.getByRole('heading', { name: 'Kinetic Overcharge V2' })).toBeVisible()
})

test('pilot selection, modes and all ten arena comparisons', async ({ page }) => {
  const pilot = page.locator('#pilots h3')
  await page.getByRole('button', { name: 'Show Iris Vale artwork' }).click()
  await expect(pilot).toHaveText('Iris Vale')
  await page.getByRole('button', { name: 'View equipment art' }).click()
  await expect(page.getByRole('dialog')).toHaveAccessibleName('Marksman rifle')
  await page.getByRole('button', { name: 'Next item' }).click()
  await expect(page.getByRole('dialog')).toHaveAccessibleName('Mirage')
  await page.keyboard.press('Escape')
  await page.getByRole('button', { name: 'Select Bram Ward' }).click()
  await expect(page.getByRole('button', { name: 'Show Bram Ward artwork' })).toHaveAttribute('aria-pressed', 'true')
  await page.getByRole('button', { name: 'Rogue', exact: true }).click()
  await expect(pilot).toHaveText('Ren Calder')

  await expect(page.locator('#modes dt')).toHaveCount(5)
  await page.locator('#modes').getByRole('button', { name: /Play Battle/ }).click()
  await expect(page.getByRole('dialog')).toHaveAccessibleName(/Battle/)
  await page.keyboard.press('Escape')
  await page.getByRole('button', { name: 'Pursuit' }).click()
  await expect(page.locator('#modes')).toContainText('Intercept')
  await page.getByRole('button', { name: 'Solo flight' }).click()
  await expect(page.locator('#modes')).toContainText('Time Trial')
  await expect(page.locator('#modes').getByRole('button', { name: /Play Flight/ })).toBeVisible()

  const area = page.locator('#arenas')
  const arenas = area.getByRole('group', { name: 'Select arena' }).getByRole('button')
  await expect(arenas).toHaveCount(10)
  const image = area.locator('.feature-image')
  for (const button of await arenas.all()) {
    await button.click()
    await expect(area.locator('h3')).toHaveText(await button.textContent() ?? '')
    for (const name of ['In game', 'Concept art']) {
      await area.getByRole('button', { name }).click()
      await expect(image).toHaveAttribute('src', name === 'In game' ? /\.jpg$/ : /\.webp$/)
      await image.evaluate((img: HTMLImageElement) => img.decode())
    }
  }
  await area.getByRole('button', { name: 'Next arena' }).click()
  await expect(area.locator('h3')).toHaveText('Overcharge')
  await area.getByRole('button', { name: 'Previous arena' }).click()
  await expect(area.locator('h3')).toHaveText('Neon District')
})

test('media filters, horizontal paging and keyboard viewer navigation', async ({ page }) => {
  const gallery = page.locator('#media')
  const tiles = gallery.locator('.media-tile')
  await expect(tiles).toHaveCount(38)
  await tiles.locator('img').evaluateAll(async images => {
    await Promise.all(images.map(el => {
      const image = el as HTMLImageElement
      image.loading = 'eager'
      return image.decode()
    }))
  })
  await gallery.getByRole('button', { name: 'Next media' }).click()
  await expect(gallery.getByRole('button', { name: 'Previous media' })).toBeEnabled()
  await gallery.getByRole('button', { name: 'Screenshots', exact: true }).click()
  await expect(tiles).toHaveCount(10)
  await expect(gallery.getByRole('button', { name: 'Previous media' })).toBeDisabled()
  await gallery.getByRole('button', { name: 'Concept art', exact: true }).click()
  await expect(tiles).toHaveCount(26)
  await tiles.first().focus()
  await page.keyboard.press('Enter')
  const dialog = page.getByRole('dialog')
  await expect(dialog).toHaveAccessibleName('Overcharge')
  await page.keyboard.press('ArrowRight')
  await expect(dialog).toHaveAccessibleName('The pilots')
  await page.keyboard.press('ArrowLeft')
  await expect(dialog).toHaveAccessibleName('Overcharge')
  await page.keyboard.press('Escape')
  await expect(dialog).toHaveCount(0)
  await expect(tiles.first()).toBeFocused()
  await gallery.getByRole('button', { name: 'Gameplay', exact: true }).click()
  await expect(tiles).toHaveCount(2)
  await expect(gallery.getByRole('button', { name: 'Next media' })).toBeDisabled()
})

test('plays the real flight and battle recordings on demand', async ({ page }) => {
  expect(await page.locator('video').count()).toBe(0)
  await page.getByRole('button', { name: 'Watch gameplay' }).click()
  const video = page.locator('dialog video')
  const playTime = () => video.evaluate((v: HTMLVideoElement) => v.currentTime)
  const captions = async () => {
    await video.evaluate((v: HTMLVideoElement) => { v.textTracks[0].mode = 'showing' })
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.textTracks[0].cues?.length ?? 0)).toBeGreaterThan(0)
  }
  await expect.poll(playTime).toBeGreaterThan(0)
  await captions()
  expect(await video.evaluate((v: HTMLVideoElement) => [v.videoWidth, v.videoHeight])).toEqual([1280, 720])
  expect(await video.evaluate((v: HTMLVideoElement) => v.duration)).toBeCloseTo(14, 1)
  await video.evaluate((v: HTMLVideoElement) => { v.currentTime = v.duration - 0.25 })
  await expect(page.getByRole('dialog')).toHaveAccessibleName(/Battle/)
  await expect.poll(playTime).toBeGreaterThan(0)
  await captions()
  expect(await video.evaluate((v: HTMLVideoElement) => v.duration)).toBeCloseTo(18, 1)
  await page.getByRole('button', { name: 'Flight', exact: true }).click()
  await expect(video).toHaveAttribute('src', /flight-.*\.mp4$/)
  await page.getByRole('button', { name: 'Close viewer' }).click()
  await expect(page.locator('video')).toHaveCount(0)
})

test.describe('phone playback', () => {
  test.use({ viewport: { width: 390, height: 844 }, hasTouch: true })

  test('plays both smaller recordings inline and keeps the player on rotation', async ({ page }) => {
    await page.getByRole('button', { name: 'Watch gameplay' }).tap()
    const video = page.locator('dialog video')
    await expect(video).toHaveAttribute('src', /flight-mobile-.*\.mp4$/)
    await expect(video).toHaveAttribute('playsinline', '')
    await expect(video).toHaveJSProperty('controls', true)
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
    await expect(video).toHaveJSProperty('videoWidth', 960)
    await video.evaluate((v: HTMLVideoElement) => { v.currentTime = 5 })
    await page.setViewportSize({ width: 844, height: 390 })
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(5)
    await page.getByRole('button', { name: 'Battle', exact: true }).tap()
    await expect(video).toHaveAttribute('src', /battle-mobile-.*\.mp4$/)
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
    await expect(video).toHaveJSProperty('videoHeight', 540)
    await expect(page.getByRole('alert')).toHaveCount(0)
  })

  test('switches to the alternate recording if the first stream fails', async ({ page }) => {
    await page.route('**/flight-mobile-*.mp4', route => route.fulfill({ status: 503 }))
    await page.getByRole('button', { name: 'Watch gameplay' }).tap()
    const video = page.locator('dialog video')
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
    await expect(video).toHaveJSProperty('videoWidth', 1280)
    await expect(page.getByRole('alert')).toHaveCount(0)
  })

  test('recovers broken streams inline with captions and no range request', async ({ page }) => {
    await page.route('**/flight-*.mp4', route => route.request().resourceType() === 'fetch'
      ? route.continue() : route.fulfill({ status: 503 }))
    const fallback = page.waitForRequest(req => req.url().endsWith('.mp4') && req.resourceType() === 'fetch')
    await page.getByRole('button', { name: 'Watch gameplay' }).tap()
    expect((await fallback).headers().range).toBeUndefined()
    const video = page.locator('dialog video')
    await expect(video).toHaveAttribute('src', /^blob:/)
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
    await video.evaluate((v: HTMLVideoElement) => { v.textTracks[0].mode = 'showing' })
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.textTracks[0].cues?.length)).toBe(5)
    await expect(page.getByRole('alert')).toHaveCount(0)
    await page.getByRole('button', { name: 'Battle', exact: true }).tap()
    await expect(video).toHaveAttribute('src', /battle-mobile-.*\.mp4$/)
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
  })

  for (const rejection of ['NotAllowedError', 'NotSupportedError']) {
    test(`keeps the same playable clip after play() rejects with ${rejection}`, async ({ page }) => {
      await page.evaluate(name => {
        const original = HTMLMediaElement.prototype.play
        HTMLMediaElement.prototype.play = function () {
          HTMLMediaElement.prototype.play = original
          return Promise.reject(new DOMException('Start rejected', name))
        }
      }, rejection)
      await page.getByRole('button', { name: 'Watch gameplay' }).tap()
      const dialog = page.getByRole('dialog')
      const video = dialog.locator('video')
      const manual = dialog.getByRole('button', { name: 'Play video', exact: true })
      await expect(manual).toBeVisible()
      await expect(video).toHaveJSProperty('controls', true)
      await expect(video).toHaveJSProperty('paused', true)
      await expect(video).toHaveAttribute('src', /flight-mobile-.*\.mp4$/)
      await expect(dialog.getByRole('link', { name: 'Play directly' })).toHaveAttribute('href',
        await video.evaluate((v: HTMLVideoElement) => v.getAttribute('src')!))
      await manual.tap()
      await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
      await expect(manual).toHaveCount(0)
      await expect(dialog.getByRole('alert')).toHaveCount(0)
    })
  }

  test('switching clips cancels pending recovery', async ({ page }) => {
    await page.route('**/flight-*.mp4', route => route.fulfill({ status: 503 }))
    await page.evaluate(() => {
      const original = window.fetch
      window.fetch = (input, init) => {
        if (!String(input).endsWith('.mp4')) return original(input, init)
        return new Promise((_, reject) => init?.signal?.addEventListener('abort', () => {
          dispatchEvent(new Event('recovery-cancelled'))
          reject(init.signal?.reason)
        }))
      }
    })
    await page.getByRole('button', { name: 'Watch gameplay' }).tap()
    await expect(page.getByRole('dialog').getByRole('status')).toBeVisible()
    const cancelled = page.evaluate(() => new Promise<void>(resolve =>
      addEventListener('recovery-cancelled', () => resolve(), { once: true })))
    await page.getByRole('button', { name: 'Battle', exact: true }).tap()
    await cancelled
    const video = page.locator('dialog video')
    await expect(video).toHaveAttribute('src', /battle-mobile-.*\.mp4$/)
    await expect.poll(() => video.evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
    await expect(page.getByRole('alert')).toHaveCount(0)
  })

  test('retries without leaving the page after a connection failure', async ({ page }) => {
    await page.route('**/*.mp4', route => route.fulfill({ status: 503 }))
    await page.locator('#media').getByRole('button', { name: /Play Flight/ }).tap()
    const dialog = page.getByRole('dialog')
    await expect(dialog.getByRole('alert')).toContainText('Couldn’t load')
    await expect(dialog.getByRole('link', { name: 'Play directly' })).toHaveAttribute('href', /flight-mobile-.*\.mp4$/)
    await dialog.getByText('Playback details').tap()
    await expect(dialog.getByText('Full file — HTTP 503')).toBeVisible()
    await page.unroute('**/*.mp4')
    await dialog.getByRole('button', { name: 'Retry playback' }).tap()
    await expect.poll(() => dialog.locator('video').evaluate((v: HTMLVideoElement) => v.currentTime)).toBeGreaterThan(0)
    await expect(dialog.getByRole('alert')).toHaveCount(0)
    await expect(dialog.getByText('Playback details')).toHaveCount(0)
  })

  test('reports a non-video response and links to the selected clip outside the viewer', async ({ page }) => {
    await page.route('**/*.mp4', route => route.fulfill({ contentType: 'text/html', body: '<p>Offline</p>' }))
    await page.locator('#modes').getByRole('button', { name: /Play Battle/ }).tap()
    const dialog = page.getByRole('dialog')
    const direct = dialog.getByRole('link', { name: 'Play directly' })
    await expect(direct).toHaveAttribute('href', /battle-mobile-.*\.mp4$/)
    await expect(direct).toHaveAttribute('target', '_blank')
    await dialog.getByText('Playback details').tap()
    await expect(dialog.getByText(/server returned a web page/)).toBeVisible()
    await dialog.getByRole('button', { name: 'Flight', exact: true }).tap()
    await expect(direct).toHaveAttribute('href', /flight-mobile-.*\.mp4$/)
  })
})

test('navigation, downloads and the gallery fit small screens', async ({ page }) => {
  for (const width of [320, 390, 768, 1024, 1920]) {
    await page.setViewportSize({ width, height: 800 })
    expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(width)
  }
  await page.setViewportSize({ width: 360, height: 740 })
  const menu = page.getByRole('button', { name: 'Open menu' })
  await menu.focus()
  await page.keyboard.press('Enter')
  await expect(page.getByRole('link', { name: 'Overview' })).toBeFocused()
  await page.keyboard.press('Escape')
  await expect(menu).toBeFocused()
  await menu.click()
  await page.getByRole('button', { name: 'Close menu' }).click()
  await expect(menu).toHaveAttribute('aria-expanded', 'false')
  await menu.click()
  await page.getByRole('navigation').getByRole('link', { name: 'Media' }).click()
  await expect(page).toHaveURL(/#media$/)
  await expect(menu).toHaveAttribute('aria-expanded', 'false')
  await page.getByRole('link', { name: 'Download', exact: true }).click()
  await expect(page).toHaveURL(/#download$/)
  await expect(page.locator('#download h2')).toBeInViewport()
  await page.getByRole('link', { name: 'Version history' }).click()
  await expect(page.getByRole('list', { name: 'Version history' })).toBeInViewport()
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBe(360)
})

test('no automated WCAG A or AA violations on the page or in the image viewer', async ({ page }) => {
  const scan = async () => {
    const { violations } = await new AxeBuilder({ page })
      .withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa']).analyze()
    expect(violations.map(v => ({ id: v.id, failures: v.nodes.map(n => n.target) }))).toEqual([])
  }
  await page.locator('summary').click()
  await scan()
  await page.locator('#media').getByRole('button', { name: 'View Overcharge — Concept art' }).click()
  await scan()
})
