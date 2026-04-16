# AISandbox

A small Docker-based launcher for running Codex against exactly one project directory at a time.

The design goal is simple:

- keep your host machine as the real security boundary
- mount only the repository you choose
- avoid giving Codex access to your full home directory
- make the workflow short enough to remember

## What this gives you

- one reusable Docker image with Codex preinstalled
- one short launcher script instead of long `docker run` commands
- networking disabled by default for Codex runs
- a separate container per project path
- a non-root user inside the container

## Files

- `Dockerfile` — the image definition
- `bin/aisandbox` — helper script
- `.gitignore` — ignores local notes and caches

## Build once

From the `AISandbox` directory:

```bash
./bin/aisandbox build
```

## Daily workflow

Start Codex for a project with networking disabled:

```bash
./bin/aisandbox codex /home/nick/Projects/RAWR_Analytics
```

Start Codex for a project with Docker networking enabled:

```bash
./bin/aisandbox codex-net /home/nick/Projects/RAWR_Analytics
```

Open a normal shell in the same container:

```bash
./bin/aisandbox shell /home/nick/Projects/RAWR_Analytics
```

Stop and remove that project's container:

```bash
./bin/aisandbox down /home/nick/Projects/RAWR_Analytics
```

## Recommended workflow with tmux and Neovim

Host terminal, pane 1:

```bash
nvim /home/nick/Projects/RAWR_Analytics
```

Host terminal, pane 2:

```bash
cd /path/to/AISandbox
./bin/aisandbox codex /home/nick/Projects/RAWR_Analytics
```

That way:

- Neovim stays on your host
- Codex runs inside Docker
- both work against the same mounted repository

## Why `danger-full-access` is used inside the container

Inside this setup, Docker is the isolation boundary. The container only sees the single mounted project directory you passed in, plus its own internal filesystem. That means Codex can run normally inside the container without needing host-level full access.

OpenAI documents that in containerized environments, the container can be the boundary and Codex can run with full access inside that boundary. The Codex sandbox and approval controls are still useful in many setups, but this project intentionally makes Docker the main isolation layer. citeturn763739search7turn976464search6

## Why networking is off by default

`./bin/aisandbox codex ...` starts the container with:

- `--network none`

That blocks outbound network access from the container. This is a good default for local code editing and review. If a task truly needs package installs, docs lookup, or remote calls, use `codex-net` for that session only.

OpenAI recommends keeping tight boundaries around what agent-run commands can access, and Codex supports configuring network access as part of the sandbox boundary. citeturn763739search7turn976464search6

## Good habits

- Mount only one project at a time.
- Use absolute paths.
- Treat containers as disposable.
- Keep secrets out of the mounted repo when possible.
- Only use `codex-net` when you intentionally want network access.

## Optional improvements later

You may later want to add:

- persistent pip or npm cache volumes
- a project-specific image with your usual toolchain
- Docker Compose if you prefer named services
- a wrapper alias such as `alias ais='~/AISandbox/bin/aisandbox'`

## References

- Codex configuration and profiles: OpenAI Codex Configuration Reference. citeturn763739search1turn763739search3
- Codex sandboxing and approvals: OpenAI Codex docs. citeturn763739search2turn763739search7turn976464search6
- Codex best practices: OpenAI Codex Best Practices. citeturn763739search13
