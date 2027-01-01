import { useEffect, useLayoutEffect, useRef, useState } from 'react'
import { ArrowLeft, ArrowRight, ArrowUpRight, ChevronLeft, ChevronRight, Maximize2, Play, RefreshCw, X } from 'lucide-react'
import { media, type MediaItem } from './media'
import { useClipPlayback } from './useClipPlayback'

export type Viewer = { items: MediaItem[]; index: number }
const filters = ['All', 'Gameplay', 'Concept art', 'Screenshots'] as const

export function Gallery({ open }: { open: (viewer: Viewer) => void }) {
  const [filter, setFilter] = useState<typeof filters[number]>('All')
  const rail = useRef<HTMLDivElement>(null)
  const [bounds, setBounds] = useState({ first: true, last: false })
  const items = filter === 'All' ? media : media.filter(item => item.kind === filter)

  useEffect(() => {
    const el = rail.current!
    const measure = () => {
      const { scrollLeft, scrollWidth, clientWidth } = el
      setBounds({ first: scrollLeft <= 2, last: scrollWidth - clientWidth - scrollLeft <= 2 })
    }
    const observer = new ResizeObserver(measure)
    el.scrollTo({ left: 0, behavior: 'instant' })
    measure()
    observer.observe(el)
    el.addEventListener('scroll', measure, { passive: true })
    return () => {
      el.removeEventListener('scroll', measure)
      observer.disconnect()
    }
  }, [filter])

  function move(direction: number) {
    const el = rail.current!
    const distance = el.children[1].getBoundingClientRect().left - el.children[0].getBoundingClientRect().left
    const count = Math.max(1, Math.round(el.clientWidth / distance))
    el.scrollBy({ left: distance * direction * count })
  }

  return (
    <section id="media" aria-labelledby="media-title" className="media-section">
      <div className="shell">
        <div className="gallery-heading flex items-center">
          <h2 className="section-title" id="media-title">Media</h2>
          <div className="filters flex items-center gap-6" role="group" aria-label="Filter media">
            {filters.map(kind => (
              <button key={kind} aria-pressed={filter === kind} onClick={() => setFilter(kind)}>{kind}</button>
            ))}
          </div>
          <div className="rail-controls ml-auto flex gap-2">
            <button className="square" aria-label="Previous media" disabled={bounds.first} onClick={() => move(-1)}><ArrowLeft /></button>
            <button className="square" aria-label="Next media" disabled={bounds.last} onClick={() => move(1)}><ArrowRight /></button>
          </div>
        </div>
        <div className={`media-rail flex overflow-x-auto ${filter === 'Gameplay' ? 'two-clips' : ''}`} ref={rail}>
          {items.map((item, index) => (
            <button className="media-tile group relative isolate shrink-0 overflow-hidden"
              key={item.image} onClick={() => open({ items, index })}>
              <img src={item.thumbnail ?? item.image} alt="" className="absolute inset-0 size-full object-cover"
                loading={index < 4 ? 'eager' : 'lazy'} />
              <span className="sr-only">{item.video ? 'Play' : 'View'} </span>
              <span className="tile-title">{item.title}</span>
              {item.video ? <>
                <span className="play-icon"><Play size={20} fill="currentColor" /></span>
                <span className="duration">{item.duration}</span>
              </> : <Maximize2 className="enlarge" size={18} />}
              <span className="sr-only"> — {item.kind}</span>
            </button>
          ))}
        </div>
      </div>
    </section>
  )
}

type ViewerProps = { viewer: Viewer; change: (viewer: Viewer | null) => void }

export function MediaViewer({ viewer: { items, index }, change }: ViewerProps) {
  const dialog = useRef<HTMLDialogElement>(null)
  const item = items[index]
  const clipsOnly = items.every(i => i.video)

  useLayoutEffect(() => {
    const el = dialog.current!
    el.showModal()
    return () => el.close()
  }, [])

  const { video, playback, retry } = useClipPlayback(item)
  const direct = item.video && (
    <a className={playback.status === 'failed' ? 'action primary' : 'text-link'}
      href={item.mobile} target="_blank" rel="noopener noreferrer"
      onClick={() => video.current?.pause()}>Play directly <ArrowUpRight size={16} /></a>
  )

  function playManually() {
    const player = video.current
    if (player) void player.play().catch(() => player.focus())
  }

  function move(to: number) {
    change({ items, index: (to + items.length) % items.length })
  }

  return (
    <dialog ref={dialog} aria-labelledby="viewer-title" aria-describedby="viewer-description"
      onCancel={() => change(null)}
      onClick={event => { if (event.target === dialog.current) change(null) }}
      onKeyDown={event => {
        if (event.target instanceof HTMLVideoElement) return
        if (event.key === 'ArrowLeft') move(index - 1)
        if (event.key === 'ArrowRight') move(index + 1)
      }}>
      <div className="viewer-content">
        <div className="flex items-center gap-4">
          <span className="eyebrow flex items-center gap-2"><span className="slashes" />{item.kind}</span>
          <span className="viewer-count">{index + 1} / {items.length}</span>
          <button className="square ml-auto" aria-label="Close viewer" onClick={() => change(null)}><X /></button>
        </div>
        <div className="viewer-image relative grid place-items-center">
          {item.video ? <>
            <video ref={video} poster={item.image} controls playsInline preload="metadata" aria-label={item.title}
              onEnded={() => { if (clipsOnly && index === 0) move(1) }}>
              <track key={item.captions} kind="captions" label="English" srcLang="en" src={item.captions} />
            </video>
            {playback.status === 'recovering' && <p role="status" className="playback-notice">Loading the full clip…</p>}
            {playback.status === 'failed' && <div className="playback-notice">
              <p role="alert">Couldn’t load the embedded video.</p>
              {direct}
              <button className="text-link" onClick={retry}><RefreshCw size={15} />Retry playback</button>
            </div>}
          </> : <img src={item.image} alt={item.description} />}
        </div>
        {item.video && playback.status === 'manual' && <div className="playback-help">
          <button className="action primary" onClick={playManually}><Play fill="currentColor" />Play video</button>
          {direct}
        </div>}
        {item.video && playback.status === 'failed' && <details className="playback-details">
          <summary>Playback details</summary>
          {playback.details.map(line => <p key={line}>{line}</p>)}
        </details>}
        <div className="viewer-footer flex items-center gap-4">
          <div aria-live="polite" className="mr-auto">
            <h3 id="viewer-title">{item.title}</h3>
            <p id="viewer-description">{item.description}</p>
          </div>
          {clipsOnly ? <div className="filters flex gap-5" role="group" aria-label="Choose clip">
            {['Flight', 'Battle'].map((name, i) => (
              <button key={name} aria-pressed={i === index} onClick={() => move(i)}>{name}</button>
            ))}
          </div> : <div className="flex gap-2">
            <button className="square" aria-label="Previous item" onClick={() => move(index - 1)}><ChevronLeft /></button>
            <button className="square" aria-label="Next item" onClick={() => move(index + 1)}><ChevronRight /></button>
          </div>}
        </div>
      </div>
    </dialog>
  )
}
