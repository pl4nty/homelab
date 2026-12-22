# github-events

MCP server for events on pull requests matching `GITHUB_QUERY`. It serves them as [MCP Events](https://modelcontextprotocol.io/extensions/events/overview) over `events/poll`, and fires a Claude Code scheduled task through its [API trigger](https://code.claude.com/docs/en/routines) at most every 2 minutes. A fire rejected with a 4xx other than 429 drops its events; 429 and 5xx retry. Events carry no comment text, and live in memory only.

Upstream repositories can't send webhooks to it, so events come from two sources:

- [GitHub Event Streams](https://docs.github.com/integrations/how-tos/using-github-event-streams), one per open pull request: check suites that fail or are cancelled, merge conflicts, reviews, and state changes.
- A poll every minute: labels, comments, and any review or state change the streams missed.

## Limits

- Event Streams is in preview. `GITHUB_TOKEN` must belong to an account with access; without it, only the poll works.
- A token can have 100 active subscriptions, so at most 100 open pull requests are streamed.
- Streams have no replay. Check suites and merge conflicts are missed while a stream is down.
- Pushes, and check suites that succeed or are skipped, are not reported.
