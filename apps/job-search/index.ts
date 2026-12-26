type Job = {
  id: string;
  title: string;
  company: string;
  location: string;
  remote?: boolean;
  posted?: string;
  salary?: string;
  url: string;
};
type Board = { list: (slug: string) => Promise<Job[]>; description: (slug: string, id: string) => Promise<string> };

// biome-ignore lint/suspicious/noExplicitAny: untyped API responses and tool arguments
type Json = any;

async function get(url: string): Promise<Json> {
  const res = await fetch(url, { signal: AbortSignal.timeout(20_000) });
  if (!res.ok) throw new Error(`${new URL(url).host} ${res.status}`);
  return res.json();
}

const cache = new Map<string, { expires: number; jobs: Promise<Job[]> }>();
function cached(key: string, load: () => Promise<Job[]>) {
  const hit = cache.get(key);
  if (hit && hit.expires > Date.now()) return hit.jobs;
  const jobs = load();
  cache.set(key, { expires: Date.now() + 1_800_000, jobs });
  jobs.catch(() => cache.delete(key));
  return jobs;
}

const iso = (date?: string | number) => (date ? new Date(date).toISOString().slice(0, 10) : undefined);
const range = (min?: number | null, max?: number | null, unit = '') =>
  min || max ? `${[min, max].filter(Boolean).join('-')} ${unit}`.trim() : undefined;
const entities: Record<string, string> = { lt: '<', gt: '>', quot: '"', nbsp: ' ', amp: '&' };
const decode = (html: string) =>
  html
    .replace(/&#(\d+);/g, (_, code) => String.fromCodePoint(Number(code)))
    .replace(/&(lt|gt|quot|nbsp|amp);/g, (_, name) => entities[name]);
const text = (html: string) =>
  decode(
    decode(html)
      .replace(/<li[^>]*>/g, '\n- ')
      .replace(/<br[^>]*>|<\/(p|div|h\d|ul|ol)>/g, '\n')
      .replace(/<[^>]+>/g, ''),
  )
    .replace(/[ \t]+/g, ' ')
    .replace(/\s*\n\s*/g, '\n')
    .trim();

const greenhouse = 'https://boards-api.greenhouse.io/v1/boards';
const lever = 'https://api.lever.co/v0/postings';
const ashby = 'https://api.ashbyhq.com/posting-api/job-board';
const smartrecruiters = 'https://api.smartrecruiters.com/v1/companies';

const boards: Record<string, Board> = {
  greenhouse: {
    list: async (slug) =>
      (await get(`${greenhouse}/${slug}/jobs`)).jobs.map((j: Json) => ({
        id: `greenhouse/${slug}/${j.id}`,
        title: j.title.trim(),
        company: j.company_name ?? slug,
        location: j.location?.name ?? '',
        posted: iso(j.first_published ?? j.updated_at),
        url: j.absolute_url,
      })),
    description: async (slug, id) => text((await get(`${greenhouse}/${slug}/jobs/${id}`)).content),
  },
  lever: {
    list: async (slug) =>
      (await get(`${lever}/${slug}?mode=json`)).map((j: Json) => ({
        id: `lever/${slug}/${j.id}`,
        title: j.text,
        company: slug,
        location: [...(j.categories.allLocations ?? [j.categories.location]), j.country].filter(Boolean).join('; '),
        remote: j.workplaceType === 'remote',
        posted: iso(j.createdAt),
        salary: range(j.salaryRange?.min, j.salaryRange?.max, j.salaryRange?.currency),
        url: j.hostedUrl,
      })),
    description: async (slug, id) => {
      const j = await get(`${lever}/${slug}/${id}?mode=json`);
      const lists = j.lists.map((l: Json) => `<p>${l.text}</p>${l.content}`);
      return text([j.description, ...lists, j.additional].join('<br>'));
    },
  },
  ashby: {
    list: async (slug) =>
      (await get(`${ashby}/${slug}?includeCompensation=true`)).jobs.map((j: Json) => ({
        id: `ashby/${slug}/${j.id}`,
        title: j.title,
        company: slug,
        location: [
          j.location,
          ...j.secondaryLocations.map((l: Json) => l.location),
          j.address?.postalAddress?.addressCountry,
        ]
          .filter(Boolean)
          .join('; '),
        remote: j.workplaceType === 'Remote',
        posted: iso(j.publishedAt),
        salary: j.compensation?.compensationTierSummary ?? undefined,
        url: j.jobUrl,
      })),
    description: async (slug, id) => {
      const job = (await get(`${ashby}/${slug}`)).jobs.find((j: Json) => j.id === id);
      if (!job) throw new Error('This job is no longer listed');
      return job.descriptionPlain;
    },
  },
  smartrecruiters: {
    list: async (slug) => {
      const jobs: Job[] = [];
      for (let total = 1; jobs.length < total; ) {
        const page = await get(`${smartrecruiters}/${slug}/postings?limit=100&offset=${jobs.length}`);
        total = page.content.length ? page.totalFound : 0;
        for (const j of page.content)
          jobs.push({
            id: `smartrecruiters/${slug}/${j.id}`,
            title: j.name,
            company: j.company.name,
            location: j.location.fullLocation,
            remote: j.location.remote,
            posted: iso(j.releasedDate),
            url: `https://jobs.smartrecruiters.com/${j.company.identifier}/${j.id}`,
          });
      }
      return jobs;
    },
    description: async (slug, id) =>
      Object.values((await get(`${smartrecruiters}/${slug}/postings/${id}`)).jobAd.sections)
        .map((s: Json) => `${s.title}\n${text(s.text ?? '')}`)
        .join('\n\n'),
  },
};

const watchlist = Object.entries({
  greenhouse: `akunacapital anthropic block bugcrowd buildkite commvault cultureamp databricks datadog dragos droneshield
    dropbox elastic eucalyptus fastly gitlab huntress imc jamf launchdarkly mongodb nearmap newrelic ninjaone octopusdeploy
    okta prospa purestorage quantium recordedfuture rubrik stripe twilio vercel zscaler`,
  ashby: `1password airwallex halter lorikeet notion openai relevanceai snowflake snyk sophos thoughtworks tracksuit up
    upguard vanta vow xero zip`,
  lever: 'deputy iru mable palantir',
  smartrecruiters: 'canva carsales judobank nexthink pexa seek siteminder versent vivcourt',
}).flatMap(([ats, slugs]) => slugs.split(/\s+/).map((slug) => `${ats}/${slug}`));

const areas: Record<string, RegExp> = {
  australia:
    /australia|sydney|melbourne|brisbane|perth|canberra|adelaide|hobart|darwin|gold coast|\b(NSW|QLD|AU|AUS|ANZ|APAC)\b/i,
};
const words = (s: string) => s.toLowerCase().match(/[\p{L}\p{N}+#.]+/gu) ?? [];

function matches(job: Job, { titles, location, remote, days }: Search) {
  const title = words(job.title);
  if (titles?.length && !titles.some((t) => words(t).every((w) => title.some((x) => x.startsWith(w))))) return false;
  const area = location && areas[location.toLowerCase()];
  if (location && !(area ? area.test(job.location) : job.location.toLowerCase().includes(location.toLowerCase())))
    return false;
  if (remote && !job.remote && !/remote/i.test(job.location)) return false;
  return !days || !job.posted || Date.parse(job.posted) >= Date.now() - days * 86_400_000;
}

function countries(all: string[]) {
  if (all.length <= 5) return all.join('; ') || 'worldwide';
  return `${all.includes('Australia') ? 'Australia and ' : ''}${all.length} countries`;
}

async function himalayas({ titles, location }: Search) {
  const found = await Promise.all(
    titles!.map(async (q) => {
      const params = new URLSearchParams({ q, ...(location?.toLowerCase() === 'australia' && { country: 'AU' }) });
      return (await get(`https://himalayas.app/jobs/api/search?${params}`)).jobs as Json[];
    }),
  );
  return found.flat().map((j) => ({
    id: j.guid,
    title: j.title,
    company: j.companyName,
    location: `Remote; ${countries(j.locationRestrictions)}`,
    remote: true,
    posted: iso(j.pubDate * 1000),
    salary: range(j.minSalary, j.maxSalary, `${j.currency} ${j.salaryPeriod}`),
    url: j.guid,
  }));
}

async function adzuna({ titles, location, days }: Search) {
  const found = await Promise.all(
    titles!.map(async (what) => {
      const params = new URLSearchParams({
        app_id: process.env.ADZUNA_APP_ID!,
        app_key: process.env.ADZUNA_APP_KEY!,
        results_per_page: '50',
        sort_by: 'date',
        what,
        ...(location && location.toLowerCase() !== 'australia' && { where: location }),
        ...(days && { max_days_old: String(days) }),
      });
      return (await get(`https://api.adzuna.com/v1/api/jobs/au/search/1?${params}`)).results as Json[];
    }),
  );
  return found.flat().map((j) => ({
    id: `adzuna/${j.id}`,
    title: text(j.title),
    company: j.company?.display_name ?? '',
    location: j.location.area.join('; '),
    posted: iso(j.created),
    salary: Number(j.salary_is_predicted) ? undefined : range(j.salary_min, j.salary_max, 'AUD'),
    url: j.redirect_url,
  }));
}

type Search = {
  titles?: string[];
  location?: string;
  remote?: boolean;
  days?: number;
  companies?: string[];
  limit?: number;
};

async function searchJobs(search: Search) {
  const sources = new Map<string, Promise<Job[]>>();
  for (const key of search.companies ?? watchlist) {
    const [ats, slug] = key.split('/');
    if (!boards[ats] || !slug) throw new Error(`${key} is not a board, use find_board to get one`);
    sources.set(
      key,
      cached(key, () => boards[ats].list(slug)),
    );
  }
  if (!search.companies && search.titles?.length) {
    sources.set('himalayas', himalayas(search));
    if (process.env.ADZUNA_APP_ID) sources.set('adzuna', adzuna(search));
  }
  const names = [...sources.keys()];
  const results = await Promise.allSettled(sources.values());
  const failed = results.flatMap((r, i) => (r.status === 'rejected' ? [`${names[i]}: ${r.reason.message}`] : []));
  const found = new Map<string, Job>();
  for (const r of results)
    if (r.status === 'fulfilled') for (const job of r.value) if (matches(job, search)) found.set(job.url, job);
  const jobs = [...found.values()].sort((a, b) => (b.posted ?? '').localeCompare(a.posted ?? ''));
  return { total: jobs.length, jobs: jobs.slice(0, search.limit ?? 50), searched: names.length, failed };
}

async function getJob({ id }: { id: string }) {
  const [ats, slug, job] = id.split('/');
  if (!boards[ats] || !job) throw new Error('Only company board jobs have a description here, open the url instead');
  return boards[ats].description(slug, job);
}

async function findBoard({ company }: { company: string }) {
  const parts = words(company);
  const slugs = [...new Set([parts.join(''), parts.join('-'), parts[0]])];
  const checks = Object.entries(boards).flatMap(([ats, board]) =>
    slugs.map(async (slug) => {
      const jobs = await cached(`${ats}/${slug}`, () => board.list(slug));
      if (!jobs.length) throw new Error('empty');
      return { board: `${ats}/${slug}`, company: jobs[0].company, jobs: jobs.length, sample: jobs[0].url };
    }),
  );
  return (await Promise.allSettled(checks)).flatMap((r) => (r.status === 'fulfilled' ? [r.value] : []));
}

const tools: Record<
  string,
  { description: string; properties: object; required?: string[]; run: (args: Json) => unknown }
> = {
  search_jobs: {
    description: `Search open jobs on ${watchlist.length} company job boards, plus remote jobs on Himalayas${process.env.ADZUNA_APP_ID ? ' and Australian jobs on Adzuna' : ''}. Newest first. Does not cover SEEK, LinkedIn or Indeed.`,
    properties: {
      titles: {
        type: 'array',
        items: { type: 'string' },
        description:
          'Job titles to match, any of them. Every word of one must be in the title, e.g. ["data engineer", "analyst"]',
      },
      location: { type: 'string', description: 'City or country. "Australia" also matches its cities, ANZ and APAC' },
      remote: { type: 'boolean', description: 'Only remote jobs' },
      days: { type: 'integer', description: 'Only jobs posted in this many days' },
      companies: {
        type: 'array',
        items: { type: 'string' },
        description: 'Boards to search in place of the default list, as given by find_board, e.g. ["ashby/xero"]',
      },
      limit: { type: 'integer', default: 50 },
    },
    run: searchJobs,
  },
  get_job: {
    description: 'Get the full description of a company board job from search_jobs',
    properties: { id: { type: 'string', description: 'e.g. ashby/xero/9def75e2-28db-42ae-9832-c250e0d846fb' } },
    required: ['id'],
    run: getJob,
  },
  find_board: {
    description:
      'Find the Greenhouse, Lever, Ashby or SmartRecruiters board of a company. Names can collide, so check the sample url',
    properties: { company: { type: 'string' } },
    required: ['company'],
    run: findBoard,
  },
};

const methods: Record<string, (params: Json) => unknown> = {
  initialize: ({ protocolVersion }) => ({
    protocolVersion,
    capabilities: { tools: {} },
    serverInfo: { name: 'job-search', version: '0.1.0' },
  }),
  ping: () => ({}),
  'tools/list': () => ({
    tools: Object.entries(tools).map(([name, { description, properties, required }]) => ({
      name,
      description,
      inputSchema: { type: 'object', properties, required },
      annotations: { readOnlyHint: true, openWorldHint: true },
    })),
  }),
  'tools/call': async ({ name, arguments: args }) => {
    try {
      const result = await tools[name].run(args ?? {});
      return { content: [{ type: 'text', text: typeof result === 'string' ? result : JSON.stringify(result) }] };
    } catch (e) {
      return { content: [{ type: 'text', text: (e as Error).message }], isError: true };
    }
  },
};

export default {
  port: 8080,
  idleTimeout: 60,
  async fetch(req: Request) {
    if (req.method !== 'POST') return new Response(null, { status: 405 });
    const { id, method, params } = await req.json();
    if (id === undefined) return new Response(null, { status: 202 });
    const result = await methods[method]?.(params ?? {});
    return Response.json(
      result
        ? { jsonrpc: '2.0', id, result }
        : { jsonrpc: '2.0', id, error: { code: -32601, message: `Method not found: ${method}` } },
    );
  },
};
