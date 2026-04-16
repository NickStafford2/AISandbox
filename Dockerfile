FROM python:3.12-bookworm

ENV DEBIAN_FRONTEND=noninteractive
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
ENV PYTHONUNBUFFERED=1
ENV TERM=xterm-256color

RUN apt-get update && apt-get install -y --no-install-recommends         bash         ca-certificates         curl         fd-find         git         less         neovim         npm         openssh-client         procps         ripgrep         sudo         tmux         && rm -rf /var/lib/apt/lists/*

# Install Codex CLI once in the image.
RUN npm install -g @openai/codex

# Non-root user for day-to-day work inside the container.
RUN useradd -ms /bin/bash dev         && mkdir -p /workspace /home/dev/.codex         && chown -R dev:dev /workspace /home/dev

USER dev
WORKDIR /workspace

CMD ["bash"]
