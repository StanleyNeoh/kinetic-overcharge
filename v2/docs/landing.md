# V2 landing page

[Website source](../../landing/) · [Media sources](../concepts/landing/README.md) · [Game release process](../game/README.md#desktop-builds-and-releases) · [Public downloads](https://github.com/StanleyNeoh/kinetic-overcharge/releases/latest)

The React and Tailwind site builds independently from the Godot project. Vite reads the artwork and screenshots from this checkout. Keep the [preview images](../game/previews/) and the [V2 source art](../concepts/README.md) in place during a build. Node.js 22.12 or newer and npm are sufficient for the website.

## Develop and test

Run commands from the repository root.

```sh
npm --prefix landing ci
npm --prefix landing run dev
```

The [Playwright tests](../../landing/tests/) build the production site, start a temporary local preview on port 4173 and exercise Chromium, Firefox and WebKit. They use simulated GitHub replies, including paginated results, partial uploads, connection loss and recovery. Playback tests decode the actual MP4s and load the English caption tracks.

```sh
npm --prefix landing exec -- playwright install chromium firefox webkit
npm --prefix landing test
```

On Linux the browsers also require their desktop libraries. To run just one installed engine, use `npm --prefix landing test -- --project=chromium`.

### Check phone playback

Run `npm --prefix landing test -- --grep "phone playback"` to check touch input, rotation, failure recovery and retry. On an iPhone, open the deployed page in Safari, tap **Watch gameplay**, enable captions and scrub near the end of Flight. Check that Battle loads in the same player. If the first attempt to start playback is rejected, tap **Play video** or use the native controls.

The [player](../../landing/src/useClipPlayback.ts) starts with a 540p H.264 Baseline MP4 on narrow screens and devices with a coarse pointer. Other screens start at 720p. A rejected `play()` request leaves the native controls available. A media error triggers the alternate encode. If both streams fail, the player fetches the smaller file in one request and plays it locally. A custom Content Security Policy needs to allow same-origin media and fetch requests, and `blob:` in `media-src`.

Use **Play directly** to open the selected mobile clip in a separate tab when the embedded player cannot start it. If all three attempts fail, expand **Playback details** to see the browser’s [media error codes](https://developer.mozilla.org/en-US/docs/Web/API/MediaError/code) and what happened to the full file request. A code of 4 alone cannot distinguish an unavailable response from an unsupported format. Check direct playback on the same phone before changing the encoding.

## Deploy on Coolify

Ensure the [Dockerfile](../../landing/Dockerfile), [Docker ignore rules](../../landing/Dockerfile.dockerignore) and [Caddy configuration](../../landing/Caddyfile) are on the GitHub branch you plan to deploy.

1. Open the target project and environment in Coolify. Select **+ New** and **Public Repository**.
2. Enter `https://github.com/StanleyNeoh/kinetic-overcharge` and select **Check Repository**. Choose the settings below. Some Coolify versions show **Dockerfile Location** under **General** after you create the application.
3. Use the generated domain for a first check, or point a DNS record at the Coolify server and enter a domain such as `https://play.example.com`. Coolify handles HTTPS.
4. Save the settings and select **Deploy**. Open the site, play both clips and visit `#versions` to verify the downloads.

| Setting | Value |
| --- | --- |
| Branch | `master` |
| Build Pack / Build Strategy | Dockerfile |
| Base Directory | `/` |
| Dockerfile Location | `/landing/Dockerfile` |
| Ports Exposes | `8080` |
| Ports Mappings | Leave empty |
| Coolify Healthcheck | Leave off to use the image's check of `/` |

Keep the repository root as the base directory. The build imports files from both `landing/` and `v2/`. The Dockerfile installs the locked dependencies, builds the site with Node and runs Caddy as a non-root user. The runtime serves only the production output. No custom build or start commands, persistent storage, environment variables or API tokens are required.

Run the same container locally from the repository root with Docker.

```sh
docker build -f landing/Dockerfile -t kinetic-overcharge-landing .
docker run --rm -p 127.0.0.1:8080:8080 kinetic-overcharge-landing
```

Open [the local site](http://127.0.0.1:8080/). See Coolify’s [Dockerfile settings](https://coolify.io/docs/applications/builds/dockerfile), [domains](https://coolify.io/docs/core/networking/domains) and [health checks](https://coolify.io/docs/applications/configuration/health-checks).

## Deploy on a static host

```sh
npm --prefix landing run build
npm --prefix landing run preview
```

Serve the contents of `landing/dist/` over HTTPS from any static host. Keep `index.html`, `assets/`, `licenses.txt` and `font-licenses.txt` together. Asset URLs are relative so a project subdirectory works too. Serve MP4s as `video/mp4` with byte range support for seeking and captions as `text/vtt`. If the host sets a Content Security Policy, allow connections to `https://api.github.com`. No backend, GitHub token or game archives are needed on the site host.

Open the site at `#download` to check the latest desktop files or at `#versions` to open the V2 archive. GitHub serves all game downloads, checksums and source archives directly.

## How release updates work

[The catalog](../../landing/src/releases.ts) reads GitHub’s [latest release and public releases](https://docs.github.com/en/rest/releases/releases) and [repository tags](https://docs.github.com/en/rest/repos/repos#list-repository-tags). GitHub [allows cross-origin browser requests](https://docs.github.com/en/rest/using-the-rest-api/using-cors-and-jsonp-to-make-cross-origin-requests). The site follows pagination and keeps only V2 tags and releases in the live list, browser cache and bundled catalog. The three download cards use the V2 release GitHub marks **Latest**, or the most recently published stable V2 release when that designation belongs to another series. Published V2 pre-releases stay in **Version history**. A tag without a release is labeled **Source only**.

The browser keeps a successful result for 15 minutes, refreshes while the page is visible, checks when a stale tab returns, and retries when the connection comes back. The refresh button requests another check immediately. If GitHub is unavailable or rate limits the browser, the page uses the last working data or the [bundled catalog](../../landing/src/releases.json) and provides a link to GitHub. An unavailable history feed does not block a new Latest release.

For a future release, upload the three ZIPs and their matching `.zip.sha256` files from [the V2 release script](../scripts/bash/release.sh). Keep the suffixes `-windows-x86_64.zip`, `-macos-universal.zip` and `-linux-x86_64.zip`. The page uses GitHub’s actual filenames and byte sizes. If a ZIP is missing, its card links to the release assets. A tag alone never creates a play button.

Publishing a GitHub release updates the live page without rebuilding. When preparing a fresh site package, optionally update the fallback with the following command. It only writes the local JSON file and refuses an incomplete set of ZIPs or checksums.

```sh
npm --prefix landing run snapshot
```

## Record the game

The [capture script](../tooling/capture-landing.gd) runs the V2 scene with scripted controls. The flight driver steers toward the next gate. The battle driver uses the normal practice bot in a local four-on-four lobby. The game supplies the physics, hits, HUD and sound. Captures use a separate trial record. A fresh profile also keeps personal settings and callsigns out of the footage.

The example below uses the [Linux setup](../../docs/agents/godot-linux.md), Godot 4.8 Standard, a working display and FFmpeg with H.264, AAC and WebP encoders. Run each recording separately. Use a new output folder if you want to keep older takes.

```bash
out="$PWD/build/landing"
mkdir -p "$out"
godot="$PWD/.tools/linux/godot/4.8/godot"
capture=(--path v2/game --script "$PWD/v2/tooling/capture-landing.gd" --fixed-fps 30 --disable-vsync --resolution 1280x720)
XDG_DATA_HOME="$out/data-flight" "$godot" "${capture[@]}" --write-movie "$out/flight.avi" -- flight freefall 2 15
XDG_DATA_HOME="$out/data-battle" "$godot" "${capture[@]}" --write-movie "$out/battle.avi" -- battle neon-district Rogue 20
```

After `--`, pass the scene type, arena name, zero-based course index or class name, and duration in seconds. Flight uses Cobalt Run on Freefall. Battle uses King of the Hill on Neon District. Replace the Movie Writer and resolution options with `--headless` for a simulation check.

Encode into the build folder to review the new takes first. Seek before the input so fade timings start at the trimmed first frame.

```bash
encode_landing_clip() {
  local clip="$1" start="$2" length="$3" fade="$4" gain="$5" poster="$6"
  ffmpeg -ss "$start" -i "$out/$clip.avi" -t "$length" \
    -vf "format=yuv420p,fade=t=out:st=$fade:d=0.25" \
    -af "volume=${gain}dB,afade=t=in:d=0.15,afade=t=out:st=$fade:d=0.25" \
    -c:v libx264 -profile:v high -level:v 3.1 -threads 3 -preset slow -crf 24 \
    -maxrate 4200k -bufsize 6400k -c:a aac -b:a 128k -movflags +faststart "$out/$clip.mp4"
  ffmpeg -ss "$start" -i "$out/$clip.avi" -t "$length" \
    -vf "scale=960:540:flags=lanczos,format=yuv420p,setsar=1,fade=t=out:st=$fade:d=0.25" \
    -af "volume=${gain}dB,afade=t=in:d=0.15,afade=t=out:st=$fade:d=0.25" \
    -c:v libx264 -profile:v baseline -level:v 3.1 -threads 3 -preset slow -crf 22 \
    -refs 2 -g 60 -maxrate 1900k -bufsize 3000k -c:a aac -ar 44100 -b:a 96k \
    -movflags +faststart "$out/$clip-mobile.mp4"
  ffmpeg -ss "$poster" -i "$out/$clip.avi" -frames:v 1 -vf scale=800:-2 \
    -c:v libwebp -quality 88 "$out/$clip.webp"
}
encode_landing_clip flight 0.1 14 13.75 12 9.45
encode_landing_clip battle 1.5 18 17.75 7 6.5
```

Check the finish, the battle action, audio peaks and poster crops. Copy both MP4 sizes for each clip and the WebP posters to [the media folder](../concepts/landing/). Both sizes share one caption track, so keep the trim points identical. Adjust the WebVTT captions, [gallery descriptions and durations](../../landing/src/media.ts) and [playback checks](../../landing/tests/page.spec.ts) when clips change.
