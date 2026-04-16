FROM python:3.12-bookworm

# ─────────────────────────────
# Environment settings
# ─────────────────────────────
ENV DEBIAN_FRONTEND=noninteractive \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONUNBUFFERED=1 \
    TERM=xterm-256color

# ─────────────────────────────
# System dependencies
# ─────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    fd-find \
    git \
    less \
    neovim \
    npm \
    openssh-client \
    procps \
    ripgrep \
    sudo \
    tmux \
    && rm -rf /var/lib/apt/lists/*

# ─────────────────────────────
# Install Codex CLI
# ─────────────────────────────
RUN npm install -g @openai/codex

# ─────────────────────────────
# Create non-root user
# ─────────────────────────────
RUN useradd -ms /bin/bash dev \
    && mkdir -p /workspace /home/dev/.codex \
    && chown -R dev:dev /workspace /home/dev

# ─────────────────────────────
# Final container setup
# ─────────────────────────────
USER dev
WORKDIR /workspace

CMD ["bash"]
