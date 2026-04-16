FROM python:3.12-bookworm

# Environment settings
ENV DEBIAN_FRONTEND=noninteractive \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONUNBUFFERED=1 \
    TERM=xterm-256color \
    POETRY_HOME=/opt/poetry \
    PATH=/opt/poetry/bin:/opt/nvim-linux-x86_64/bin:$PATH \
    POETRY_VIRTUALENVS_CREATE=true \
    POETRY_VIRTUALENVS_IN_PROJECT=false \
    POETRY_VIRTUALENVS_PATH=/home/dev/.virtualenvs

# System dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    build-essential \
    ca-certificates \
    curl \
    fd-find \
    git \
    less \
    npm \
    openssh-client \
    pkg-config \
    procps \
    ripgrep \
    tar \
    tmux \
    xz-utils \
    bubblewrap \
    && rm -rf /var/lib/apt/lists/*

# Install latest Poetry
RUN curl -sSL https://install.python-poetry.org | python3 - \
    && poetry --version

# Install latest stable Neovim from upstream release
RUN curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz \
    && rm -rf /opt/nvim-linux-x86_64 \
    && tar -C /opt -xzf nvim-linux-x86_64.tar.gz \
    && rm nvim-linux-x86_64.tar.gz \
    && /opt/nvim-linux-x86_64/bin/nvim --version

# Install Codex CLI
RUN npm install -g @openai/codex

# Create non-root user
RUN useradd -ms /bin/bash dev \
    && mkdir -p /workspace /home/dev/.codex /home/dev/.virtualenvs \
    && printf '%s\n' \
        "alias ll='ls -alF'" \
        "alias la='ls -A'" \
        "alias l='ls -CF'" \
        "alias vim='nvim'" \
        "alias vi='nvim'" \
        >> /home/dev/.bashrc \
    && chown -R dev:dev /workspace /home/dev

# Sometimes mounted repos inside containers trigger Git ownership warnings.
# RUN git config --system --add safe.directory /workspace

# Final container setup
USER dev
WORKDIR /workspace

CMD ["bash"]
