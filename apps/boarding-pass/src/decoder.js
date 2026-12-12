import { prepareZXingModule, readBarcodes } from 'zxing-wasm/reader';
import wasmUrl from 'zxing-wasm/reader/zxing_reader.wasm?url';

prepareZXingModule({
  overrides: { locateFile: (path, prefix) => (path.endsWith('.wasm') ? wasmUrl : prefix + path) },
});

const options = { formats: ['PDF417', 'Aztec', 'QRCode', 'DataMatrix'], tryHarder: true, maxNumberOfSymbols: 4 };

// n x n overlapping tiles, each 2/(n+1) of the image, so a small barcode fills more of what the reader sees
function tiles(width, height, n) {
  const w = Math.floor((2 * width) / (n + 1));
  const h = Math.floor((2 * height) / (n + 1));
  const out = [];
  for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) out.push({ x: (i * w) >> 1, y: (j * h) >> 1, w, h });
  return out;
}

const round = ({ x, y, w, h }) => ({ x: Math.round(x), y: Math.round(y), w: Math.round(w), h: Math.round(h) });
const center = (width, height) => [{ x: width * 0.2, y: height * 0.2, w: width * 0.6, h: height * 0.6 }].map(round);

async function scan(ctx, regions) {
  const found = new Map();
  for (const { x, y, w, h } of regions) {
    for (const r of await readBarcodes(ctx.getImageData(x, y, w, h), options)) {
      if (!r.isValid || found.has(r.text)) continue;
      const position = Object.fromEntries(Object.entries(r.position).map(([k, p]) => [k, { x: p.x + x, y: p.y + y }]));
      found.set(r.text, { text: r.text, format: r.format, position });
    }
  }
  return [...found.values()];
}

self.addEventListener('message', async ({ data: { id, bitmap, mode } }) => {
  try {
    const { width, height } = bitmap;
    const ctx = new OffscreenCanvas(width, height).getContext('2d', { willReadFrequently: true });
    ctx.drawImage(bitmap, 0, 0);
    let results = [];
    if (mode === 'photo') {
      for (const n of [1, 2, 3]) {
        results = await scan(ctx, tiles(width, height, n));
        if (results.length) break;
      }
    } else {
      results = await scan(ctx, mode === 'center' ? center(width, height) : tiles(width, height, 1));
    }
    postMessage({ id, results });
  } catch (e) {
    postMessage({ id, error: e.message });
  } finally {
    bitmap.close();
  }
});
