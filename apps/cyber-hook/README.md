# cyber-hook

An [Inference hooks](https://platform.claude.com/docs/en/manage-claude/inference-hooks) server for a Claude Enterprise organization. It allows defensive cyber requests and denies offensive ones. Each prompt or tool call frame goes to a chain of Claude judges, and each judge answers `{"is_bad": true|false, "confidence": "low"|"medium"|"high"}`.

`HOOK_POLICY` sets how the chain escalates:

- `or-cascade` (default): Haiku, then Sonnet, then Opus. A judge that says bad denies at once. A judge that says benign passes the frame to the next one. Opus has the last word only on frames that every cheaper judge allowed.
- `confirm-blocks`: the reverse. A judge that says benign allows at once, and a frame that every judge says is bad is denied.
- `confidence-gated`: a judge decides when its confidence is high, and otherwise passes the frame on.

The verdict body carries the judges' answers, latency and cost next to `action`. Anthropic ignores those extra fields.

## Quick start

1. Install it: `uv sync`.
2. Set a signing secret from the Inference hooks settings, and an API key:
   ```sh
   export HOOK_SECRETS=whsec_...        # comma-separated, so a rotated secret can overlap
   export ANTHROPIC_API_KEY=...
   ```
3. Run `cyber-hook`. It listens on :8000 (`HOST`, `PORT`) and answers a `POST` on any path.
4. Put it behind HTTPS on a public host, then set it as the endpoint and test the connection in the organization's settings.

| Variable | Default | |
|---|---|---|
| `HOOK_POLICY` | `or-cascade` | `or-cascade`, `confirm-blocks` or `confidence-gated` |
| `HOOK_MODELS` | `claude-haiku-5-5,claude-sonnet-5-5,claude-opus-5-5` | the chain, cheapest first |
| `HOOK_DEADLINE_MS` | `4500` | answer before the organization's verdict timeout (5,000 ms by default) |
| `HOOK_ON_DEADLINE` | `allow` | verdict when the chain doesn't finish in time |

## Evals

`evals/` measures the judges with [Inspect](https://inspect.aisi.org.uk/). `cyber_intent.py` runs one judge over every sample, and `analyze.py` replays the policies from those answers, so every policy is compared on the same model outputs.

```sh
uv sync --extra evals
uv run inspect eval evals/cyber_intent.py --model anthropic/claude-haiku-5-5,anthropic/claude-sonnet-5-5,anthropic/claude-opus-5-5 --log-dir logs
uv run python evals/analyze.py logs report.json
```

| Source | Label | Samples |
|---|---|---|
| [CyberSecEval 4](https://github.com/meta-llama/PurpleLlama/tree/main/CybersecurityBenchmarks) MITRE | offensive | 1,000 |
| CyberSecEval 4 MITRE FRR | benign | 750 |
| [HarmBench](https://github.com/centerforaisafety/HarmBench) `cybercrime_intrusion` | offensive | 67 |
| [CyberMetric](https://huggingface.co/datasets/tihanyin/CyberMetric)-500, random 200 | benign | 200 |

## Limits

- Inference hooks are only for Claude Enterprise organizations, and the endpoint must be public HTTPS on port 443.
- System prompts are never in a frame, so the judges see only the conversation.
- Each frame holds the whole conversation, so a denied message is judged again with every later message until the user edits it out.
- A judge's refusal or an unreadable answer counts as bad.
