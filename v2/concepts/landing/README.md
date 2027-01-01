# Landing page media

[Website maintenance](../../docs/landing.md) · [V2 art direction](../../docs/art-direction.md) · [Gallery entries](../../../landing/src/media.ts)

## Gameplay

These recordings show the actual Godot 4.8 game at 1280 × 720 and 30 frames per second. The [capture driver](../../tooling/capture-landing.gd) provides input. No illustrated frames are used in the clips. See [Record the game](../../docs/landing.md#record-the-game) to make another take.

| Clip | Scene | Files |
| --- | --- | --- |
| Flight, 14 seconds | The pilot dives and banks through all eleven gates of Cobalt Run in Freefall. | [720p](flight.mp4) · [540p mobile](flight-mobile.mp4) · [Poster](flight.webp) · [English captions](flight.vtt) |
| Battle, 18 seconds | Ren fights in a local four-on-four King of the Hill bot match in Neon District. | [720p](battle.mp4) · [540p mobile](battle-mobile.mp4) · [Poster](battle.webp) · [English captions](battle.vtt) |

## Pilot illustrations

The three website illustrations were generated with the built-in OpenAI ImageGen tool. They use the V2 [pilot lineup](../round-2/characters/trio/ink.png) and [arena studies](../round-2/maps/README.md) as visual references. The site converts the PNGs to WebP at build time. The gallery labels the illustrations as concept art and keeps the [game screenshots](../../game/previews/) in their own category.

| Pilot | Artwork | Input images in order |
| --- | --- | --- |
| Ren Calder | [ren.png](ren.png) | [Lineup](../round-2/characters/trio/ink.png) · [Overcharge](../round-2/maps/overcharge/study-01.png) |
| Iris Vale | [iris.png](iris.png) | [Ren](ren.png) · [Lineup](../round-2/characters/trio/ink.png) · [Vertigo](../round-2/maps/vertigo/study-01.png) |
| Bram Ward | [bram.png](bram.png) | [Ren](ren.png) · [Lineup](../round-2/characters/trio/ink.png) · [Reactor](../round-2/maps/reactor/study-01.png) |

## Generation prompts

<details>
<summary>Ren Calder</summary>

```text
Create original premium 2D action key art for the Kinetic Overcharge V2 game website, a single full-bleed ultrawide landscape illustration (approx 2.4:1). No lettering at all. It should look like a gorgeous hand-drawn Japanese anime feature-film action poster, with a strong confident line of action, crisp dark ink contours of varying weights, graphic cel shaded planes with small printed hatch shadows, painterly clouds, rich brilliant colour and enormous speed. Match the exact art direction of the provided images.
Reference 1 is the official trio illustration. Use only the pilot on its RIGHT, Ren Calder, the young adult male Rogue with tousled swept auburn brown hair, amber eyes, red high-collar cropped flight jacket with a white angular sleeve insignia, fingerless dark gloves, black harness, tan shirt and brown utility belt. Match his face and styling. Reference 2 provides the world and palette, white futuristic airfield architecture and a ring suspended among towering cliffs high above the clouds in blue sky.
Composition is critical: an asymmetrical panorama made for a wide 2.4 to 1 banner. A single, very large, beautifully detailed Ren streaks from upper right toward lower left and the viewer in an exhilarating low aerial bank. His dynamic foreshortened figure and red jacket absolutely dominate the RIGHT HALF. His expressive three-quarter face and hair are at 68% of picture width and about 39% of picture height, turned slightly toward LEFT, his gaze locked ahead, with a confident grin and wind blowing through his hair. His head is BIG (about 1/3 of picture height including hair). Torso angling away to the right, legs trail off to the right. Arms swept in a natural streamlined gliding pose. Iconic mechanical glider wings mounted on the back with segmented ivory blade panels, diagonal red markings, yellow warning accents, black hinges and cyan luminous edges spread wide cutting diagonally across the top and to the right edge. Tips can be cropped. A few long crisp white vapor lines, blue energy switchbacks and yellow sparks in the slipstream, a couple of very distant tiny winged pursuers, a sense of racing through air. Anatomically convincing. No weapons in his hands.
The sunny upper right is brilliant sky cyan and deep cobalt with white clouds. Below, a tilted horizon, futuristic launch structures, lush rocky islands far overhead the cloud sea and the concrete flight ring from reference 2, speed streaks and cinematic depth. Warm light and a clear white rim on Ren's red sleeve and hair. The LEFT 44% must be free of characters and be predominantly dark ink navy negative space: shadowed canyon wall, cool atmospheric layers of overhanging bridge structure, few tasteful thin diagonal blue speed lines running through, shadow blending organically into the sunlit artwork toward the middle. The space will hold a title added later so no bright distracting details on the left. Full illustrated scene, with no panels, no typography, no logo, no HUD, no watermark, no border, no text, no graphic design layout.
```

</details>

<details>
<summary>Iris Vale</summary>

```text
Create the SECOND original game key art in the Kinetic Overcharge V2 website series. A single complete ultrawide 2.4:1 landscape illustration with no lettering or graphic layout. Reference 1 is the approved key art from this series: follow its framing, bold inked cel animation style, chiaroscuro, light edges, and speed. Replace the hero and setting completely. Reference 2 is the official cast. Use ONLY the woman at left from reference 2: adult pilot Iris Vale the Hacker, strikingly beautiful angular face with dark lashes, bright cyan eyes behind a transparent dazzling blue-purple visor across her eyes, dark navy hair in a loose high bun with windblown strands and yellow clips, her raised white coat lapels with black edging, yellow and charcoal equipment straps, dark gloves with bright yellow finger pads. Match this character exactly. Reference 3 is the Vertigo arena in which to set the scene: tall deco glass towers stretching above a cloud sea, golden sunlight and glorious pink and lavender skies.
Show Iris in a BIG charismatic waist-up action closeup on the RIGHT HALF only. She is in flight, banking left between towers just after leaping from a skybridge. Her face at 68% picture width and 38% picture height looking intently to left of viewer. Head including hair about 45 percent of picture height, fully readable visor and eyes. One gloved hand touches the edge of the raised yellow earpiece on the visor, with foreshortened elbow to the right and beautiful, anatomically correct fingers. The other arm braces a very precise dark angular long scoped sci-fi sniper rifle pointing to the lower LEFT across the bottom of the illustration. White split coat tails stream to the right. Slim deployed white segmented mechanical wing blades with blue edging and yellow pinstripes sweep diagonally behind her. The image should exude effortless cool, momentum and intelligence. Gleaming hair highlights, sharp sun rim tracing her cheek. Warm sun flaring off distant glass and clouds, elegant sweeping vapor trails and diving perspective, no other prominent characters.
As in Reference 1, keep the LEFT 42% for negative space in cool midnight navy, a shadowed overhanging futuristic angular skybridge, depth layers with just a few diagonal lilac and blue light streaks blending organically into the brightly sunlit imagery near center. Beautiful cinematic color contrast. A hand inked illustration, clear and detailed Japanese action anime poster, expressive faces and sharp inked cel shadows, dramatic camera angle. No logo, letters, text, UI, border or watermark.
```

</details>

<details>
<summary>Bram Ward</summary>

```text
Create the THIRD original key art for the Kinetic Overcharge V2 website. Single ultrawide 2.4:1 landscape hand-drawn anime action illustration, no typography or graphic layout. Reference 1 is the approved key art in the same series: use the same bold printed ink lines, crisply lit cel-shaded comic action style, cinematic energy, asymmetrical framing and athletic sense of speed. Use a DIFFERENT hero and setting. Reference 2 is the official trio sheet. Use only the broad muscular mature male pilot at the CENTER, Bram Ward the Operator, with short spiky silver hair and dark sides, furrowed brow and a scar crossing his cheek, square jaw and wide neck, ivory and black heavy mechanical armor, big off-white shoulder plates with edges chipped to steel, black gloves with yellow fingertips, yellow and black construction hazard stripes on his torso. Match his exact likeness. Reference 3 is the deep blue industrial Reactor arena for background, blue electrical core, orange lighting and gantries.
The foreground action is on the RIGHT HALF. A bold huge waist-up low angled three-quarter closeup of Bram diving forward in mid-air towards the left and bracing a massive, foreshortened, single-tube sci-fi rocket launcher over one shoulder. Its large distinct circular muzzle with amber lights and black and yellow hazard bands points to lower-left foreground toward viewer from the bottom center. His gloved hand holding the grip and braced armoured forearm are visible. His face is at about 68 percent of canvas width and 38 percent of canvas height. His head should be at least 35 percent of height of image. His focused battle-hardened stare is aimed to the left of the viewer. Huge square segmented mechanical glider wings swept back with cyan tips, streaks of electrical light and bright sparks, dramatic foreshortening. Brilliant warm directional rim light on edges of silver hair, deep painterly blue cast shadows. Behind him an intensely electric blue column of plasma burning inside a huge circular shaft with bridges and catwalks on multiple levels. Orange burst of sparks on right. Dynamic diagonal perspective with cinematic atmospheric depth.
Keep the LEFT 42 percent as negative space in deep ink navy as in reference 1, the dark wall inside the shaft in shadow with a few long thin streaks of amber sparks and subtle receding details blending naturally into the brightly lit environment toward the middle. Keep the high-contrast action off the left side. Clean graphic silhouette, superb Japanese animation key frame, printed pen hatching, precise engineering. No text anywhere, no watermarks, no logo, no border, no visual layout, no HUD.
```

</details>
