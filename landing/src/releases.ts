export const repository = 'StanleyNeoh/kinetic-overcharge'
export const github = `https://github.com/${repository}`
const api = `https://api.github.com/repos/${repository}`

export type Asset = { name: string; size: number }
export type Release = { tag: string; published: string; preview: boolean; assets: Asset[] }
export type Catalog = { latest: Release; releases: Release[]; tags: string[] }
type GithubRelease = {
  tag_name: string
  draft: boolean
  prerelease: boolean
  published_at: string
  assets: (Asset & { state: string })[]
}

export function isV2Tag(tag: unknown): tag is string {
  return typeof tag === 'string' && /^v?2\.\d/i.test(tag)
}

function release(data: GithubRelease): Release {
  if (typeof data.tag_name !== 'string' || !data.tag_name || data.draft ||
    !Number.isFinite(Date.parse(data.published_at)) || !Array.isArray(data.assets)) {
    throw new Error('Incomplete release')
  }
  return {
    tag: data.tag_name, published: data.published_at, preview: data.prerelease,
    assets: data.assets.filter(a => a.state === 'uploaded' && typeof a.name === 'string' &&
      Number.isFinite(a.size) && a.size > 0)
      .map(({ name, size }) => ({ name, size })),
  }
}

async function get(path: string, signal: AbortSignal) {
  const response = await fetch(`${api}/${path}`, { signal, credentials: 'omit' })
  if (!response.ok) throw new Error(`GitHub returned ${response.status}`)
  return response
}

async function pages<T>(path: 'releases' | 'tags', signal: AbortSignal): Promise<T[]> {
  const entries: T[] = []
  for (let page = 1; ; page++) {
    const response = await get(`${path}?per_page=100&page=${page}`, signal)
    const results: T[] = await response.json()
    if (!Array.isArray(results)) throw new Error('Invalid GitHub response')
    entries.push(...results)
    if (!response.headers.get('link')?.includes('rel="next"')) return entries
  }
}

// Prefer GitHub's designated Latest within V2. When a different major version
// holds that designation, use the most recently published stable V2 release.
export async function fetchCatalog(signal: AbortSignal, saved?: Catalog) {
  const [current, releases, tags] = await Promise.allSettled([
    get('releases/latest', signal).then(async response => {
      const data: GithubRelease = await response.json()
      if (data.prerelease || data.draft) throw new Error('Unexpected unpublished or preview release')
      return isV2Tag(data.tag_name) ? release(data) : undefined
    }),
    pages<GithubRelease>('releases', signal).then(list =>
      list.filter(r => isV2Tag(r.tag_name) && !r.draft && r.published_at).map(release)),
    pages<{ name: string }>('tags', signal).then(list => list.map(tag => tag.name).filter(isV2Tag)),
  ])
  const history = releases.status === 'fulfilled' ? releases.value : saved?.releases ?? []
  let selected = current.status === 'fulfilled' ? current.value : undefined
  if (!selected && current.status === 'fulfilled' && releases.status === 'fulfilled') {
    selected = history.filter(r => !r.preview)
      .sort((a, b) => Date.parse(b.published) - Date.parse(a.published))[0]
  }
  const stale = !selected || releases.status === 'rejected' || tags.status === 'rejected'
  const latest = selected ?? history.find(r => r.tag === saved?.latest.tag) ?? saved?.latest
  if (!latest || (!saved && stale)) throw new Error('Could not refresh the complete V2 catalog')
  const catalog: Catalog = {
    latest,
    releases: history.filter(r => r.tag !== latest.tag),
    tags: tags.status === 'fulfilled' ? tags.value : saved?.tags ?? [],
  }
  if (saved && releases.status === 'rejected' && latest.tag !== saved.latest.tag) {
    catalog.releases.unshift(saved.latest)
  }
  return { catalog, stale, savedLatest: !selected }
}

export const releaseLink = (tag: string) => `${github}/releases/tag/${encodeURIComponent(tag)}`
export const assetLink = (tag: string, file: string) =>
  `${github}/releases/download/${encodeURIComponent(tag)}/${encodeURIComponent(file)}`

export const systems = [
  { name: 'Windows', suffix: '-windows-x86_64.zip', architecture: 'x86-64', launch: 'KineticOverchargeV2.exe' },
  { name: 'macOS', suffix: '-macos-universal.zip', architecture: 'Intel + Apple silicon', launch: 'Kinetic Overcharge V2.app' },
  { name: 'Linux', suffix: '-linux-x86_64.zip', architecture: 'x86-64', launch: './KineticOverchargeV2.x86_64' },
] as const

export function downloads(build: Release) {
  return systems.map(system => {
    const asset = build.assets.find(file => file.name.toLowerCase().endsWith(system.suffix))
    const checksum = asset && build.assets.find(file => file.name === asset.name + '.sha256')
    return {
      ...system, size: asset?.size,
      url: asset && assetLink(build.tag, asset.name),
      checksum: checksum && assetLink(build.tag, checksum.name),
    }
  })
}
