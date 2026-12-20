// Run from the repo root with Node and Playwright. Serves one local export.
const { chromium } = require("playwright")
const fs = require("node:fs")
const http = require("node:http")
const path = require("node:path")
const [folder = "build/web", output = "build/web-measure"] = process.argv.slice(2)
const mime = {js:"text/javascript", wasm:"application/wasm", css:"text/css", html:"text/html", png:"image/png"}
const server = http.createServer((req, res) => {
  const name = req.url === "/" ? "index.html" : req.url.slice(1)
  if (!/^[\w.-]+$/.test(name) || name.startsWith(".") || !fs.existsSync(path.join(folder,name))) {
    res.writeHead(404).end()
    return
  }
  res.setHeader("Content-Type", mime[path.extname(name).slice(1)] || "application/octet-stream")
  fs.createReadStream(path.join(folder,name)).pipe(res)
})
async function run() {
  fs.mkdirSync(output, {recursive:true})
  const browser = await chromium.launch({channel:"chrome"})
  const errors = []
  try {
    console.log("Chrome",browser.version())
    const page = await browser.newPage({viewport:{width:1280,height:720}})
    page.on("pageerror", e => errors.push(e.message))
    page.on("console", m => {
      if (m.type() === "error" || /SCRIPT ERROR|^ERROR/.test(m.text())) errors.push(m.text())
      if (/WebGL|OpenGL/.test(m.text())) console.log(m.text().slice(0,200))
    })
    page.on("requestfailed", req => errors.push(req.url()))
    page.on("response", res => { if (res.status() >= 400) errors.push(res.url()) })
    await page.addInitScript(() => {
      window.samples = []
      window.draws = []
      let calls = 0
      const gl = WebGL2RenderingContext.prototype
      const originals = {}
      for (const name of ["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced"]) {
        const draw = gl[name]
        originals[name] = draw
        gl[name] = function(...args) { calls++; return draw.apply(this,args) }
      }
      window.stopCounting = () => Object.assign(gl,originals)
      // Optional negative control after the playable sample. Leave simulation,
      // culling, buffer uploads and the browser compositor running.
      window.suppressDraws = () => {
        for (const name of Object.keys(originals)) gl[name] = () => {}
        samples.length = 0
      }
      let last = 0
      function frame(t) {
        samples.push(t-last)
        draws.push(calls)
        calls = 0
        last = t
        requestAnimationFrame(frame)
      }
      requestAnimationFrame(frame)
    })
    const snap = async name => {
      await page.waitForTimeout(1600)
      await page.screenshot({path:path.join(output,name+".png"),timeout:90000})
    }
    const start = Date.now()
    await page.goto("http://127.0.0.1:"+server.address().port+"/")
    await page.waitForFunction(() => !document.querySelector("#status"),null,{timeout:90000})
    console.log("loader removed ms", Date.now()-start)
    await snap("home")
    console.log("GPU",await page.evaluate(() => {
      const gl = document.querySelector("canvas").getContext("webgl2")
      const info = gl.getExtension("WEBGL_debug_renderer_info")
      return info && gl.getParameter(info.UNMASKED_RENDERER_WEBGL)
    }))
    await page.mouse.click(150,594)
    await snap("room")
    await page.mouse.click(1150,530)
    await snap("bot")
    await page.mouse.click(378,494)
    await snap("play")
    await page.keyboard.down("Space")
    await page.keyboard.down("w")
    await page.waitForTimeout(2800)
    await page.keyboard.up("Space")
    await page.keyboard.up("w")
    await snap("move")
    if (!await page.evaluate(() => !!document.pointerLockElement)) throw Error("No pointer lock in match")
    await page.evaluate(() => { samples.length = draws.length = 0 })
    await page.waitForTimeout(2000)
    const counts = await page.evaluate(() => draws.slice(1))
    if (!counts.length || !counts.some(n => n > 0)) throw Error("No WebGL draws sampled")
    fs.writeFileSync(path.join(output,"draws.json"),JSON.stringify(counts))
    console.log("median draws",counts.sort((a,b) => a-b)[Math.floor(counts.length/2)])
    await page.evaluate(() => { stopCounting(); samples.length = 0 })
    await page.waitForTimeout(10000)
    const times = await page.evaluate(() => samples.slice(1))
    fs.writeFileSync(path.join(output,"frames.json"),JSON.stringify(times))
    times.sort((a,b) => a-b)
    console.log("frames",times.length,"p50 p95 p99 ms",...[.5,.95,.99].map(q => times[Math.ceil(q*times.length)-1]),
      "over 33.33 ms",times.filter(t => t>1000/30).length)
    await snap("end")
    if (process.argv.includes("--draw-control")) {
      await page.evaluate(() => suppressDraws())
      await page.waitForTimeout(10000)
      const control = await page.evaluate(() => {
        stopCounting()
        return samples.slice(1)
      })
      fs.writeFileSync(path.join(output,"no-draw.json"),JSON.stringify(control))
      control.sort((a,b) => a-b)
      console.log("NONPLAYABLE no-draw control",control.length,"p50 p95 p99 ms",
        ...[.5,.95,.99].map(q => control[Math.ceil(q*control.length)-1]))
    }
    await page.evaluate(() => document.exitPointerLock())
    await snap("unlock")
    await page.mouse.click(620,352)
    await snap("resume")
    if (!await page.evaluate(() => !!document.pointerLockElement)) throw Error("Resume failed")
    if (process.argv.includes("--motion")) {
      await page.keyboard.down("w")
      await page.keyboard.down("d")
      await page.keyboard.down("Space")
      await page.evaluate(() => { samples.length = 0 })
      for (let i=0;i<6;i++) {
        await page.mouse.down()
        await page.waitForTimeout(160)
        await page.mouse.up()
        await page.waitForTimeout(840)
      }
      const motion = await page.evaluate(() => samples.slice(1))
      for (const key of ["Space","d","w"]) await page.keyboard.up(key)
      fs.writeFileSync(path.join(output,"motion.json"),JSON.stringify(motion))
      motion.sort((a,b) => a-b)
      console.log("movement and fire inputs",motion.length,"p50 p95 p99 ms",
        ...[.5,.95,.99].map(q => motion[Math.ceil(q*motion.length)-1]))
      await snap("motion")
    }
    if (!times.length || errors.length) throw Error("Check browser diagnostics")
  } finally {
    console.log("errors",errors.length,errors.slice(0,5))
    await browser.close()
  }
}
server.listen(0,"127.0.0.1",() => run().catch(err => {
  console.error(err)
  process.exitCode = 1
}).finally(() => server.close()))
