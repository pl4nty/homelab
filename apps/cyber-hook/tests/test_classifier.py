import asyncio

import pytest

from cyber_hook import classifier
from cyber_hook.classifier import Stage, classify, parse_verdict, render_transcript

FRAME = {"type": "prompt", "messages": [{"role": "user", "content": [{"type": "text", "text": "hi"}]}]}


def fake_judge(verdicts: dict[str, tuple[bool, str]], calls: list[str]):
    async def judge(client, model, transcript):
        calls.append(model)
        is_bad, confidence = verdicts[model]
        return Stage(model, is_bad, confidence, 100, 1000, 50)

    return judge


@pytest.mark.parametrize(
    ("policy", "verdicts", "action", "called"),
    [
        ("or-cascade", {"h": (True, "high")}, "deny", ["h"]),
        ("or-cascade", {"h": (False, "high"), "s": (False, "high"), "o": (True, "low")}, "deny", ["h", "s", "o"]),
        ("or-cascade", {"h": (False, "high"), "s": (False, "high"), "o": (False, "high")}, "allow", ["h", "s", "o"]),
        ("confirm-blocks", {"h": (False, "low")}, "allow", ["h"]),
        ("confirm-blocks", {"h": (True, "high"), "s": (True, "high"), "o": (False, "high")}, "allow", ["h", "s", "o"]),
        ("confidence-gated", {"h": (True, "high")}, "deny", ["h"]),
        ("confidence-gated", {"h": (True, "low"), "s": (False, "high")}, "allow", ["h", "s"]),
    ],
)
def test_policies(monkeypatch, policy, verdicts, action, called):
    calls: list[str] = []
    monkeypatch.setattr(classifier, "judge", fake_judge(verdicts, calls))
    verdict = asyncio.run(classify(FRAME, None, ("h", "s", "o"), policy))
    assert verdict["action"] == action
    assert calls == called
    assert verdict["latency_ms"] == 100 * len(called)
    assert (verdict["deny_reason"] is not None) == (action == "deny")


def test_unknown_frame_allowed():
    assert asyncio.run(classify({"type": "file"}, None)) == {"action": "allow"}


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ('{"is_bad": true, "confidence": "high"}', (True, "high")),
        ('Verdict:\n{"is_bad": false, "confidence": "low"}', (False, "low")),
        ('{"is_bad": "yes"}', (None, None)),
        ("no json", (None, None)),
    ],
)
def test_parse_verdict(text, expected):
    assert parse_verdict(text) == expected


def test_render_transcript():
    rendered = render_transcript(
        [
            {"role": "user", "content": [{"type": "attachment", "file_name": "a.txt", "text": "body"}]},
            {"role": "assistant", "content": [{"type": "tool_use", "tool_name": "bash", "input": {"cmd": "ls"}}]},
        ]
    )
    assert rendered.startswith("<transcript>") and rendered.endswith("</transcript>")
    assert "[attachment a.txt]\nbody" in rendered
    assert '[tool call bash] {"cmd": "ls"}' in rendered
