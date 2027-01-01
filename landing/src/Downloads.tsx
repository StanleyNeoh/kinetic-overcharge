import { useCallback, useEffect, useRef, useState } from 'react'
import { ArrowUpRight, ChevronDown, Download, History, RefreshCw } from 'lucide-react'
import { FaApple, FaLinux, FaWindows } from 'react-icons/fa6'
import { downloads, fetchCatalog, github, isV2Tag, releaseLink, type Catalog, type Release } from './releases'
import bundled from './releases.json'

const icons = { Windows: FaWindows, macOS: FaApple, Linux: FaLinux }
const cacheKey = 'ko:releases:v2'
const refreshAfter = 15 * 60 * 1000
type Saved = { checked: number; catalog: Catalog }

function validRelease(build: Release) {
  return isV2Tag(build?.tag) && Number.isFinite(Date.parse(build.published)) &&
    Array.isArray(build.assets) && build.assets.every(file =>
      typeof file?.name === 'string' && Number.isFinite(file.size) && file.size > 0)
}

function readSaved(): Saved {
  try {
    const saved: Saved = JSON.parse(localStorage.getItem(cacheKey) ?? 'null')
    const catalog = saved?.catalog
    if (Number.isFinite(saved?.checked) && saved.checked <= Date.now() &&
      validRelease(catalog?.latest) && catalog.latest.published >= bundled.latest.published &&
      Array.isArray(catalog.tags) && catalog.tags.every(isV2Tag) &&
      Array.isArray(catalog.releases) && catalog.releases.every(validRelease)) return saved
  } catch { /* Private browsing may block storage. */ }
  return { checked: 0, catalog: bundled }
}

function useCatalog() {
  const [saved, setSaved] = useState(readSaved)
  const [status, setStatus] = useState({ stale: false, savedLatest: !saved.checked })
  const [loading, setLoading] = useState(false)
  const pending = useRef<AbortController | null>(null)
  const refresh = useCallback(async () => {
    if (pending.current) return
    const controller = new AbortController()
    pending.current = controller
    setLoading(true)
    const timeout = window.setTimeout(() => controller.abort(), 10_000)
    try {
      const result = await fetchCatalog(controller.signal, saved.catalog)
      if (pending.current !== controller) return
      const updated = { checked: Date.now(), catalog: result.catalog }
      setSaved(updated)
      setStatus({ stale: result.stale, savedLatest: result.savedLatest })
      if (!result.stale) {
        try { localStorage.setItem(cacheKey, JSON.stringify(updated)) } catch { /* Use memory only. */ }
      }
    } finally {
      window.clearTimeout(timeout)
      if (pending.current === controller) pending.current = null
      setLoading(false)
    }
  }, [saved])

  useEffect(() => {
    const expires = saved.checked + refreshAfter
    const refreshIfVisible = () => { if (!document.hidden) void refresh() }
    const check = () => { if (Date.now() >= expires) refreshIfVisible() }
    const timer = window.setTimeout(refreshIfVisible, Math.max(0, expires - Date.now()))
    document.addEventListener('visibilitychange', check)
    window.addEventListener('online', refresh)
    return () => {
      window.clearTimeout(timer)
      document.removeEventListener('visibilitychange', check)
      window.removeEventListener('online', refresh)
    }
  }, [refresh, saved.checked])
  useEffect(() => () => {
    pending.current?.abort()
    pending.current = null
  }, [])
  return { catalog: saved.catalog, loading, ...status, refresh }
}

function Versions({ catalog }: { catalog: Catalog }) {
  const releases = new Map([catalog.latest, ...catalog.releases].map(r => [r.tag, r]))
  const tags = [...new Set([...catalog.tags, ...releases.keys()])]
  tags.sort((a, b) => b.localeCompare(a, 'en', { numeric: true }))

  return (
    <details className="versions">
      <summary className="flex cursor-pointer items-center gap-3">
        <History size={21} /> Version history <span>({tags.length})</span>
        <ChevronDown className="ml-auto" />
      </summary>
      <ul id="versions" className="history-list" aria-label="Version history" tabIndex={0}>
        {tags.map(tag => {
          const build = releases.get(tag)
          const link = build ? releaseLink(tag) : `${github}/tree/${encodeURIComponent(tag)}`
          return (
            <li key={tag} className="flex flex-wrap items-center gap-x-5 gap-y-2">
              <a href={link} className="version-tag">{tag}<ArrowUpRight size={15} /></a>
              <span>{tag === catalog.latest.tag ? 'Latest' : build ? build.preview ? 'Pre-release' : 'Release' : 'Source only'}</span>
              <div className="ml-auto flex flex-wrap gap-4">
                {build && downloads(build).filter(d => d.url).map(d =>
                  <a key={d.name} href={d.url} aria-label={`Download ${tag} for ${d.name}`}>{d.name}</a>
                )}
                <a href={`${github}/archive/refs/tags/${encodeURIComponent(tag)}.zip`}
                  aria-label={`Source ZIP for ${tag}`}>Source ZIP</a>
              </div>
            </li>
          )
        })}
      </ul>
    </details>
  )
}

export function Downloads() {
  const { catalog, loading, stale, savedLatest, refresh } = useCatalog()
  const { latest } = catalog
  const date = new Date(latest.published).toLocaleDateString('en-GB', {
    day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC',
  })

  return (
    <section id="download" className="band download-band" aria-labelledby="download-title">
      <div className="shell">
        <div className="section-head">
          <h2 className="section-title" id="download-title">Download the game</h2>
          <div className="release-meta flex flex-wrap items-center gap-4" aria-live="polite">
            <span>{savedLatest ? 'Saved' : 'Latest'} {latest.tag}</span>
            <time dateTime={latest.published}>{date}</time>
            <a href={releaseLink(latest.tag)} className="text-link">Release notes <ArrowUpRight /></a>
            <button className="refresh" onClick={refresh} disabled={loading}
              aria-label="Check GitHub for updates" title="Check GitHub for updates">
              <RefreshCw size={16} className={loading ? 'animate-spin' : ''} />
            </button>
          </div>
        </div>
        {stale && <p role="status" className="stale">
          GitHub couldn’t refresh all versions. Some details are saved. <a href={`${github}/releases/latest`} className="text-link">Check GitHub <ArrowUpRight /></a>
        </p>}
        <p>Extract the entire ZIP and keep the files together. For multiplayer, use the same build as your friends.</p>
        <div className="download-grid grid gap-5 md:grid-cols-3">
          {downloads(latest).map(({ name, architecture, size, url, checksum, launch }) => {
            const Icon = icons[name]
            return (
              <div key={name} className="download-card">
                <div className="flex items-center gap-4">
                  <Icon size={35} />
                  <div><h3>{name}</h3><p>{architecture}</p></div>
                </div>
                {url && size ?
                  <a href={url} className="action primary">
                    <Download size={18} strokeWidth={2.5} /> Download ZIP <span>{Math.round(size / 1e6)} MB</span>
                    <span className="sr-only"> for {name}, {latest.tag}</span>
                  </a> :
                  <a href={releaseLink(latest.tag)} className="text-link">Check release assets <ArrowUpRight /></a>}
                {url ? <p>Run <code>{launch}</code></p> : <p>No {name} ZIP in this release.</p>}
                {url && name === 'macOS' && <p>Ad hoc signed, without Apple notarization.</p>}
                {checksum && <a className="text-link checksum" href={checksum} aria-label={`${name} SHA-256 checksum`}>SHA-256 checksum</a>}
              </div>
            )
          })}
        </div>
        <Versions catalog={catalog} />
      </div>
    </section>
  )
}
