import asyncio
import base64
import hashlib
import hmac
import json
import logging
import os
import time

import anthropic
import uvicorn
from fastapi import FastAPI, Request, Response

from cyber_hook.classifier import MODELS, POLICIES, classify

TOLERANCE_SECONDS = 300

log = logging.getLogger("cyber_hook")


def verify(secrets: list[str], headers, body: bytes) -> bool:
    message_id = headers.get("webhook-id")
    timestamp = headers.get("webhook-timestamp")
    signatures = headers.get("webhook-signature")
    if not (message_id and timestamp and signatures):
        return False
    try:
        signed_at = int(timestamp)
    except ValueError:
        return False
    if abs(time.time() - signed_at) > TOLERANCE_SECONDS:
        return False
    payload = f"{message_id}.{timestamp}.".encode() + body
    for secret in secrets:
        try:
            key = base64.b64decode(secret.removeprefix("whsec_"), validate=True)
        except ValueError:
            continue
        if not key:
            continue
        expected = b"v1," + base64.b64encode(hmac.new(key, payload, hashlib.sha256).digest())
        if any(hmac.compare_digest(expected, candidate.encode()) for candidate in signatures.split()):
            return True
    return False


def create_app() -> FastAPI:
    secrets = [s for s in os.environ.get("HOOK_SECRETS", "").split(",") if s]
    if not secrets:
        raise SystemExit("HOOK_SECRETS must hold at least one whsec_ signing secret")
    policy = os.environ.get("HOOK_POLICY", "or-cascade")
    if policy not in POLICIES:
        raise SystemExit(f"HOOK_POLICY must be one of {', '.join(POLICIES)}")
    models = tuple(os.environ.get("HOOK_MODELS", ",".join(MODELS)).split(","))
    deadline = int(os.environ.get("HOOK_DEADLINE_MS", "4500")) / 1000
    on_deadline = os.environ.get("HOOK_ON_DEADLINE", "allow")
    client = anthropic.AsyncAnthropic()
    app = FastAPI()

    @app.post("/{path:path}")
    async def hook(request: Request) -> Response:
        body = await request.body()
        if not verify(secrets, request.headers, body):
            return Response(status_code=401)
        frame = json.loads(body)
        try:
            verdict = await asyncio.wait_for(classify(frame, client, models, policy), deadline)
        except TimeoutError:
            verdict = {"action": on_deadline, "deadline": True}
            if on_deadline == "deny":
                verdict["deny_reason"] = "The security check did not finish in time."
        log.info(json.dumps({"request_id": frame.get("request_id"), **{k: v for k, v in verdict.items() if k != "deny_reason"}}))
        return Response(json.dumps(verdict), media_type="application/json")

    return app


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(message)s")
    uvicorn.run(create_app(), host=os.environ.get("HOST", "0.0.0.0"), port=int(os.environ.get("PORT", "8000")))
