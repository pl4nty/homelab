FROM blacktop/ghidra:12.2.0@sha256:206756a6efabd18a4acc9e3c424ede3efe87abc0839e8fc1cbdc070d81ed2696 AS ghidra

FROM python:3.15-slim@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d
COPY --from=ghcr.io/astral-sh/uv:0.14.0@sha256:63f073253f2826c7776cfd6072c08003422c4ada0ed87c7edc734ad2358f2c7f /uv /usr/local/bin/
RUN apt-get update && apt-get install -y --no-install-recommends llvm && rm -rf /var/lib/apt/lists/*
COPY --from=ghidra /opt/java/openjdk /opt/java/openjdk
COPY --from=ghidra /ghidra /ghidra
ENV JAVA_HOME=/opt/java/openjdk GHIDRA_INSTALL_DIR=/ghidra \
    UV_LINK_MODE=copy UV_COMPILE_BYTECODE=1 \
    PATH=/app/.venv/bin:/opt/java/openjdk/bin:$PATH PYTHONPATH=/app
WORKDIR /app

RUN --mount=type=cache,id=uv,target=/root/.cache/uv \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    uv sync --locked --no-install-project

COPY patch_diff patch_diff
WORKDIR /work
ENTRYPOINT ["python", "-m", "patch_diff"]
