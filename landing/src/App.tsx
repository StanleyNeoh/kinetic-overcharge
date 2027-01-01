import { useEffect, useRef, useState } from 'react'
import { ArrowUp, Download, Menu, Play, X } from 'lucide-react'
import { FaApple, FaGithub, FaLinux, FaWindows } from 'react-icons/fa6'
import favicon from '../../v2/game/kinetic.svg'
import { Downloads } from './Downloads'
import { Arenas, GameModes, Pilots } from './FieldGuide'
import { Gallery, MediaViewer, type Viewer } from './Gallery'
import { gameplay, pilots } from './media'
import { github } from './releases'

const navigation = [
  ['overview', 'Overview'], ['media', 'Media'], ['modes', 'Game modes'],
  ['pilots', 'Pilots'], ['arenas', 'Arenas'],
]

function Brand() {
  return (
    <a className="brand flex items-center gap-2.5" href="#overview" aria-label="Kinetic Overcharge home">
      <svg viewBox="0 0 52 46" width="50" height="44" fill="currentColor" aria-hidden="true">
        <path d="M25 2H45L30 17H47L15 45L24 24H11Z" />
        <path d="M4 9H18L15 14H1L6 11.5ZM2 17H13L10 22H0L5 19.5ZM3 25H16L19 30H2L7 27.5Z" />
      </svg>
      <span>Kinetic<br />Overcharge</span>
    </a>
  )
}

function Header() {
  const [menuOpen, setMenuOpen] = useState(false)
  const [active, setActive] = useState('overview')
  const menuButton = useRef<HTMLButtonElement>(null)

  useEffect(() => {
    if (menuOpen) document.querySelector<HTMLAnchorElement>('#main-nav a')?.focus({ preventScroll: true })
  }, [menuOpen])

  useEffect(() => {
    const sections = document.querySelectorAll('main > section[id]')
    function trackScroll() {
      let id = 'overview'
      for (const section of sections) {
        if (section.getBoundingClientRect().top <= 120) id = section.id
      }
      setActive(id)
    }
    trackScroll()
    window.addEventListener('scroll', trackScroll, { passive: true })
    return () => window.removeEventListener('scroll', trackScroll)
  }, [])

  return (
    <header className="site-header sticky top-0 z-30" onKeyDown={event => {
      if (event.key === 'Escape' && menuOpen) {
        setMenuOpen(false)
        menuButton.current?.focus()
      }
    }} onBlur={event => {
      if (!event.currentTarget.contains(event.relatedTarget)) setMenuOpen(false)
    }}>
      <div className="shell flex h-full items-center justify-between" onClick={event => {
        if ((event.target as Element).closest('a')) setMenuOpen(false)
      }}>
        <Brand />
        <nav aria-label="Main" id="main-nav" className={menuOpen ? 'main-nav is-open' : 'main-nav'}>
          {navigation.map(([id, label]) => (
            <a key={id} href={`#${id}`} aria-current={active === id ? 'location' : undefined}>{label}</a>
          ))}
        </nav>
        <div className="flex items-center gap-5 lg:gap-7">
          <a className="repo-link hidden lg:block" href={github} aria-label="View source on GitHub">
            <FaGithub size={24} aria-hidden="true" />
          </a>
          <a className="action primary header-download" href="#download">
            <Download size={18} strokeWidth={2.5} /> Download
          </a>
          <button className="nav-toggle" aria-expanded={menuOpen} aria-controls="main-nav" ref={menuButton}
            onClick={() => setMenuOpen(!menuOpen)} aria-label={menuOpen ? 'Close menu' : 'Open menu'}>
            {menuOpen ? <X /> : <Menu />}
          </button>
        </div>
      </div>
    </header>
  )
}

function Hero({ pilot, select, watch }: { pilot: number; select: (i: number) => void; watch: () => void }) {
  return (
    <section id="overview" aria-labelledby="title" className="hero relative isolate overflow-hidden">
      <div className="hero-art absolute inset-0 -z-10" aria-hidden="true">
        {pilots.map((p, i) => (
          <img key={p.id} src={i === pilot ? p.art : p.portrait} alt="" fetchPriority={i === pilot ? 'high' : 'low'}
            className={i === pilot ? 'is-active' : ''} />
        ))}
      </div>
      <div className="shell hero-inner relative flex flex-col justify-center">
        <div className="hero-copy">
          <p className="eyebrow flex items-center gap-3"><span className="slashes" /> First-person arena shooter</p>
          <h1 id="title" aria-label="Kinetic Overcharge V2">
            <span>Kinetic <b>V2</b></span>
            <span>Overcharge</span>
          </h1>
          <p className="hero-intro">
            Dive to build speed, grapple around corners and fight in midair.
            Race solo or battle in teams of up to four.
          </p>
          <div className="hero-actions flex items-center gap-4">
            <a className="action primary" href="#download"><Download strokeWidth={2.5} /> Download now</a>
            <button className="action outline-action" onClick={watch}><Play fill="currentColor" /> Watch gameplay</button>
          </div>
          <div className="platforms flex items-center">
            <span><FaWindows />Windows</span><span><FaApple />macOS</span><span><FaLinux />Linux</span>
          </div>
        </div>
        <div className="pilot-switch flex items-center" role="group" aria-label="Featured pilot artwork">
          <div className="featured-name" aria-live="polite">
            <strong>{pilots[pilot].name}</strong>
            <span>{pilots[pilot].role}</span>
          </div>
          {pilots.map((p, i) => (
            <button key={p.id} onClick={() => select(i)} aria-label={`Show ${p.name} artwork`}
              aria-pressed={pilot === i} className={`pilot-thumb ${p.id}`}>
              <img src={p.portrait} alt="" />
            </button>
          ))}
        </div>
      </div>
    </section>
  )
}

export default function App() {
  const [pilot, setPilot] = useState(0)
  const [viewer, setViewer] = useState<Viewer | null>(null)
  const watch = (index: number) => setViewer({ items: gameplay, index })

  useEffect(() => {
    // A bookmark can arrive before React has rendered the target section.
    const target = document.getElementById(location.hash.slice(1))
    const history = target?.closest('details')
    if (history) history.open = true
    if (target) target.scrollIntoView({ behavior: 'instant' })
  }, [])

  return (
    <>
      <link rel="icon" href={favicon} />
      <a className="skip-link" href="#main">Skip to content</a>
      <Header />
      <main id="main">
        <Hero pilot={pilot} select={setPilot} watch={() => watch(0)} />
        <Gallery open={setViewer} />
        <GameModes watch={watch} />
        <Pilots pilot={pilot} select={setPilot} open={setViewer} />
        <Arenas />
        <Downloads />
      </main>
      <footer>
        <div className="shell flex flex-wrap items-center justify-between gap-x-8 gap-y-6">
          <Brand />
          <div className="flex flex-wrap gap-x-7 gap-y-3">
            <a href={github}><FaGithub /> GitHub</a>
            <a href={`${github}/blob/master/v2/game/README.md#play`}>Play guide</a>
            <a href="#versions">Version history</a>
            <a href="#overview">Back to top <ArrowUp size={16} /></a>
          </div>
        </div>
      </footer>
      {viewer && <MediaViewer viewer={viewer} change={setViewer} />}
    </>
  )
}
