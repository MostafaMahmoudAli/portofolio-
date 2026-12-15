// Captures the detail-page prototypes (variants I, J, K, L) as PNGs.
//
// The prototype is a Flutter web app, so the page is a canvas inside a
// viewport. To show a whole detail page in one image, the viewport is made
// tall enough to contain the content, then the viewport itself is captured.
//
// Usage: node tool/capture.mjs [--port 8099] [--height 2600]

import { createServer } from 'node:http';
import { readFile, stat, mkdir, writeFile } from 'node:fs/promises';
import { extname, join, normalize } from 'node:path';
import { chromium } from 'playwright';

const args = process.argv.slice(2);
const argOf = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
};

const PORT = Number(argOf('--port', '8099'));
const HEIGHT = Number(argOf('--height', '2600'));
const WIDTH = Number(argOf('--width', '1440'));
const ROOT = argOf('--root', new URL('../build/web/', import.meta.url).pathname.replace(/^\//, ''));
const OUT = argOf('--out', new URL('../shots/', import.meta.url).pathname.replace(/^\//, ''));

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.mp4': 'video/mp4',
  '.wasm': 'application/wasm',
  '.ico': 'image/x-icon',
};

function serve() {
  const server = createServer(async (req, res) => {
    try {
      const url = new URL(req.url, `http://127.0.0.1:${PORT}`);
      let path = decodeURIComponent(url.pathname);
      if (path === '/' || path === '') path = '/index.html';
      const file = normalize(join(ROOT, path));
      if (!file.startsWith(normalize(ROOT))) {
        res.writeHead(403).end('forbidden');
        return;
      }
      const info = await stat(file).catch(() => null);
      if (!info || !info.isFile()) {
        res.writeHead(404).end('not found');
        return;
      }
      const body = await readFile(file);
      res.writeHead(200, {
        'Content-Type': MIME[extname(file).toLowerCase()] ?? 'application/octet-stream',
        'Cache-Control': 'no-store',
      });
      res.end(body);
    } catch (error) {
      res.writeHead(500).end(String(error));
    }
  });
  return new Promise((resolve) => server.listen(PORT, '127.0.0.1', () => resolve(server)));
}

const SHOTS = [
  { v: 8, file: 'I-editorial-case-study.png', height: 3500 },
  { v: 9, file: 'J-studio-split.png', height: 2300 },
  { v: 10, file: 'K-cinematic-showcase.png', height: 2350 },
  { v: 11, file: 'L-segmented-deep-dive.png', height: 1250 },
];

const server = await serve();
await mkdir(OUT, { recursive: true });

const browser = await chromium.launch({ channel: 'chrome' });

for (const shot of SHOTS) {
  const page = await browser.newPage({
    viewport: { width: WIDTH, height: shot.height ?? HEIGHT },
    deviceScaleFactor: 1,
  });
  const errors = [];
  page.on('console', (message) => {
    if (message.type() === 'error') errors.push(message.text());
  });
  page.on('pageerror', (error) => errors.push(String(error)));

  await page.goto(`http://127.0.0.1:${PORT}/?v=${shot.v}&capture=1`, {
    waitUntil: 'load',
    timeout: 120000,
  });

  // Let the Flutter engine boot, the fonts settle and the network images
  // decode before the frame is grabbed.
  await page.waitForTimeout(9000);
  await page.evaluate(() => document.fonts?.ready).catch(() => {});
  await page.waitForTimeout(2500);

  const out = join(OUT, shot.file);
  await page.screenshot({ path: out, animations: 'disabled' });
  console.log(`captured ${shot.file}` + (errors.length ? `  (${errors.length} console errors)` : ''));
  if (errors.length) console.log('  first error: ' + errors[0].slice(0, 200));

  await page.close();
}

await browser.close();
server.close();
console.log('done');
