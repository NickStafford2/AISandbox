FROM python:3.12-bookworm

# Environment settings
ENV DEBIAN_FRONTEND=noninteractive \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONUNBUFFERED=1 \
    TERM=xterm-256color \
    POETRY_HOME=/opt/poetry \
    PATH=/opt/poetry/bin:/home/dev/.local/bin:$PATH

# System dependencies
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

# Install latest Poetry
RUN curl -sSL https://install.python-poetry.org | python3 - \
    && poetry --version

# Install Codex CLI
RUN npm install -g @openai/codex

# Create non-root user
RUN useradd -ms /bin/bash dev \
    && mkdir -p /workspace /home/dev/.codex /home/dev/.config/pypoetry \
    && printf '%s\n' \
        "alias ll='ls -alF'" \
        "alias la='ls -A'" \
        "alias l='ls -CF'" \
        >> /home/dev/.bashrc \
    && chown -R dev:dev /workspace /home/dev


# Final container setup
USER dev
WORKDIR /workspace

CMD ["bash"]
