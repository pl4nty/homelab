# Working with me

- Keep replies, PR bodies and code comments short. A few sentences is enough for most PRs.
- Start with the smallest change that works. Check how upstream solves a problem before writing custom code.
- When I ask a question or for a draft, answer in the chat. Before you open a PR, check that one isn't already open.
- Restate the symptom I reported, including when it happens, before you name a cause.
- Try a command or request before you say it's unavailable, and quote the error.
- Check a fix where I'll see it, such as the preview URL or the running service, before you call it done. If you can't, say so.
- Don't schedule check-ins on a PR unless I ask.

# Tools

- Ask log and MCP tools for little: filter, use a short time range, and start with about 100 lines. Kubernetes node stats and CI logs can exceed 300,000 characters. If a result is saved to a file, parse it with a script.
- Render Helm charts with `helm template` before parsing their YAML.
- Stop processes by PID. `pkill -f` can match its own shell and kill the rest of the command.

# Cloud sessions

- Use REST through `gh api`. GraphQL and `gh pr` are blocked.
- If GitHub refuses a public upstream repo, use `add_repo` or clone it.
- Docker is installed but not running. Try starting `dockerd` in the background first.
