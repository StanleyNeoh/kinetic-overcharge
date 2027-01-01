import { useState } from 'react'
import { Check, ChevronLeft, ChevronRight, Crosshair, Images, Play, Route, Wind } from 'lucide-react'
import type { Viewer } from './Gallery'
import { arenas, gameplay, pilots, trio } from './media'

const modes = [
  {
    name: 'Team combat', clip: 1, image: gameplay[1].image, alt: 'A first-person skirmish in Neon District.',
    intro: 'Play online with up to eight pilots in two teams. Invite friends or fill empty slots with bots.',
    rules: [
      ['King of the Hill', 'Score a point for each second your team holds the hill uncontested.'],
      ['Capture the Hammer', 'Steal the enemy hammer and run or throw it home. The carrier loses flight.'],
      ['Deathmatch', 'Race the clock for the most eliminations. Respawn after three seconds.'],
      ['Last Team Standing', 'Protect your shared pool of respawns and outlast the other team.'],
      ['Elimination', 'One life per round. The first team to win five rounds takes the match.'],
    ],
  },
  {
    name: 'Pursuit', image: arenas[1].painting, alt: arenas[1].alt,
    intro: 'One pilot hunts. The other tries to stay out of reach. Both keep their full loadout, but only a catch scores.',
    rules: [
      ['Escape', 'Drop into a dive or slip under a bridge. Use a wall run to carry your speed through a tight turn.'],
      ['Intercept', 'Aim for the exit of your rival’s turn. Close the gap and get near enough to tag them.'],
    ],
  },
  {
    name: 'Solo flight', clip: 0, image: gameplay[0].image, alt: 'Approaching a Time Trial gate near the waterfalls on Freefall.',
    intro: 'Start at your own pace. Every pilot has wings and a Grapple, even with a full combat loadout.',
    rules: [
      ['Time Trial', 'Fly through the gates in order. Chase a personal best on five courses per arena.'],
      ['Explore', 'Roam all ten arenas without a timer. Each has 30 hidden details and optional clues.'],
      ['Practice', 'Learn to fly, try weapons in School or set up moving targets in Free World.'],
    ],
  },
]

export function GameModes({ watch }: { watch: (index: number) => void }) {
  const [index, setIndex] = useState(0)
  const mode = modes[index]
  const clip = mode.clip
  const still = <img className="feature-image" loading="lazy" src={mode.image} alt={mode.alt} />
  return (
    <section id="modes" className="band" aria-labelledby="modes-title">
      <div className="shell">
        <div className="section-head">
          <h2 className="section-title" id="modes-title">Game modes</h2>
          <div className="filters flex gap-6" role="group" aria-label="Game modes">
            {modes.map((m, i) => (
              <button key={m.name} aria-pressed={index === i} onClick={() => setIndex(i)}>{m.name}</button>
            ))}
          </div>
        </div>
        <div className="mode-layout grid items-center">
          {clip === undefined ? still : (
            <button className="mode-clip relative" onClick={() => watch(clip)}
              aria-label={`Play ${gameplay[clip].title}`}>
              {still}
              <span className="play-icon"><Play size={20} fill="currentColor" /></span>
            </button>
          )}
          <div className="mode-text" aria-live="polite">
            <p>{mode.intro}</p>
            <dl>
              {mode.rules.map(([name, detail]) => (
                <div key={name}><dt>{name}</dt><dd>{detail}</dd></div>
              ))}
            </dl>
          </div>
        </div>
        <div className="controls grid gap-6 md:grid-cols-3">
          <div><Wind /><p><strong>Glide</strong>Hold <kbd>Space</kbd> in the air. Dive for speed and pull up to climb.</p></div>
          <div><Route /><p><strong>Grapple</strong>Press <kbd>3</kbd>, hold left click to hook and right click to reel.</p></div>
          <div><Crosshair /><p><strong>Fight</strong>Choose a weapon with <kbd>1</kbd> or <kbd>2</kbd>. Press <kbd>E</kbd> for its ability.</p></div>
        </div>
      </div>
    </section>
  )
}

type PilotProps = { pilot: number; select: (index: number) => void; open: (viewer: Viewer) => void }

export function Pilots({ pilot, select, open }: PilotProps) {
  const current = pilots[pilot]
  return (
    <section id="pilots" className="band pilot-band" aria-labelledby="pilots-title">
      <div className="shell grid items-center">
        <div className="pilot-info">
          <h2 className="section-title" id="pilots-title">Meet the pilots</h2>
          <div className="filters flex gap-7" role="group" aria-label="Pilot class">
            {pilots.map((p, i) => (
              <button key={p.id} aria-pressed={pilot === i} onClick={() => select(i)}>{p.role}</button>
            ))}
          </div>
          <div aria-live="polite">
            <p className="eyebrow">{current.style}</p>
            <h3>{current.name}</h3>
            <p>{current.description}</p>
            <dl className="loadout">
              <div><dt>Primary</dt><dd>{current.primary}</dd></div>
              <div><dt>Secondary</dt><dd>{current.secondary}</dd></div>
            </dl>
          </div>
          <button className="text-link gear-link" onClick={() => open({ items: current.equipment, index: 0 })}>
            <Images /> View equipment art
          </button>
        </div>
        <div className="trio relative">
          <img src={trio.image} srcSet={`${trio.thumbnail} 560w, ${trio.image} 1672w`}
            sizes="(max-width: 840px) 90vw, 52vw" loading="lazy" alt={trio.description} />
          {[1, 2, 0].map(i => (
            <button key={i} className={pilots[i].id} aria-pressed={pilot === i}
              onClick={() => select(i)} aria-label={`Select ${pilots[i].name}`}>
              <span>{pilots[i].name}</span>
            </button>
          ))}
        </div>
      </div>
    </section>
  )
}

export function Arenas() {
  const [index, setIndex] = useState(0)
  const [inGame, setInGame] = useState(false)
  const arena = arenas[index]
  function move(step: number) {
    setIndex((index + step + arenas.length) % arenas.length)
  }

  return (
    <section id="arenas" className="band" aria-labelledby="arenas-title">
      <div className="shell">
        <div className="section-head">
          <h2 className="section-title" id="arenas-title">Arenas</h2>
          <div className="filters flex gap-6" role="group" aria-label="Arena image">
            <button aria-pressed={!inGame} onClick={() => setInGame(false)}>Concept art</button>
            <button aria-pressed={inGame} onClick={() => setInGame(true)}>In game</button>
          </div>
        </div>
        <div className="arena-layout grid">
          <div>
            <img className="feature-image" src={inGame ? arena.screenshot : arena.painting}
              srcSet={inGame ? undefined : `${arena.paintingThumb} 560w, ${arena.painting} 1122w`}
              sizes="(max-width: 740px) 90vw, 49vw"
              alt={inGame ? `${arena.name} in the game` : arena.alt} loading="lazy" />
            <div className="arena-caption flex items-start gap-5">
              <div aria-live="polite" className="mr-auto">
                <h3>{arena.name}</h3>
                <p>{arena.description} Try the <strong>{arena.route}</strong> course.</p>
              </div>
              <div className="flex gap-2">
                <button className="square" aria-label="Previous arena" onClick={() => move(-1)}><ChevronLeft /></button>
                <button className="square" aria-label="Next arena" onClick={() => move(1)}><ChevronRight /></button>
              </div>
            </div>
          </div>
          <div className="arena-select grid grid-cols-2 content-start" role="group" aria-label="Select arena">
            {arenas.map((a, i) => (
              <button key={a.id} onClick={() => setIndex(i)} aria-pressed={index === i}>
                <img src={a.paintingThumb} loading="lazy" alt="" />
                <span>{a.name}</span>
                {index === i && <Check size={16} strokeWidth={3} />}
              </button>
            ))}
          </div>
        </div>
      </div>
    </section>
  )
}
