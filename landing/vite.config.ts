import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { imagetools } from 'vite-imagetools'

export default defineConfig({
  base: './',
  build: { license: { fileName: 'licenses.txt' } },
  plugins: [
    react(), tailwindcss(), imagetools(),
    {
      // Vite's dependency report covers JavaScript. Fonts enter through CSS.
      name: 'font-licenses',
      apply: 'build',
      generateBundle() {
        const fonts = ['@fontsource/anton', '@fontsource/barlow-condensed', '@fontsource-variable/inter']
        const source = fonts.map(font =>
          readFileSync(new URL(import.meta.resolve(`${font}/LICENSE`)), 'utf8')
        ).join('\n\n')
        this.emitFile({ type: 'asset', fileName: 'font-licenses.txt', source })
      },
    },
  ],
  server: {
    fs: {
      // Reuse the field kit originals without exposing the private audio bank.
      allow: [
        '.', '../v2/game/kinetic.svg', '../v2/game/previews', '../v2/concepts/landing',
        '../v2/concepts/round-2/characters/trio', '../v2/concepts/round-2/maps',
        '../v2/concepts/round-2/equipment', '../v2/concepts/round-2/storyboard/early-start-01.png',
      ].map(path => fileURLToPath(new URL(path, import.meta.url))),
    },
  },
})
