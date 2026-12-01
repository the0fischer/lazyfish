// Renders images/fish-black.svg to images/fish-black.png and a multi-size images/fish-black.ico.
// Run: app/node_modules/.bin/electron tools/make-icon.js   (Electron is the only SVG rasteriser we have)
const { app, BrowserWindow, nativeImage } = require('electron')
const fs = require('node:fs')
const path = require('node:path')

const images = path.join(__dirname, '..', 'images')
const SIZES = [16, 24, 32, 48, 64, 128, 256]

function ico(pngs) {
  const head = Buffer.alloc(6 + 16 * pngs.length)
  head.writeUInt16LE(1, 2)
  head.writeUInt16LE(pngs.length, 4)
  let offset = head.length
  pngs.forEach(({ size, data }, i) => {
    const e = 6 + 16 * i
    head[e] = size === 256 ? 0 : size
    head[e + 1] = size === 256 ? 0 : size
    head.writeUInt16LE(1, e + 4)
    head.writeUInt16LE(32, e + 6)
    head.writeUInt32LE(data.length, e + 8)
    head.writeUInt32LE(offset, e + 12)
    offset += data.length
  })
  return Buffer.concat([head, ...pngs.map((p) => p.data)])
}

app.whenReady().then(async () => {
  const svg = fs.readFileSync(path.join(images, 'fish-black.svg'), 'utf8')
  const win = new BrowserWindow({ show: false, width: 512, height: 512, useContentSize: true, transparent: true, frame: false })
  const html = `<body style="margin:0;background:transparent"><img src="data:image/svg+xml;base64,${Buffer.from(svg).toString('base64')}" width="512" height="512" style="display:block"></body>`
  await win.loadURL('data:text/html;base64,' + Buffer.from(html).toString('base64'))
  await new Promise((r) => setTimeout(r, 300))
  const big = (await win.webContents.capturePage()).resize({ width: 512, height: 512, quality: 'best' })
  const pngs = SIZES.map((size) => ({ size, data: big.resize({ width: size, height: size, quality: 'best' }).toPNG() }))
  fs.writeFileSync(path.join(images, 'fish-black.png'), pngs[pngs.length - 1].data)
  fs.writeFileSync(path.join(images, 'fish-black.ico'), ico(pngs))
  console.log('wrote fish-black.png + fish-black.ico', nativeImage.createFromBuffer(pngs[6].data).getSize())
  app.quit()
})
