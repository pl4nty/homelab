import assert from 'node:assert/strict';
import { test } from 'node:test';
import { readBarcodes } from 'zxing-wasm/reader';
import { writeBarcode } from 'zxing-wasm/writer';
import { EDIT, encode, parse } from '../src/bcbp.js';

const today = new Date('2026-12-12T00:00:00Z');

// examples from the IATA BCBP Implementation Guide
const single = 'M1DESMARAIS/LUC       EABC123 YULFRAAC 0834 326J001A0025 100';
const multi =
  'M2DESMARAIS/LUC       EABC123 YULFRAAC 0834 326J003A0027 167>5321WW1325BAC 0014123456002001412346700100141234789012A0141234567890 1AC AC 1234567890123    20KYLX58ZDEF456 FRAGVALH 3664 327C012C0002 12E2A0140987654321 1AC AC 1234567890123    2PCNWQ^164GIWVC5EH7JNT684FVNJ91W2QA4DVN5J8K4F0L0GEQ3DF5TGBN8709HKT5D3DW3GBHFCVHMY7J5T6HFR41W2QA4DVN5J8K4F0L0GE';
// shaped like a printed Emirates pass: the variable field size also counts the empty security section
const emirates =
  'M1DOE/JANE MARIE      EXYZ789 MELDXBEK 0409 339Y066C0157 34C>6181MO6338BEK 01761234560012A17612345678900    QF 9876543210       30K ^1  ';

test('mandatory fields', () => {
  const { passenger, legs, warnings, version } = parse(single, today);
  assert.deepEqual(warnings, []);
  assert.equal(version, undefined);
  assert.equal(passenger.name, 'DESMARAIS/LUC');
  assert.equal(passenger.eticket, true);
  assert.equal(legs.length, 1);
  const { pnr, from, to, flight, date, cabin, seat, sequence, status, ticket } = legs[0];
  assert.deepEqual(
    { pnr, from, to, flight, date, cabin, seat, sequence, status, ticket },
    {
      pnr: 'ABC123',
      from: 'YUL',
      to: 'FRA',
      flight: 'AC 834',
      date: '2026-11-22',
      cabin: 'Business',
      seat: '1A',
      sequence: '25',
      status: 'Ticket issued, checked in',
      ticket: undefined,
    },
  );
});

test('conditional, multiple legs and security', () => {
  const { passenger, legs, security, warnings, version } = parse(multi, today);
  assert.deepEqual(warnings, []);
  assert.equal(version, 5);
  assert.equal(passenger.issued, '2021-11-21');
  assert.equal(passenger.checkinSource, 'Web');
  assert.deepEqual(passenger.bagTags.slice(0, 2), ['0014123456 to 0014123457 (2 bags)', '0014123467 (1 bag)']);
  assert.deepEqual(
    legs.map((l) => [l.flight, l.date, l.seat, l.ticket, l.frequentFlyer, l.baggage, l.fastTrack, l.airlineUse]),
    [
      ['AC 834', '2021-11-22', '3A', '014-1234567890', 'AC 1234567890123', '20 kg', 'Yes', 'LX58Z'],
      ['LH 3664', '2021-11-23', '12C', '014-0987654321', 'AC 1234567890123', '2 pieces', 'No', 'WQ'],
    ],
  );
  assert.equal(security.type, 'Digital signature');
  assert.equal(security.data.length, 100);
});

test('size that counts the security section', () => {
  const { passenger, legs, security, warnings } = parse(emirates, today);
  assert.deepEqual(warnings, [
    'Flight: variable field size counts the security section',
    'Security: security data size "  " is not hex',
  ]);
  assert.equal(passenger.issued, '2026-12-04');
  assert.equal(legs[0].date, '2026-12-05');
  assert.equal(legs[0].ticket, '176-1234567890');
  assert.equal(legs[0].airlineUse, undefined);
  assert.equal(security.data, undefined);
});

test('fields cover the text', () => {
  for (const text of [single, multi, emirates]) {
    assert.equal(
      parse(text, today)
        .fields.map((f) => f.raw)
        .join(''),
      text,
    );
  }
});

test('year comes from the nearest date without an issue date', () => {
  assert.equal(parse(single, new Date('2027-01-10T00:00:00Z')).legs[0].date, '2026-11-22');
  assert.equal(parse(single, new Date('2027-10-01T00:00:00Z')).legs[0].date, '2027-11-22');
});

test('rejects other barcodes', () => {
  assert.throws(() => parse('https://example.com/'), /format code/);
  assert.throws(() => parse('M9X'), /number of legs/);
});

test('encode round trips and recomputes sizes', () => {
  assert.equal(encode(parse(single, today).fields), single);
  assert.equal(encode(parse(multi, today).fields), multi);

  const fixed = encode(parse(emirates, today).fields);
  assert.deepEqual(parse(fixed, today).warnings, []);
  assert.equal(fixed, emirates.replace(' 34C>', ' 348>').replace(/\^1 {2}$/, '^100'));

  const { fields } = parse(multi, today);
  const set = (key, v) => {
    const f = fields.find((f) => f.key === key);
    f.raw = EDIT[key]?.raw(v) ?? v;
  };
  set('seat', '12A');
  set('flight', '99');
  set('day', '2021-12-25');
  set('airlineUse', 'A LONGER AIRLINE FIELD');
  const edited = parse(encode(fields), today);
  assert.deepEqual(edited.warnings, []);
  assert.deepEqual(
    [edited.legs[0].seat, edited.legs[0].flight, edited.legs[0].date, edited.legs[0].airlineUse],
    ['12A', 'AC 99', '2021-12-25', 'A LONGER AIRLINE FIELD'],
  );
  assert.equal(edited.legs[1].flight, 'LH 3664');
});

test('barcode formats round trip', async () => {
  for (const format of ['PDF417', 'Aztec', 'QRCode', 'DataMatrix']) {
    const { image } = await writeBarcode(multi, { format, scale: 3 });
    const [read] = await readBarcodes(image, { formats: [format] });
    assert.equal(read?.text, multi, format);
  }
});
