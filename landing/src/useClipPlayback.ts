import { useLayoutEffect, useReducer, useRef, useState } from 'react'
import type { MediaItem } from './media'

type Playback =
  | { status: 'ready' | 'manual' | 'recovering' }
  | { status: 'failed'; details: string[] }

const mediaErrors: Record<number, string> = {
  1: 'Loading stopped',
  2: 'Network interrupted',
  3: 'Decoding failed',
  4: 'Source unavailable or unsupported',
}

export function useClipPlayback(item: MediaItem) {
  const video = useRef<HTMLVideoElement>(null)
  const [playback, setPlayback] = useState<Playback>({ status: 'ready' })
  const [attempt, retry] = useReducer(count => count + 1, 0)

  useLayoutEffect(() => {
    const player = video.current
    if (!player || item.kind !== 'Gameplay') return

    // Pick once per clip so rotating a phone doesn't interrupt playback.
    const small = matchMedia('(max-width: 700px), (pointer: coarse)').matches
    const primary = small ? item.mobile : item.video
    const alternate = small ? item.video : item.mobile
    const controller = new AbortController()
    const { signal } = controller
    let localURL: string | undefined
    let fetching = false
    let resumeAt = 0
    const details: string[] = []

    const start = (src: string) => {
      setPlayback({ status: 'ready' })
      player.src = src
      // A rejected play() can leave a playable, paused video. Only a media
      // error should replace the source and interrupt the native controls.
      void player.play().catch(() => {
        if (signal.aborted || player.error || !player.paused || player.getAttribute('src') !== src) return
        setPlayback({ status: 'manual' })
      })
    }

    const fail = (reason: string) => {
      setPlayback({ status: 'failed', details: [...details, `Full file — ${reason}`] })
    }

    const recover = async () => {
      if (fetching || !player.error) return
      const code = player.error.code
      const reason = `${mediaErrors[code] ?? 'Media error'} (${code})`
      if (localURL) return fail(reason)
      const source = player.getAttribute('src')
      details.push(`${source === item.mobile ? '540p' : '720p'} — ${reason}`)
      if (player.currentTime > 0) resumeAt = player.currentTime
      // Prefer native streaming with the other H.264 profile. This also works
      // on devices that cannot decode an in-memory video URL.
      if (source === primary) {
        start(alternate)
        return
      }

      fetching = true
      setPlayback({ status: 'recovering' })
      try {
        // If both streams failed, bypass byte ranges with one small full GET.
        const response = await fetch(item.mobile, { signal, cache: 'reload' })
        if (signal.aborted) return
        if (response.status !== 200) return fail(`HTTP ${response.status}`)
        if (response.headers.get('content-type')?.startsWith('text/html')) {
          return fail('The server returned a web page instead of a video')
        }
        const bytes = await response.arrayBuffer()
        if (signal.aborted) return
        if (!bytes.byteLength) return fail('Empty response')
        localURL = URL.createObjectURL(new Blob([bytes], { type: 'video/mp4' }))
        fetching = false
        start(localURL)
      } catch {
        if (!signal.aborted) fail('Could not retrieve the video')
      }
    }

    player.addEventListener('error', recover, { signal })
    player.addEventListener('playing', () => setPlayback({ status: 'ready' }), { signal })
    player.addEventListener('loadedmetadata', () => {
      if (resumeAt > 0) player.currentTime = resumeAt
    }, { signal })
    start(primary)
    return () => {
      controller.abort()
      player.removeAttribute('src')
      player.load()
      if (localURL) URL.revokeObjectURL(localURL)
    }
  }, [item, attempt])

  return { video, playback, retry }
}
