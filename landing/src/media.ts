import flight from '../../v2/concepts/landing/flight.mp4'
import battle from '../../v2/concepts/landing/battle.mp4'
import flightMobile from '../../v2/concepts/landing/flight-mobile.mp4'
import battleMobile from '../../v2/concepts/landing/battle-mobile.mp4'
import flightPoster from '../../v2/concepts/landing/flight.webp'
import battlePoster from '../../v2/concepts/landing/battle.webp'
import flightCaptions from '../../v2/concepts/landing/flight.vtt?no-inline'
import battleCaptions from '../../v2/concepts/landing/battle.vtt?no-inline'

const paintings = import.meta.glob<string>([
  '../../v2/concepts/round-2/maps/*/study-01.png',
  '../../v2/concepts/round-2/characters/trio/{ink,ink-02-blue,ink-02-red,ink-hands-fan-shot}.png',
  '../../v2/concepts/round-2/equipment/{fangs,sidearms,marksman,mirage,demolisher,autocannon,mobility,utilities}.png',
  '../../v2/concepts/round-2/storyboard/early-start-01.png',
], { eager: true, import: 'default', query: '?format=webp&quality=88' })
const screenshots = import.meta.glob<string>('../../v2/game/previews/*.jpg', {
  eager: true, import: 'default',
})
// Keep the ten full-size arena paintings and screenshots off the initial page.
const thumbnails = import.meta.glob<string>([
  '../../v2/concepts/round-2/maps/*/study-01.png',
  '../../v2/concepts/round-2/characters/trio/{ink,ink-02-blue,ink-02-red,ink-hands-fan-shot}.png',
  '../../v2/concepts/round-2/equipment/{fangs,sidearms,marksman,mirage,demolisher,autocannon,mobility,utilities}.png',
  '../../v2/concepts/round-2/storyboard/early-start-01.png',
  '../../v2/game/previews/*.jpg',
], { eager: true, import: 'default', query: '?w=560&format=webp&quality=76' })
const keyArt = import.meta.glob<string>('../../v2/concepts/landing/*.png', {
  eager: true, import: 'default', query: '?format=webp&quality=91',
})
const portraits = import.meta.glob<string>('../../v2/concepts/landing/*.png', {
  eager: true, import: 'default', query: '?w=640&format=webp&quality=86',
})

function study(file: string, title: string, description: string): MediaItem {
  const path = `../../v2/concepts/round-2/${file}.png`
  return { kind: 'Concept art', title, description, image: paintings[path], thumbnail: thumbnails[path] }
}

export const trio = study('characters/trio/ink', 'The pilots', 'Iris Vale, Bram Ward and Ren Calder in their flight gear.')
const sharedGear = [
  study('equipment/mobility', 'Wings and winch', 'Every pilot can keep their wings open while reeling in the grapple.'),
  study('equipment/utilities', 'Field tools', 'The Minigun deploys as a sentry. A Beacon Round reveals opponents and a coin redirects Frontier shots.'),
]

export const pilots = [
  {
    id: 'ren', name: 'Ren Calder', role: 'Rogue',
    image: 'Ren banks past the Overcharge ring in his red flight jacket.',
    style: 'Close the gap',
    description: 'Catch a shot with Twin Fang, then vault past your opponent for a second cut. Out of reach? Toss a coin and shoot it with Frontier to bend a round toward a rival.',
    primary: 'Katana or Twin Fang', secondary: 'Frontier or Flashpoint',
    gear: [
      study('equipment/fangs', 'Twin Fang', 'Ren can guard with both blades, then turn a caught shot into a stronger Vaulting Cut.'),
      study('equipment/sidearms', 'Rogue sidearms', 'Frontier redirects shots with a coin. Flashpoint gives Ren a burst of movement with Afterimage.'),
    ],
  },
  {
    id: 'iris', name: 'Iris Vale', role: 'Hacker',
    image: 'Iris sights a target above the glass towers of Vertigo at sunrise.',
    style: 'Control the sightline',
    description: 'Mark an enemy with your rifle so the whole team can track them through cover. When a rival closes in, deploy a double with Mirage and switch places.',
    primary: 'Sniper or Marksman rifle', secondary: 'Pump shotgun or Mirage',
    gear: [
      study('equipment/marksman', 'Marksman rifle', 'An eight-round rifle with an open sight. Iris can keep a distant target marked for her team.'),
      study('equipment/mirage', 'Mirage', 'This compact automatic weapon lets Iris deploy a moving double and switch between the two bodies.'),
    ],
  },
  {
    id: 'bram', name: 'Bram Ward', role: 'Operator',
    image: 'Bram shoulders a rocket launcher as he dives into Reactor.',
    style: 'Hold the line',
    description: 'Guide a rocket around cover or scatter Proximity Mines with the Demolisher. Plant a Barrier dome with your Autocannon so allies can fire safely from inside.',
    primary: 'Rocket launcher or Demolisher', secondary: 'Minigun or Autocannon',
    gear: [
      study('equipment/demolisher', 'Demolisher', 'Bram can fire five grenades from the drum or use a Proximity Mine to cover a route.'),
      study('equipment/autocannon', 'Autocannon', 'The Autocannon fires explosive shells and lets Bram deploy a protective dome.'),
    ],
  },
].map(pilot => ({
  ...pilot,
  equipment: [...pilot.gear, ...sharedGear],
  art: keyArt[`../../v2/concepts/landing/${pilot.id}.png`],
  portrait: portraits[`../../v2/concepts/landing/${pilot.id}.png`],
}))

export const arenas = [
  ['Overcharge', 'Race beneath the runway through twin wind tunnels, then climb past the orange rocket above the salt flats.', 'Underpass', 'A blue energy core suspended in a ring over a runway.'],
  ['Vertigo', 'Dive between towers, ride the tram under the hotel and slip backstage at the opera house.', 'Skyline Drop', 'Two glass towers linked by a skybridge at sunrise.'],
  ['Freefall', 'Thread the floating islands, follow the aqueduct and duck through the falls behind the water mill.', 'Cobalt Run', 'Limestone islands and waterfalls above the clouds.'],
  ['Velocity', 'Skim along the freight tracks between cranes and cut across the yard under a raised drawbridge.', 'Freight Line', 'Freight ramps and loading bays under a bright sky.'],
  ['Rift', 'Bank under the broken railway and follow the river through a sandstone arch to the old mine.', 'Broken Crossing', 'A broken rail bridge crossing a red sandstone canyon.'],
  ['Reactor', 'Spiral around the containment drum, slip into a service tunnel or climb to the lightning collector.', 'Core Spiral', 'A column of electricity amid suspended service decks.'],
  ['Undertow', 'Sweep across a stranded ship, explore the bunks below deck and climb to the storm station.', 'High Tide', 'A seaside pier and towers in an approaching storm.'],
  ['Avalanche', 'Trace a path through blue glacial ice and up the mountain to the courier balloon.', 'Whiteout', 'A snowbound research station tucked between mountain peaks.'],
  ['Orbit', 'Glide in low gravity from the survey ship Moth to an orchard and a whale-shaped listening station.', 'Slingshot', 'Illuminated transfer rings above the planet.'],
  ['Neon District', 'Chase the canal lights past the night market, then climb from the bell pavilion to the moon observatory.', 'Canal Lights', 'Neon-lit rooftops across a city at night.'],
].map(([name, description, route, alt]) => {
  const id = name.toLowerCase().replace(' ', '-')
  const painting = `../../v2/concepts/round-2/maps/${id}/study-01.png`
  const screenshot = `../../v2/game/previews/${id}.jpg`
  return {
    id, name, description, route, alt,
    painting: paintings[painting], paintingThumb: thumbnails[painting],
    screenshot: screenshots[screenshot], screenshotThumb: thumbnails[screenshot],
  }
})

export type MediaItem = {
  title: string
  image: string
  thumbnail?: string
  description: string
} & (
  | { kind: 'Gameplay'; video: string; mobile: string; captions: string; duration: string }
  | { kind: 'Concept art' | 'Screenshots'; video?: never }
)

export const gameplay: MediaItem[] = [
  {
    kind: 'Gameplay', title: 'Flight · Cobalt Run', image: flightPoster,
    video: flight, mobile: flightMobile, captions: flightCaptions, duration: '0:14',
    description: 'A first-person Time Trial through all 11 gates on Freefall. Dive for speed, then pull up to clear the valley.',
  },
  {
    kind: 'Gameplay', title: 'Battle · King of the Hill', image: battlePoster,
    video: battle, mobile: battleMobile, captions: battleCaptions, duration: '0:18',
    description: 'Ren fights for the hill in a four-on-four bot match on Neon District. Only uncontested seconds score.',
  },
]

const art: MediaItem[] = arenas.map(arena => ({
  kind: 'Concept art', title: arena.name, image: arena.painting, thumbnail: arena.paintingThumb, description: arena.alt,
}))
const shots: MediaItem[] = arenas.map(arena => ({
  kind: 'Screenshots', title: arena.name, image: arena.screenshot, thumbnail: arena.screenshotThumb, description: arena.description,
}))

export const media: MediaItem[] = [
  ...gameplay, art[0], trio,
  study('storyboard/early-start-01', 'Early Start', 'A four-panel flight storyboard follows the pilots as they leave the runway above the clouds.'),
  study('characters/trio/ink-hands-fan-shot', 'Fan fire', 'A first-person study of Ren fanning the Frontier revolver on Overcharge.'),
  ...art.slice(1),
  ...pilots.map(pilot => ({ kind: 'Concept art' as const, title: pilot.name, image: pilot.art, thumbnail: pilot.portrait, description: pilot.image })),
  study('characters/trio/ink-02-blue', 'Volt', 'Iris, Bram and Ren in Volt’s blue combat uniforms.'),
  study('characters/trio/ink-02-red', 'Ember', 'The same three pilots in Ember’s red combat uniforms.'),
  ...pilots.flatMap(pilot => pilot.gear), ...sharedGear,
  ...shots,
]
