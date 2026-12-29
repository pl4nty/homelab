const token = process.env.GITHUB_TOKEN!.replace(/^Bearer /, '');
const query = process.env.GITHUB_QUERY!;
const webhookUrl = process.env.CLAUDE_WEBHOOK_URL!;
const webhookToken = process.env.CLAUDE_WEBHOOK_TOKEN!;
const name = 'github.pull_request';

type PullRequest = { repository: { nameWithOwner: string }; number: number; title: string; url: string };
type TimelineItem = {
  __typename: string;
  id: string;
  createdAt: string;
  actor?: { login: string };
  author?: { login: string };
  label?: { name: string };
  state?: string;
};
type Event = { eventId: string; name: string; timestamp: string; data: unknown; cursor: string };
const events: Event[] = [];
const seen = new Set<string>();
const started = new Date();
let since = started;
const pending: string[] = [];
let nextFire = 0;
let baselined = false;
const streams = new Map<string, AbortController>();

async function github(path: string, init: RequestInit) {
  const res = await fetch(new URL(path, 'https://api.github.com'), {
    ...init,
    headers: { Authorization: `Bearer ${token}`, ...init.headers },
  });
  if (!res.ok) throw new Error(`${path} ${res.status} ${await res.text()}`);
  return res;
}

const actor = 'actor { login } createdAt';
const types: Record<string, string> = {
  LabeledEvent: `${actor} label { name }`,
  UnlabeledEvent: `${actor} label { name }`,
  PullRequestReview: 'author { login } createdAt state',
  IssueComment: 'author { login } createdAt',
  MergedEvent: actor,
  ClosedEvent: actor,
  ReopenedEvent: actor,
};
const itemTypes = Object.keys(types).map((t) => t.replace(/(?<!^)[A-Z]/g, '_$&').toUpperCase());

const fragment = `fragment pr on PullRequest {
  url title repository { nameWithOwner } number
  timelineItems(since: $since, first: 100, itemTypes: [${itemTypes}]) { nodes {
    __typename ... on Node { id }
    ${Object.entries(types)
      .map(([t, f]) => `... on ${t} { ${f} }`)
      .join(' ')}
  } }
}`;

async function graphql(query: string, variables: Record<string, string>) {
  const res = await github('/graphql', {
    method: 'POST',
    body: JSON.stringify({ query: `${query} ${fragment}`, variables }),
  });
  const { data, errors } = await res.json();
  if (errors) throw new Error(JSON.stringify(errors));
  return data;
}

function publish({ repository, number, title, url }: PullRequest, changes: string[]) {
  const pull = { repo: repository.nameWithOwner, number, title, url, changes };
  const cursor = String(events.length + 1);
  events.push({ eventId: cursor, name, timestamp: new Date().toISOString(), data: pull, cursor });
  pending.push(`${pull.repo}#${number} ${title}\n${url}\n${changes.map((c) => `- ${c}`).join('\n')}`);
}

function publishTimeline(pr: PullRequest & { timelineItems: { nodes: TimelineItem[] } }) {
  const changes = [];
  for (const item of pr.timelineItems.nodes) {
    if (seen.has(item.id)) continue;
    seen.add(item.id);
    // the first poll reaches back before the start, to items the previous run handled
    if (!baselined && new Date(item.createdAt) < started) continue;
    const who = (item.actor ?? item.author)?.login ?? 'ghost';
    changes.push(`${item.__typename} ${item.label?.name ?? item.state ?? ''} by ${who}`.replace('  ', ' '));
  }
  if (changes.length) publish(pr, changes);
}

// the search index lags, so windows overlap by 5 minutes and seen item ids are skipped
const from = () => new Date(since.getTime() - 300_000).toISOString();

async function poll() {
  const start = new Date();
  const data = await graphql(
    `query($q: String!, $open: String!, $since: DateTime!) {
      search(type: ISSUE, query: $q, first: 100) { nodes { ...pr } }
      open: search(type: ISSUE, query: $open, first: 100) { nodes { ... on PullRequest {
        url title repository { nameWithOwner } number
      } } }
    }`,
    { q: `${query} updated:>=${from().slice(0, 19)}Z`, open: `${query} is:open`, since: from() },
  );
  since = start;
  data.search.nodes.forEach(publishTimeline);
  baselined = true;

  const open = new Map<string, PullRequest>(data.open.nodes.map((pr: PullRequest) => [pr.url, pr]));
  for (const [url, controller] of streams) if (!open.has(url)) controller.abort();
  for (const [url, pr] of open) {
    if (streams.has(url)) continue;
    const controller = new AbortController();
    streams.set(url, controller);
    stream(pr, controller.signal)
      .catch((e) => controller.signal.aborted || console.error(e))
      .finally(() => streams.delete(url));
  }
}

const streamPrefix = 'com.github.pull_request.';
const streamTypes = ['check_suite.status.changed.v1', 'merge_conflict.v1', 'review.submitted.v1', 'state.changed.v1'];
const ignoredConclusions = ['success', 'neutral', 'skipped', 'stale'];

async function stream(pr: PullRequest, signal: AbortSignal) {
  while (!signal.aborted) {
    // returns the active subscription if there is one
    const created = await github('/event-subscriptions', {
      method: 'POST',
      body: JSON.stringify({ resource_url: pr.url, event_types: streamTypes.map((t) => streamPrefix + t) }),
      signal,
    });
    const { id } = await created.json();
    const idle = new AbortController();
    // heartbeats arrive every 15 seconds
    const timer = setTimeout(() => idle.abort(new Error(`${pr.url} stream idle`)), 45_000);
    try {
      const res = await github(`/event-subscriptions/${id}/events`, {
        headers: { Accept: 'text/event-stream' },
        signal: AbortSignal.any([signal, idle.signal]),
      });
      let buffer = '';
      for await (const chunk of res.body!.pipeThrough(new TextDecoderStream())) {
        timer.refresh();
        const frames = (buffer + chunk).split('\n\n');
        buffer = frames.pop()!;
        for (const frame of frames) {
          const data = frame.match(/^data: ?(.*)$/m)?.[1];
          if (data) receive(pr, JSON.parse(data)).then(fire).catch(console.error);
        }
      }
    } catch (e) {
      if ((e as { code?: string }).code !== 'ECONNRESET') throw e;
    } finally {
      clearTimeout(timer);
      if (signal.aborted) await github(`/event-subscriptions/${id}`, { method: 'DELETE' });
    }
    await Bun.sleep(5_000 + Math.random() * 10_000);
  }
}

async function receive(pr: PullRequest, event: { id: string; type?: string; data: { conclusion?: string } }) {
  if (seen.has(event.id)) return;
  seen.add(event.id);
  switch (event.type?.replace(streamPrefix, '')) {
    case 'check_suite.status.changed.v1':
      if (!ignoredConclusions.includes(event.data.conclusion!)) publish(pr, [`CheckSuite ${event.data.conclusion}`]);
      break;
    case 'merge_conflict.v1':
      publish(pr, ['MergeConflict']);
      break;
    case 'review.submitted.v1':
    case 'state.changed.v1': {
      const { resource } = await graphql('query($url: URI!, $since: DateTime!) { resource(url: $url) { ...pr } }', {
        url: pr.url,
        since: from(),
      });
      publishTimeline(resource);
    }
  }
}

// the fire endpoint allows 30 runs per hour per scheduled task, and 65,536 characters per run
async function fire() {
  if (!pending.length || Date.now() < nextFire) return;
  nextFire = Date.now() + 120_000;
  while (pending.join('\n\n').length > 65_536) pending.shift();
  const count = pending.length;
  const res = await fetch(webhookUrl, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${webhookToken}`,
      'anthropic-beta': 'experimental-cc-routine-2026-04-01',
      'anthropic-version': '2023-06-01',
      'content-type': 'application/json',
    },
    body: JSON.stringify({ text: pending.join('\n\n') }),
  });
  if (!res.ok) {
    nextFire = Date.now() + 600_000;
    throw new Error(`fire ${res.status} ${await res.text()}`);
  }
  pending.splice(0, count);
}

setInterval(() => poll().then(fire).catch(console.error), 60_000);
poll().then(fire).catch(console.error);

// PID 1 ignores SIGTERM unless it is handled, so a rollout took the full 30 second grace period.
// events live in memory only, so send what is left
process.once('SIGTERM', async () => {
  await poll().catch(console.error);
  nextFire = 0;
  await fire().catch(console.error);
  process.exit();
});

const methods: Record<string, (params: Record<string, unknown>) => unknown> = {
  initialize: (params) => ({
    protocolVersion: params.protocolVersion,
    capabilities: { extensions: { 'io.modelcontextprotocol/events': {} } },
    serverInfo: { name: 'github-events', version: '0.1.0' },
  }),
  ping: () => ({}),
  'events/list': () => ({
    resultType: 'complete',
    events: [
      {
        name,
        description: `Timeline, failed check suite and merge conflict events on pull requests matching "${query}"`,
        delivery: ['poll'],
      },
    ],
  }),
  'events/poll': ({ cursor }) => {
    const after = cursor == null ? events.length : Number(cursor);
    return {
      resultType: 'complete',
      events: events.slice(after),
      cursor: String(events.length),
      truncated: false,
      hasMore: false,
      nextPollMs: 60_000,
    };
  },
};

Bun.serve({
  port: 8080,
  async fetch(req) {
    if (req.method !== 'POST') return new Response(null, { status: 405 });
    const { id, method, params } = await req.json();
    if (id === undefined) return new Response(null, { status: 202 });
    const result = methods[method]?.(params ?? {});
    return Response.json(
      result
        ? { jsonrpc: '2.0', id, result }
        : { jsonrpc: '2.0', id, error: { code: -32601, message: `Method not found: ${method}` } },
    );
  },
});
