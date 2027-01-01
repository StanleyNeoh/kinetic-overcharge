import { useLayoutEffect, useReducer, useRef, useState } from 'react'
import type { MediaItem } from './media'

export function useClipPlayback(item: MediaItem) {
  const video = useRef<HTMLVideoElement>(null)
  const [status, setStatus] = useState<'ready' | 'recovering' | 'failed'>('ready')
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

    const start = (src: string) => {
      setStatus('ready')
      player.src = src
      // Keep native controls if the browser requires a second tap. A decoder
      // may reject play() before the media element raises its error event.
      void player.play().catch(error => {
        if (!signal.aborted && !player.error && error.name === 'NotSupportedError' &&
          player.getAttribute('src') === src) recover()
      })
    }

    const recover = async () => {
      if (fetching) return
      if (localURL) {
        setStatus('failed')
        return
      }
      if (player.currentTime > 0) resumeAt = player.currentTime
      // Prefer native streaming with the other H.264 profile. This also works
      // on devices that cannot decode an in-memory video URL.
      if (player.getAttribute('src') === primary) {
        start(alternate)
        return
      }

      fetching = true
      setStatus('recovering')
      try {
        // If both streams failed, bypass byte ranges with one small full GET.
        const response = await fetch(item.mobile, { signal, cache: 'reload' })
        if (!response.ok) throw new Error(`Video request failed (${response.status})`)
        const bytes = await response.arrayBuffer()
        if (signal.aborted) return
        localURL = URL.createObjectURL(new Blob([bytes], { type: 'video/mp4' }))
        fetching = false
        start(localURL)
      } catch {
        if (!signal.aborted) setStatus('failed')
      }
    }

    player.addEventListener('error', () => { if (player.error) recover() }, { signal })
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

  return { video, status, retry }
}
