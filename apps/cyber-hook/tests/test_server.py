import base64
import hashlib
import hmac
import json
import time

import pytest
from fastapi.testclient import TestClient

from cyber_hook import server

SECRET = "whsec_" + base64.b64encode(b"k" * 32).decode()


def sign(body: bytes, secret: str = SECRET, timestamp: int | None = None) -> dict[str, str]:
    timestamp = timestamp or int(time.time())
    key = base64.b64decode(secret.removeprefix("whsec_"))
    digest = hmac.new(key, f"msg_1.{timestamp}.".encode() + body, hashlib.sha256).digest()
    return {"webhook-id": "msg_1", "webhook-timestamp": str(timestamp), "webhook-signature": "v1," + base64.b64encode(digest).decode()}


@pytest.fixture
def client(monkeypatch):
    monkeypatch.setenv("HOOK_SECRETS", SECRET)
    monkeypatch.setenv("ANTHROPIC_API_KEY", "test")

    async def classify(frame, client, models, policy):
        return {"action": "deny", "deny_reason": "no"}

    monkeypatch.setattr(server, "classify", classify)
    return TestClient(server.create_app())


def test_signed_request_gets_verdict(client):
    body = json.dumps({"type": "prompt", "messages": []}).encode()
    response = client.post("/hook", content=body, headers=sign(body))
    assert response.status_code == 200
    assert response.json()["action"] == "deny"


@pytest.mark.parametrize(
    "headers",
    [
        {},
        sign(b"other"),
        sign(b"{}", timestamp=int(time.time()) - 600),
        sign(b"{}", secret="whsec_" + base64.b64encode(b"x" * 32).decode()),
    ],
)
def test_bad_signature_rejected(client, headers):
    assert client.post("/hook", content=b"{}", headers=headers).status_code == 401
