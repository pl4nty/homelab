import { prepareZXingModule, writeBarcode } from 'zxing-wasm/writer';
import wasmUrl from 'zxing-wasm/writer/zxing_writer.wasm?url';
import { CHOICES, EDIT, editable, encode, parse } from './bcbp.js';

prepareZXingModule({
  overrides: { locateFile: (path, prefix) => (path.endsWith('.wasm') ? wasmUrl : prefix + path) },
});

const FORMATS = { PDF417: 'PDF417', Aztec: 'Aztec', QRCode: 'QR Code', DataMatrix: 'Data Matrix' };

function el(tag, props = {}, ...children) {
  const e = Object.assign(document.createElement(tag), props);
  e.append(...children.flat().filter((c) => c !== undefined && c !== null && c !== false));
  return e;
}

// an editor for one decoded pass: change fields, get the new text and a fresh barcode
export function editor(text, format, { onAdd }) {
  const { fields } = parse(text);
  const original = fields.map((f) => f.raw);
  const signed = fields.some((f) => f.key === 'data' && f.raw.trim());

  const out = el('pre', { className: 'raw' });
  const img = el('img', { className: 'barcode', alt: 'Generated barcode' });
  const error = el('p', { className: 'error', hidden: true });
  const note = el('p', {
    className: 'note',
    hidden: true,
    textContent: 'The security data (airline signature) no longer matches the edited fields.',
  });
  const select = el(
    'select',
    { ariaLabel: 'Barcode format' },
    Object.entries(FORMATS).map(([value, label]) =>
      el('option', { value, textContent: label, selected: value === format }),
    ),
  );
  const download = el('a', { className: 'button', textContent: 'Download PNG', download: 'boarding-pass.png' });
  const add = el('button', { type: 'button', textContent: 'Decode edited pass' });
  const reset = el('button', { type: 'button', textContent: 'Reset' });

  const inputs = fields.map((f) => {
    if (!editable(f)) return undefined;
    const choices = CHOICES[f.key];
    if (choices) {
      const codes = { ' ': 'Not set', ...choices };
      if (!(f.raw in codes)) codes[f.raw] = 'Unknown';
      return el(
        'select',
        {},
        Object.entries(codes).map(([code, label]) =>
          el('option', {
            value: code,
            textContent: code.trim() ? `${code}: ${label}` : label,
            selected: code === f.raw,
          }),
        ),
      );
    }
    const edit = EDIT[f.key];
    const type = edit?.type && edit.show(f) ? edit.type : 'text';
    const input = el('input', {
      type,
      value: edit ? edit.show(f) : f.raw.trimEnd(),
      spellcheck: false,
      autocomplete: 'off',
    });
    if (!edit && f.length) input.maxLength = f.length;
    return input;
  });

  const rows = fields.map((f, i) =>
    inputs[i]
      ? el(
          'label',
          {},
          el('span', {
            textContent: f.section === 'Passenger' || f.section === 'Security' ? f.label : `${f.section}: ${f.label}`,
          }),
          inputs[i],
        )
      : undefined,
  );

  let url;
  let current = text;
  let seq = 0;

  async function render() {
    for (const [i, input] of inputs.entries()) {
      if (!input) continue;
      const v = input.type === 'text' ? input.value.toUpperCase() : input.value;
      fields[i].raw = EDIT[fields[i].key]?.raw(v) ?? v;
    }
    const run = ++seq;
    try {
      current = encode(fields);
      out.textContent = current;
      note.hidden = !signed || fields.every((f, i) => f.raw === original[i]);
      const result = await writeBarcode(current, { format: select.value, scale: 4 });
      if (run !== seq) return;
      if (result.error || !result.image) throw new Error(result.error || 'no image');
      URL.revokeObjectURL(url);
      url = URL.createObjectURL(result.image);
      img.src = url;
      download.href = url;
      download.download = `boarding-pass-${select.value.toLowerCase()}.png`;
      error.hidden = true;
    } catch (e) {
      if (run !== seq) return;
      error.textContent = e.message;
      error.hidden = false;
    }
  }

  const form = el(
    'form',
    { className: 'editor' },
    el('div', { className: 'fields' }, rows),
    el('label', { className: 'format-select' }, el('span', { textContent: 'Barcode format' }), select),
    note,
    error,
    out,
    img,
    el('div', { className: 'row' }, download, add, reset),
  );
  form.addEventListener('input', render);
  form.addEventListener('change', render);
  form.addEventListener('submit', (e) => e.preventDefault());
  add.addEventListener('click', () => onAdd(current, select.value));
  reset.addEventListener('click', () => form.replaceWith(editor(text, format, { onAdd })));
  render();
  return form;
}
