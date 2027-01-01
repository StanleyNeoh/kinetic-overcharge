import { writeFile } from 'node:fs/promises'
import { downloads, fetchCatalog } from '../src/releases.ts'

const { catalog } = await fetchCatalog(AbortSignal.timeout(30_000))
if (downloads(catalog.latest).some(d => !d.url || !d.checksum)) {
  throw new Error('The latest release is missing a desktop ZIP or checksum')
}
const snapshot = new URL('../src/releases.json', import.meta.url)
await writeFile(snapshot, JSON.stringify(catalog, null, 2) + '\n')
console.log(`Saved ${catalog.latest.tag} and ${catalog.tags.length} tags`)
