// IATA Resolution 792 Bar Coded Boarding Pass (BCBP), versions 1 to 8.
// Item numbers in comments refer to the BCBP Implementation Guide.

const PASSENGER_STATUS = {
  0: 'Ticket issued, not checked in',
  1: 'Ticket issued, checked in',
  2: 'Bags checked, not checked in',
  3: 'Bags checked, checked in',
  4: 'Passed security',
  5: 'Passed gate exit (coupon used)',
  6: 'Transit',
  7: 'Standby',
  8: 'Boarding data revalidated',
  9: 'Original boarding line used at ticket issuance',
  A: 'Up- or downgrade required at close out',
};

const PASSENGER_DESCRIPTION = {
  0: 'Adult',
  1: 'Male',
  2: 'Female',
  3: 'Child',
  4: 'Infant',
  5: 'No passenger (cabin baggage)',
  6: 'Adult with infant',
  7: 'Unaccompanied minor',
};

const CHECKIN_SOURCE = {
  W: 'Web',
  K: 'Airport kiosk',
  R: 'Remote or off-site kiosk',
  M: 'Mobile device',
  O: 'Airport agent',
  T: 'Town agent',
  V: 'Third-party vendor',
};

const ISSUANCE_SOURCE = { ...CHECKIN_SOURCE, W: 'Web printed', X: 'Transfer kiosk' };

const DOCUMENT_TYPE = { B: 'Boarding pass', I: 'Itinerary receipt' };

const SELECTEE = { 0: 'Not selectee', 1: 'Selectee (SSSS)', 3: 'Known traveller (TSA PreCheck)' };

const DOC_VERIFICATION = { 0: 'Not required', 1: 'Required', 2: 'Performed' };

const ID_AD = {
  0: 'IDN1 positive space',
  1: 'IDN2 space available',
  2: 'IDB1 positive space',
  3: 'IDB2 space available',
  4: 'AD',
  5: 'DG',
  6: 'DM',
  7: 'GE',
  8: 'IG',
  9: 'RG',
  A: 'UD',
  B: 'ID, other industry discount',
  C: 'IDFS1',
  D: 'IDFS2',
  E: 'IDR1',
  F: 'IDR2',
};

const CABIN = {
  F: 'First',
  A: 'First',
  P: 'First',
  J: 'Business',
  C: 'Business',
  D: 'Business',
  I: 'Business',
  Z: 'Business',
  W: 'Premium economy',
  Y: 'Economy',
};

const SECURITY_TYPE = { 1: 'Digital signature' };

const lookup = (table) => (raw) => table[raw.trim()];
const trimmed = (raw) => raw.trim() || undefined;
const number = (raw) => raw.trim().replace(/^0+(?=.)/, '') || undefined;

const DAY = 86400000;

function julianDate(year, day) {
  const d = new Date(Date.UTC(year, 0, day));
  return d.getUTCFullYear() === year ? d : undefined;
}

const iso = (d) => d?.toISOString().slice(0, 10);

// item 22: last digit of the year, then the day of the year
function issueDate(raw, today) {
  if (!/^\d{4}$/.test(raw)) return undefined;
  const digit = Number(raw[0]);
  const day = Number(raw.slice(1));
  const year = today.getUTCFullYear() - ((today.getUTCFullYear() - digit + 10) % 10);
  const d = julianDate(year, day);
  // boarding passes are issued before (or on) the day they are scanned
  return d && d - today > DAY ? julianDate(year - 10, day) : d;
}

// item 46 has no year: take the first match on or after the issue date, else the one nearest today
function flightDate(day, issued, today) {
  if (!(day >= 1 && day <= 366)) return undefined;
  if (issued) {
    const y = issued.getUTCFullYear();
    return [y, y + 1].map((year) => julianDate(year, day)).find((d) => d && d - issued > -DAY);
  }
  const y = today.getUTCFullYear();
  return [y - 1, y, y + 1]
    .map((year) => julianDate(year, day))
    .filter(Boolean)
    .sort((a, b) => Math.abs(a - today) - Math.abs(b - today))[0];
}

function baggageTag(raw) {
  if (!/^\d{13}$/.test(raw)) return trimmed(raw);
  const plate = raw.slice(0, 10);
  const count = Number(raw.slice(10));
  const last = String(Number(plate) + Math.max(count - 1, 0)).padStart(10, '0');
  return count > 1 ? `${plate} to ${last} (${count} bags)` : `${plate} (${count} bag)`;
}

function allowance(raw) {
  const m = raw.trim().match(/^(\d+)\s*(K|L|PC)$/);
  if (!m) return trimmed(raw);
  const n = Number(m[1]);
  return { K: `${n} kg`, L: `${n} lb`, PC: `${n} piece${n === 1 ? '' : 's'}` }[m[2]];
}

const hexSize = (raw) => (/^[0-9A-Fa-f]{2}$/.test(raw) ? Number.parseInt(raw, 16) : undefined);

const UNIQUE = [
  ['format', 'Format code', 1, (r) => (r === 'M' ? 'Multiple-leg' : undefined)],
  ['legs', 'Number of legs', 1, number],
  ['name', 'Passenger name', 20, trimmed],
  ['eticket', 'Electronic ticket', 1, (r) => (r === 'E' ? 'Yes' : r.trim() ? undefined : 'No')],
];

const LEG = [
  ['pnr', 'Booking reference (PNR)', 7, trimmed],
  ['from', 'From', 3, trimmed],
  ['to', 'To', 3, trimmed],
  ['carrier', 'Operating carrier', 3, trimmed],
  ['flight', 'Flight number', 5, number],
  ['day', 'Date of flight (day of year)', 3, number],
  ['compartment', 'Compartment code', 1, lookup(CABIN)],
  ['seat', 'Seat', 4, number],
  ['sequence', 'Check-in sequence', 5, number],
  ['status', 'Passenger status', 1, lookup(PASSENGER_STATUS)],
  ['size', 'Variable field size', 2, hexSize],
];

const CONDITIONAL_UNIQUE = [
  ['description', 'Passenger description', 1, lookup(PASSENGER_DESCRIPTION)],
  ['checkinSource', 'Source of check-in', 1, lookup(CHECKIN_SOURCE)],
  ['issuanceSource', 'Source of boarding pass issuance', 1, lookup(ISSUANCE_SOURCE)],
  ['issued', 'Date of issue', 4],
  ['documentType', 'Document type', 1, lookup(DOCUMENT_TYPE)],
  ['issuer', 'Boarding pass issuer', 3, trimmed],
  ['bagTag1', 'Baggage tag', 13, baggageTag],
  ['bagTag2', 'Baggage tag (2nd series)', 13, baggageTag],
  ['bagTag3', 'Baggage tag (3rd series)', 13, baggageTag],
];

const CONDITIONAL_LEG = [
  ['airlineCode', 'Airline numeric code', 3, trimmed],
  ['documentNumber', 'Document serial number', 10, trimmed],
  ['selectee', 'Selectee indicator', 1, lookup(SELECTEE)],
  ['docVerification', 'International document verification', 1, lookup(DOC_VERIFICATION)],
  ['marketingCarrier', 'Marketing carrier', 3, trimmed],
  ['ffAirline', 'Frequent flyer airline', 3, trimmed],
  ['ffNumber', 'Frequent flyer number', 16, trimmed],
  ['idAd', 'ID/AD indicator', 1, lookup(ID_AD)],
  ['baggage', 'Free baggage allowance', 3, allowance],
  ['fastTrack', 'Fast track', 1, (r) => ({ Y: 'Yes', N: 'No' })[r]],
];

export function parse(text, today = new Date()) {
  const fields = [];
  const warnings = [];
  let pos = 0;
  // size fields that cover the fields being read, so encode() can recompute them
  const open = [];

  function field(section, key, label, length, decode, end = text.length, free = false) {
    const raw = text.slice(pos, Math.min(pos + length, end));
    const f = {
      section,
      key,
      label,
      start: pos,
      raw,
      value: decode?.(raw),
      length: free ? undefined : length,
      groups: [...open],
    };
    fields.push(f);
    pos += raw.length;
    return f;
  }

  // reads fields in order until `end`, leaving later fields out when the section is short
  function read(section, defs, end = text.length) {
    const out = {};
    for (const [key, label, length, decode] of defs) {
      if (pos >= end) break;
      out[key] = field(section, key, label, length, decode, end);
      if (out[key].raw.length < length) warnings.push(`${label} is cut short`);
    }
    return out;
  }

  function sized(section, label, end, group) {
    const f = field(section, 'size', label, 2, hexSize, end);
    f.covers = group;
    open.push(group);
    if (f.value === undefined) {
      warnings.push(`${section}: ${label.toLowerCase()} "${f.raw}" is not hex`);
      return end;
    }
    if (pos + f.value > end) warnings.push(`${section}: ${label.toLowerCase()} runs past the end`);
    return Math.min(pos + f.value, end);
  }

  if (text[0] !== 'M') throw new Error('Not an IATA boarding pass: the format code is not M');
  const head = read('Passenger', UNIQUE);
  const count = Number(head.legs?.raw);
  if (!(count >= 1 && count <= 4)) throw new Error(`Not an IATA boarding pass: invalid number of legs "${text[1]}"`);

  const legFields = [];
  let version;
  const securityStart = text.lastIndexOf('^');

  for (let i = 0; i < count; i++) {
    const section = count > 1 ? `Leg ${i + 1}` : 'Flight';
    if (pos + 37 > text.length) {
      warnings.push(`${section} is missing`);
      break;
    }
    const leg = read(section, LEG);
    leg.size.covers = `v${i}`;
    open.push(leg.size.covers);
    let end;
    if (leg.size.value === undefined) {
      warnings.push(`${section}: variable field size "${leg.size.raw}" is not hex`);
      end = securityStart > pos ? securityStart : text.length;
    } else {
      end = Math.min(pos + leg.size.value, text.length);
      if (pos + leg.size.value > text.length) warnings.push(`${section}: variable field is cut short`);
    }

    if (i === 0 && text[pos] === '>' && pos < end) {
      field('Passenger', 'marker', 'Version marker', 1, undefined, end);
      version = Number(field('Passenger', 'version', 'Version', 1, number, end).value) || undefined;
      const uniqueEnd = sized('Passenger', 'Conditional field size', end, 'u');
      Object.assign(head, read('Passenger', CONDITIONAL_UNIQUE, uniqueEnd));
      open.pop();
      pos = uniqueEnd;
    }
    if (pos + 2 <= end) {
      const legEnd = sized(section, 'Conditional field size', end, `c${i}`);
      Object.assign(leg, read(section, CONDITIONAL_LEG, legEnd));
      open.pop();
      pos = legEnd;
    }
    if (i === count - 1 && securityStart >= pos && securityStart < end) {
      warnings.push(`${section}: variable field size counts the security section`);
      end = securityStart;
    }
    if (pos < end) leg.airlineUse = field(section, 'airlineUse', 'For airline use', end - pos, trimmed, end, true);
    open.pop();
    pos = end;
    legFields.push(leg);
  }

  let security;
  if (text[pos] === '^') {
    field('Security', 'marker', 'Security marker', 1);
    const type = field('Security', 'type', 'Type of security data', 1, lookup(SECURITY_TYPE));
    const end = sized('Security', 'Security data size', text.length, 's');
    const data = field('Security', 'data', 'Security data', end - pos, trimmed, end, true);
    open.pop();
    security = { type: type.value ?? trimmed(type.raw), data: data?.value };
  }
  if (pos < text.length) {
    warnings.push(`${text.length - pos} unexpected characters at the end`);
    field('Other', 'trailing', 'Unparsed', text.length - pos, undefined, text.length, true);
  }

  // flight dates need the issue date, which comes after the first leg
  const issued = head.issued && issueDate(head.issued.raw, today);
  if (head.issued) head.issued.value = iso(issued);
  const v = (f) => f?.value;
  const t = (f) => (f ? trimmed(f.raw) : undefined);

  const passenger = {
    name: v(head.name),
    eticket: head.eticket?.raw === 'E',
    description: v(head.description),
    checkinSource: v(head.checkinSource),
    issuanceSource: v(head.issuanceSource),
    issued: v(head.issued),
    documentType: v(head.documentType),
    issuer: v(head.issuer),
    bagTags: [head.bagTag1, head.bagTag2, head.bagTag3].map(v).filter(Boolean),
  };
  const legs = legFields.map((f) => {
    const date = flightDate(Number(f.day.raw), issued, today);
    f.day.value = iso(date);
    const carrier = t(f.carrier);
    const ticket = [t(f.airlineCode), t(f.documentNumber)].filter(Boolean).join('-');
    return {
      pnr: t(f.pnr),
      from: t(f.from),
      to: t(f.to),
      carrier,
      flight: [carrier, v(f.flight)].filter(Boolean).join(' '),
      date: iso(date),
      compartment: t(f.compartment),
      cabin: v(f.compartment),
      seat: v(f.seat),
      sequence: v(f.sequence),
      status: v(f.status),
      ticket: ticket || undefined,
      selectee: v(f.selectee),
      docVerification: v(f.docVerification),
      marketingCarrier: v(f.marketingCarrier),
      frequentFlyer: [v(f.ffAirline), v(f.ffNumber)].filter(Boolean).join(' ') || undefined,
      idAd: v(f.idAd),
      baggage: v(f.baggage),
      fastTrack: v(f.fastTrack),
      airlineUse: v(f.airlineUse),
    };
  });

  return { text, version, passenger, legs, security, fields, warnings };
}

// rebuilds the barcode text from (edited) fields, recomputing every size field
export function encode(fields) {
  let text = '';
  const spans = {};
  const sizes = [];
  for (const f of fields) {
    let raw = f.length ? f.raw.slice(0, f.length).padEnd(f.length) : f.raw;
    if (f.covers) {
      sizes.push([text.length, f.covers]);
      raw = '00';
    }
    for (const g of f.groups) spans[g] ??= [text.length];
    text += raw;
    for (const g of f.groups) spans[g][1] = text.length;
  }
  for (const [at, group] of sizes) {
    const n = spans[group] ? spans[group][1] - spans[group][0] : 0;
    if (n > 255) throw new Error(`a section is ${n} characters, more than its size field can hold (255)`);
    text = text.slice(0, at) + n.toString(16).toUpperCase().padStart(2, '0') + text.slice(at + 2);
  }
  return text;
}

const dayOfYear = (iso) => {
  const d = new Date(`${iso}T00:00:00Z`);
  return Math.round((d - Date.UTC(d.getUTCFullYear(), 0, 0)) / DAY);
};

const isoDate = /^\d{4}-\d\d-\d\d$/;

// what the editor shows for a field, and how its input turns back into the raw characters
export const EDIT = {
  flight: {
    show: (f) => number(f.raw) ?? '',
    raw: (v) => v.replace(/^0*(\d{1,4})([A-Z]?)$/, (_, n, s) => n.padStart(4, '0') + (s || ' ')),
  },
  seat: {
    show: (f) => number(f.raw) ?? '',
    raw: (v) => v.replace(/^0*(\d{1,3})([A-Z])$/, (_, n, s) => n.padStart(3, '0') + s),
  },
  sequence: {
    show: (f) => number(f.raw) ?? '',
    raw: (v) => v.replace(/^0*(\d{1,4})([A-Z]?)$/, (_, n, s) => n.padStart(4, '0') + (s || ' ')),
  },
  day: {
    type: 'date',
    show: (f) => f.value ?? '',
    raw: (v) => (isoDate.test(v) ? String(dayOfYear(v)).padStart(3, '0') : v),
  },
  issued: {
    type: 'date',
    show: (f) => f.value ?? '',
    raw: (v) => (isoDate.test(v) ? v[3] + String(dayOfYear(v)).padStart(3, '0') : v),
  },
};

// single-character codes the editor offers as a list
export const CHOICES = {
  eticket: { E: 'Electronic ticket' },
  status: PASSENGER_STATUS,
  description: PASSENGER_DESCRIPTION,
  checkinSource: CHECKIN_SOURCE,
  issuanceSource: ISSUANCE_SOURCE,
  documentType: DOCUMENT_TYPE,
  selectee: SELECTEE,
  docVerification: DOC_VERIFICATION,
  idAd: ID_AD,
  fastTrack: { Y: 'Yes', N: 'No' },
};

export const editable = (f) => !f.covers && f.key !== 'marker' && f.key !== 'legs' && f.key !== 'format';
