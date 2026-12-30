# syntax=docker/dockerfile:1

FROM node:26-trixie-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e

ARG TOWAFLOW_RUNTIME_VERSION=0.1.0
ARG TOWAFLOW_RUNNER_VERSION=0.1.0

ENV DEBIAN_FRONTEND=noninteractive

# Base system packages and GitHub CLI (official apt repo, multi-arch).
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        fd-find \
        file \
        fonts-ipafont-gothic \
        git \
        jq \
        less \
        openssh-client \
        patch \
        poppler-utils \
        procps \
        python-is-python3 \
        python3 \
        python3-venv \
        ripgrep \
        sqlite3 \
        tree \
        unzip \
        wget \
        zip \
        zstd \
    && ln -s /usr/bin/fdfind /usr/local/bin/fd \
    && install -m 0755 -d /etc/apt/keyrings \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && printf 'deb [arch=%s signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main\n' \
        "$(dpkg --print-architecture)" \
        > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

# uv (pinned multi-arch official image, tracked by Dependabot).
COPY --from=ghcr.io/astral-sh/uv:0.10.0@sha256:78a7ff97cd27b7124a5f3c2aefe146170793c56a1e03321dd31a289f6d82a04f /uv /uvx /usr/local/bin/

# Global TypeScript compiler (`tsc`).
RUN npm install -g typescript && npm cache clean --force

# Dedicated Python virtual environment on PATH (avoids PEP 668 externally managed errors).
RUN python3 -m venv /opt/venv
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="/home/towaflow/.local/bin:/opt/venv/bin:$PATH"

# Install pinned towaflow-runtime and towaflow-runner packages from PyPI, plus Playwright.
RUN pip install --no-cache-dir \
        "towaflow-runtime==${TOWAFLOW_RUNTIME_VERSION}" \
        "towaflow-runner==${TOWAFLOW_RUNNER_VERSION}" \
        playwright

# General-purpose Python utilities for document, PDF, data, and text processing.
# Installed after towaflow-runtime/towaflow-runner so runner dependencies stay intact.
RUN pip install --no-cache-dir --upgrade-strategy only-if-needed \
        openpyxl \
        python-docx \
        python-pptx \
        pypdf \
        reportlab \
        pillow \
        pyyaml \
        beautifulsoup4 \
        lxml \
        charset-normalizer \
        pandas \
        matplotlib \
        pdfplumber \
    && pip check

# Playwright Chromium installed outside $HOME so any non-root user can launch it.
ENV PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright
RUN python -m playwright install --with-deps chromium \
    && chmod -R a+rX /opt/ms-playwright \
    && rm -rf /var/lib/apt/lists/*

# Non-root `towaflow` user (reusing UID/GID 1000 from the base `node` user cleanly, no sudo).
# Also preserve `~/.local/bin` and `/opt/venv/bin` on PATH for login shells (`bash -lc`) via `/etc/profile.d/`.
RUN git config --system --add safe.directory '*' \
    && printf 'export VIRTUAL_ENV=/opt/venv\nexport AGENT_ENV_DOC=/etc/agent-env.md\nexport PATH="${HOME:-/home/towaflow}/.local/bin:/opt/venv/bin:$PATH"\n' \
        > /etc/profile.d/towaflow-venv.sh \
    && chmod 0644 /etc/profile.d/towaflow-venv.sh \
    && groupmod -n towaflow node \
    && usermod -l towaflow -d /home/towaflow -m -s /bin/bash node \
    && mkdir -p /home/towaflow/.local/bin /workspace /mnt \
    && chown -R towaflow:towaflow /home/towaflow /workspace /mnt

ENV AGENT_ENV_DOC=/etc/agent-env.md
COPY --chown=root:root --chmod=0644 agent-env.md /etc/agent-env.md

USER towaflow
WORKDIR /home/towaflow

CMD ["towaflow-runner"]
