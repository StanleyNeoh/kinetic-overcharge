import { defineConfig } from '@playwright/test'

export default defineConfig({
  testDir: './tests',
  workers: 2,
  use: {
    baseURL: 'http://127.0.0.1:4173',
    reducedMotion: 'reduce',
    viewport: { width: 1440, height: 900 },
  },
  projects: (['chromium', 'firefox', 'webkit'] as const).map(browserName => ({
    name: browserName, use: { browserName },
  })),
  webServer: {
    command: 'npm run build && npm run preview -- --host 127.0.0.1 --port 4173 --strictPort',
    url: 'http://127.0.0.1:4173',
    timeout: 90_000,
  },
})
