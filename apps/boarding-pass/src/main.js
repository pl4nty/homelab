import { parse } from './bcbp.js';

const $ = (id) => document.getElementById(id);
const SVG = 'http://www.w3.org/2000/svg';

function el(tag, props = {}, ...children) {
  const e = Object.assign(document.createElement(tag), props);
  e.append(...children.flat().filter((c) => c !== undefined && c !== null && c !== false));
  return e;
}

function status(msg, error = false) {
  $('status').textContent = msg;
  $('status').className = error ? 'error' : '';
}

const worker = new Worker(new URL('./decoder.js', import.meta.url), { type: 'module' });
const pending = new Map();
let nextId = 0;
worker.onmessage = ({ data }) => {
  pending.get(data.id)?.(data);
  pending.delete(data.id);
};

function decode(bitmap, mode) {
  const id = nextId++;
  return new Promise((resolve, reject) => {
    pending.set(id, (d) => (d.error ? reject(new Error(d.error)) : resolve(d.results)));
    worker.postMessage({ id, bitmap, mode }, [bitmap]);
  });
}

function outline(results, width, height) {
  const svg = $('overlay');
  svg.setAttribute('viewBox', `0 0 ${width} ${height}`);
  svg.replaceChildren(
    ...results.map(({ position: p }) => {
      const poly = document.createElementNS(SVG, 'polygon');
      poly.setAttribute(
        'points',
        [p.topLeft, p.topRight, p.bottomRight, p.bottomLeft].map((q) => `${q.x},${q.y}`).join(' '),
      );
      return poly;
    }),
  );
}

// passes ------------------------------------------------------------------

const passes = new Map();

const date = (iso) =>
  iso &&
  new Date(`${iso}T00:00:00Z`).toLocaleDateString(undefined, {
    weekday: 'short',
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    timeZone: 'UTC',
  });

function facts(pairs) {
  return el(
    'dl',
    { className: 'facts' },
    pairs
      .filter(([, v]) => v)
      .map(([k, v]) => el('div', {}, el('dt', { textContent: k }), el('dd', { textContent: v }))),
  );
}

function legView(leg) {
  return el(
    'div',
    { className: 'leg' },
    el(
      'div',
      { className: 'route' },
      el('span', { textContent: leg.from }),
      el('span', { className: 'arrow', textContent: '→' }),
      el('span', { textContent: leg.to }),
    ),
    el('p', { className: 'flight', textContent: [leg.flight, date(leg.date)].filter(Boolean).join(' · ') }),
    facts([
      ['Seat', leg.seat],
      ['Class', leg.cabin ? `${leg.cabin} (${leg.compartment})` : leg.compartment],
      ['Sequence', leg.sequence],
      ['Booking', leg.pnr],
      ['Status', leg.status],
      ['Ticket', leg.ticket],
      ['Frequent flyer', leg.frequentFlyer],
      ['Bag allowance', leg.baggage],
      ['Fast track', leg.fastTrack],
      ['Marketed by', leg.marketingCarrier !== leg.carrier && leg.marketingCarrier],
      ['Selectee', leg.selectee],
      ['Document check', leg.docVerification],
      ['ID/AD', leg.idAd],
    ]),
  );
}

function rawView(fields, text) {
  const pre = el('pre', { className: 'raw' });
  let end = 0;
  fields.forEach((f, i) => {
    if (f.start > end) pre.append(text.slice(end, f.start));
    pre.append(el('span', { className: `seg s${i % 2}`, title: f.label, textContent: f.raw }));
    end = f.start + f.raw.length;
  });
  if (end < text.length) pre.append(text.slice(end));
  return pre;
}

function fieldsTable(fields) {
  return el(
    'table',
    {},
    el(
      'thead',
      {},
      el(
        'tr',
        {},
        ['Section', 'Field', 'Raw', 'Meaning'].map((h) => el('th', { textContent: h })),
      ),
    ),
    el(
      'tbody',
      {},
      fields.map((f) =>
        el(
          'tr',
          {},
          el('td', { textContent: f.section }),
          el('td', { textContent: f.label }),
          el('td', {}, el('code', { textContent: f.raw.replaceAll(' ', '␣') })),
          el('td', { textContent: f.value ?? '' }),
        ),
      ),
    ),
  );
}

function linkHover(details) {
  const segs = details.querySelectorAll('.seg');
  for (const row of details.querySelectorAll('tbody tr')) {
    const pair = [row, segs[row.sectionRowIndex]];
    for (const e of pair) {
      e.addEventListener('mouseenter', () => {
        for (const p of pair) p.classList.add('hover');
      });
      e.addEventListener('mouseleave', () => {
        for (const p of pair) p.classList.remove('hover');
      });
    }
  }
}

function copyButton(label, text) {
  const b = el('button', { type: 'button', textContent: label });
  b.addEventListener('click', async () => {
    await navigator.clipboard.writeText(text);
    status(`Copied ${label.toLowerCase().replace('copy ', '')}`);
  });
  return b;
}

function passView({ text, format }) {
  let pass;
  try {
    pass = parse(text);
  } catch (e) {
    return el(
      'article',
      { className: 'pass invalid' },
      el('header', {}, el('h2', { textContent: e.message }), el('span', { className: 'format', textContent: format })),
      el('pre', { className: 'raw', textContent: text }),
      el('div', { className: 'row' }, copyButton('Copy text', text)),
    );
  }
  const { passenger, legs, security, warnings, fields, version } = pass;
  const route = [legs[0]?.from, ...legs.map((l) => l.to)].filter(Boolean).join(' → ');
  const remove = el('button', { type: 'button', textContent: 'Remove' });
  const edit = el('button', { type: 'button', textContent: 'Edit' });
  let editing;
  const details = el(
    'details',
    {},
    el('summary', { textContent: `All ${fields.length} fields${version ? ` (BCBP version ${version})` : ''}` }),
    rawView(fields, text),
    el('div', { className: 'table' }, fieldsTable(fields)),
  );
  linkHover(details);
  const article = el(
    'article',
    { className: 'pass' },
    el(
      'header',
      {},
      el('h2', { textContent: passenger.name }),
      el('span', { className: 'format', textContent: format }),
    ),
    legs.length > 1 && el('p', { className: 'flight', textContent: route }),
    legs.map(legView),
    facts([
      ['Passenger', passenger.description],
      ['E-ticket', passenger.eticket ? 'Yes' : 'No'],
      ['Checked in', passenger.checkinSource],
      ['Issued', [date(passenger.issued), passenger.issuanceSource, passenger.issuer].filter(Boolean).join(', ')],
      ['Document', passenger.documentType],
      ['Bag tags', passenger.bagTags.join(', ')],
      [
        'Security',
        security && [security.type, security.data ? `${security.data.length} characters` : 'empty'].join(', '),
      ],
    ]),
    warnings.length > 0 &&
      el(
        'ul',
        { className: 'warnings' },
        warnings.map((w) => el('li', { textContent: w })),
      ),
    details,
    el(
      'div',
      { className: 'row' },
      copyButton('Copy text', text),
      copyButton('Copy JSON', JSON.stringify({ format, ...pass, fields: undefined }, null, 2)),
      edit,
      remove,
    ),
  );
  edit.addEventListener('click', async () => {
    if (editing?.isConnected) {
      editing.remove();
      edit.textContent = 'Edit';
      return;
    }
    const { editor } = await import('./editor.js');
    editing = editor(text, format, {
      onAdd: (t, f) => {
        add([{ text: t, format: f }]);
        passes.get(t)?.scrollIntoView({ behavior: 'smooth', block: 'start' });
      },
    });
    article.append(editing);
    edit.textContent = 'Close editor';
    editing.querySelector('input')?.focus();
  });
  remove.addEventListener('click', () => {
    passes.delete(text);
    article.remove();
  });
  return article;
}

function add(results) {
  for (const r of results) {
    const existing = passes.get(r.text);
    if (existing) {
      existing.classList.remove('flash');
      void existing.offsetWidth;
      existing.classList.add('flash');
      continue;
    }
    const view = passView(r);
    passes.set(r.text, view);
    $('passes').prepend(view);
    navigator.vibrate?.(60);
  }
}

// camera ------------------------------------------------------------------

let stream;
let scanning = false;

async function startCamera(deviceId) {
  stopCamera();
  stream = await navigator.mediaDevices.getUserMedia({
    audio: false,
    video: {
      ...(deviceId ? { deviceId: { exact: deviceId } } : { facingMode: { ideal: 'environment' } }),
      width: { ideal: 1920 },
      height: { ideal: 1080 },
    },
  });
  const video = $('video');
  video.srcObject = stream;
  await video.play();
  $('photo').hidden = true;
  video.hidden = false;
  $('stage').hidden = false;
  $('camera').textContent = 'Stop camera';
  status('Point the camera at a boarding pass barcode');

  const cameras = (await navigator.mediaDevices.enumerateDevices()).filter((d) => d.kind === 'videoinput');
  const current = stream.getVideoTracks()[0]?.getSettings().deviceId;
  $('cameras').replaceChildren(
    ...cameras.map((d, i) =>
      el('option', { value: d.deviceId, textContent: d.label || `Camera ${i + 1}`, selected: d.deviceId === current }),
    ),
  );
  $('cameras').hidden = cameras.length < 2;
  loop();
}

function stopCamera() {
  scanning = false;
  for (const t of stream?.getTracks() ?? []) t.stop();
  stream = undefined;
  $('video').srcObject = null;
  $('camera').textContent = 'Scan with camera';
  $('overlay').replaceChildren();
}

async function loop() {
  scanning = true;
  const video = $('video');
  let frame = 0;
  while (scanning && stream) {
    if (video.readyState < 2) {
      await new Promise((r) => setTimeout(r, 100));
      continue;
    }
    const mode = frame++ % 2 ? 'center' : 'full';
    try {
      const results = await decode(await createImageBitmap(video), mode);
      if (!scanning) break;
      outline(results, video.videoWidth, video.videoHeight);
      if (results.length) {
        add(results);
        status(`Read ${results.length} barcode${results.length > 1 ? 's' : ''}. Scanning continues.`);
      }
    } catch (e) {
      console.error(e);
      status(`Decoding failed: ${e.message}`, true);
      await new Promise((r) => setTimeout(r, 1000));
    }
  }
}

$('camera').addEventListener('click', async () => {
  if (stream) {
    stopCamera();
    $('stage').hidden = true;
    status('');
    return;
  }
  try {
    await startCamera();
  } catch (e) {
    console.error(e);
    stopCamera();
    status(`Camera unavailable: ${e.message}`, true);
  }
});

$('cameras').addEventListener('change', () =>
  startCamera($('cameras').value).catch((e) => status(`Camera unavailable: ${e.message}`, true)),
);

document.addEventListener('visibilitychange', () => {
  if (document.hidden && stream) {
    stopCamera();
    $('stage').hidden = true;
    status('Camera stopped while the page was hidden');
  }
});

// photo and text ----------------------------------------------------------

$('file').addEventListener('change', async () => {
  const file = $('file').files[0];
  $('file').value = '';
  if (!file) return;
  stopCamera();
  const photo = $('photo');
  URL.revokeObjectURL(photo.src);
  photo.src = URL.createObjectURL(file);
  photo.hidden = false;
  $('video').hidden = true;
  $('stage').hidden = false;
  $('overlay').replaceChildren();
  status('Reading photo…');
  try {
    const bitmap = await createImageBitmap(file);
    const { width, height } = bitmap;
    const results = await decode(bitmap, 'photo');
    outline(results, width, height);
    add(results);
    status(
      results.length ? `Read ${results.length} barcode${results.length > 1 ? 's' : ''}` : 'No barcode found',
      !results.length,
    );
  } catch (e) {
    console.error(e);
    status(`Could not read photo: ${e.message}`, true);
  }
});

$('paste-form').addEventListener('submit', (e) => {
  e.preventDefault();
  const text = $('text').value.replace(/\r?\n$/, '');
  if (text) add([{ text, format: 'Text' }]);
});
