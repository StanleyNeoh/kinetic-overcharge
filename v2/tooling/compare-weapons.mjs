// Read the unedited output of benchmark-weapons.sh. Require a complete,
// matched experiment before printing any timing comparison.
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'

const lanes = ['duel', 'squad', 'minefield', 'range', 'sensors', 'models']
const order = ['before', 'after', 'after', 'before']
const lines = readFileSync(process.argv[2], 'utf8').split(/\r?\n/).filter(Boolean)
const take = pattern => {
    const line = lines.shift() ?? ''
    assert.match(line, pattern)
    return line
}
take(/^BASELINE [0-9a-f]{40}$/)
const blocks = Number(take(/^BLOCKS [1-9]\d*$/).split(' ')[1])
take(/^GAME before [0-9a-f]{64}$/)
take(/^GAME after [0-9a-f]{64}$/)
let engine, hits
const controls = {}
const allocations = {}

function stages(lane) {
    if (lane === 'models') return ['total']
    const fields = ['total', 'inputs', 'simulation', 'local']
    return lane === 'range' ? fields : fields.concat('remote', 'encode')
}

function launch(label, build) {
    assert.equal(lines.shift(), `RUN ${label} ${build}`)
    const header = take(/^Godot Engine v4\./)
    engine ??= header
    assert.equal(header, engine)
    const results = {}
    for (const lane of lanes) {
        const row = JSON.parse(take(/^WEAPON \{/).slice(7))
        assert.equal(row.lane, lane)
        assert.equal(row.ticks, 1200)
        const counts = { ...row }
        for (const stage of stages(lane)) {
            const values = row[stage]
            assert.equal(values.length, 4)
            assert(values.every(n => Number.isSafeInteger(n) && n >= 0))
            const [p50, p95, p99, sum] = values
            assert(p50 <= p95 && p95 <= p99 && p99 <= sum && sum > 0)
            delete counts[stage]
        }
        if (lane === 'models') {
            const made = [row.created, row.after_warmup]
            allocations[build] ??= made
            assert.deepEqual(made, allocations[build])
            if (build === 'after') assert.deepEqual(made, [row.peak, 0])
            delete counts.created
            delete counts.after_warmup
        } else {
            assert(Number.isInteger(row.fingerprint) && Number.isInteger(row.bytes))
            if (lane === 'squad') {
                for (const kind of ['coins', 'marks', 'mines', 'vaults']) assert(row.moves[kind] > 0)
            }
        }
        controls[lane] ??= counts
        assert.deepEqual(counts, controls[lane], `Replay mismatch in ${label} ${build} ${lane}`)
        if (label === 'trace' && lane === 'minefield') {
            const sweeps = JSON.parse(take(/^SWEEPS /).slice(7))
            assert(sweeps.length === 5 && sweeps.every(n => Number.isInteger(n) && n > 0))
            hits ??= sweeps
            assert.deepEqual(sweeps, hits)
        }
        results[lane] = row
    }
    assert.equal(lines.shift(), `WEAPON PERFORMANCE COMPLETE ${lanes.length}`)
    return results
}

launch('trace', 'before')
launch('trace', 'after')
const match = take(/^MATCH [1-9]\d* [0-9a-f]{64}$/)
const runs = []
for (let i = 0; i < blocks * 4; i++) runs.push(launch(i + 1, order[i % 4]))
assert.equal(lines.length, 0)

// Each launch has equal weight. The median of launch percentiles is not
// a pooled percentile. Use both orders for each paired block's mean.
function median(values) {
    const sorted = [...values].sort((a, b) => a - b)
    const middle = Math.floor(sorted.length / 2)
    return (sorted[middle] + sorted[sorted.length - 1 - middle]) / 2
}

console.log(match)
console.log('Sweep hits for pilot, beacon, mine, coin and barrier', hits)
console.log('Models created and created after warm-up', allocations)
console.log('lane,stage,before_p50_us,after_p50_us,before_p95_us,after_p95_us,before_p99_us,after_p99_us,before_mean_us,after_mean_us,mean_reduction_pct,faster_blocks,blocks')
for (const lane of lanes) {
    const metrics = stages(lane)
    if (metrics.includes('remote')) metrics.push('views')
    for (const stage of metrics) {
        const samples = ['remote', 'encode'].includes(stage) ? 400 : 1200
        // Broadcast preparation moves between stages. Sums can be combined
        // exactly across the same launch. Marginal percentiles cannot.
        const values = runs.map(run => stage === 'views'
            ? [null, null, null, run[lane].local[3] + run[lane].remote[3]]
            : run[lane][stage])
        const pair = []
        for (let i = 0; i < 4; i++) {
            if (values[0][i] === null) {
                pair.push(null, null)
                continue
            }
            for (const build of ['before', 'after']) {
                const group = values.filter((_, j) => order[j % 4] === build)
                pair.push(median(group.map(v => v[i])) / (i === 3 ? samples : 1))
            }
        }
        let wins = 0
        for (let i = 0; i < values.length; i += 4) {
            if (values[i + 1][3] + values[i + 2][3] < values[i][3] + values[i + 3][3]) wins++
        }
        const saving = 100 * (1 - pair[7] / pair[6])
        console.log([lane, stage, ...pair.map(v => v?.toFixed(1)), saving.toFixed(1), wins, blocks].join(','))
    }
}
