FROM ghcr.io/astral-sh/uv:python3.14-trixie-slim@sha256:e80c05a310400cfc90af00b5b7271ef9ad24816e3265e1162af8a678e1aad099
ARG TARGETARCH
RUN --mount=type=cache,id=apt-cache-trixie-$TARGETARCH,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=apt-lists-trixie-$TARGETARCH,target=/var/lib/apt,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates git patch gcc gcc-aarch64-linux-gnu gcc-arm-linux-gnueabihf gcc-riscv64-linux-gnu gcc-x86-64-linux-gnu
ENV UV_LINK_MODE=copy
WORKDIR /app
COPY pyproject.toml uv.lock kconfiglib.patch ./
RUN --mount=type=cache,id=uv,target=/root/.cache/uv \
    uv sync --locked && \
    patch .venv/lib/python3.14/site-packages/kconfiglib.py kconfiglib.patch
COPY app.py index.py style.css ./
USER 1000
ENV PYTHONUNBUFFERED=1 NICEGUI_STORAGE_PATH=/tmp/nicegui
EXPOSE 8080
CMD [".venv/bin/python", "app.py"]
