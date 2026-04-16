# AISandbox

AISandbox is a small Docker-based launcher for running Codex against exactly one project directory at a time.

This project is built around a simple idea:

> Docker is the isolation boundary. Codex runs inside that boundary.

AISandbox provides three Codex modes:

- `codex-ro` for read-only inspection
- `codex` for normal editing
- `codex-full` for unrestricted Codex access inside the container

All modes use network access.

---

## Security Philosophy

AISandbox assumes:

- your host machine is trusted
- the mounted repository may not be trusted
- Codex has control inside the container you launch for that project

Codex provides its own sandbox modes such as `read-only`, `workspace-write`, and `danger-full-access`, but AISandbox treats Docker as the primary boundary.

In practice, AISandbox relies on:

- mounting only one project at a time
- not mounting your home directory
- running as a non-root user inside the container
- choosing the right combination of Docker mount mode and Codex sandbox mode

---

## Critical Warning

Do not run AISandbox against untrusted repositories in writable or full-access mode.

Repositories can contain:

- malicious scripts
- prompt injection attempts
- destructive commands

If you only want to inspect or analyze a repository, use:

```bash
./bin/aisandbox codex-ro /absolute/path/to/project
````

---

## What this gives you

* one reusable Docker image with Codex preinstalled
* a simple CLI instead of long `docker run` commands
* one disposable container per project
* non-root execution inside the container
* a small set of clear trust modes

---

## Build

```bash
./bin/aisandbox build
```

---

## Usage

### Read-only mode

```bash
./bin/aisandbox codex-ro /absolute/path/to/project
```

Behavior:

* project directory is mounted read-only
* Codex runs with `--sandbox read-only`
* network is enabled

Use for:

* reviewing code
* analyzing repositories
* inspecting untrusted projects without modifying them

---

### Standard mode

```bash
./bin/aisandbox codex /absolute/path/to/project
```

Behavior:

* project directory is mounted writable
* Codex runs with `--sandbox workspace-write`
* network is enabled

Use for:

* normal development
* making code edits
* working in trusted repositories

Notes:

* this is the balanced default for actual work
* Codex sandboxing still applies inside the container

---

### Full-access mode

```bash
./bin/aisandbox codex-full /absolute/path/to/project
```

Behavior:

* project directory is mounted writable
* Codex runs with `--sandbox danger-full-access`
* network is enabled

Use only when:

* you intentionally want to remove Codex sandbox protections
* you are debugging sandbox limitations
* you trust both the repository and the container environment

This mode is the highest-risk option.

---

### Shell access

```bash
./bin/aisandbox shell /absolute/path/to/project
```

Behavior:

* project directory is mounted writable
* network is enabled
* starts an interactive bash shell in the project container

Use for:

* manual inspection
* debugging the container environment
* running commands yourself instead of through Codex

---

### Cleanup

```bash
./bin/aisandbox down /absolute/path/to/project
```

Stops and removes the container associated with that project path.

---

## Trust Levels

| Command      | Project Mount | Codex Sandbox        | Network | Risk                   |
| ------------ | ------------- | -------------------- | ------- | ---------------------- |
| `codex-ro`   | read-only     | `read-only`          | on      | low                    |
| `codex`      | writable      | `workspace-write`    | on      | medium                 |
| `codex-full` | writable      | `danger-full-access` | on      | high                   |
| `shell`      | writable      | none                 | on      | depends on what you do |

---

## Container Behavior

AISandbox creates one container per project path.

That container is labeled with the project path and mount mode. If you switch between read-only and writable modes for the same project, AISandbox recreates the container so the mount mode stays correct.

This keeps behavior simple and avoids stale configuration.

---

## Git and Credentials

AISandbox does not:

* mount your home directory
* automatically expose your SSH keys
* automatically configure Git trust

As a result:

* Git push and pull may fail until you configure credentials
* mounted repositories are treated conservatively
* credentials must be provided intentionally

If you want to copy Codex CLI auth into the container, use:

```bash
./bin/auth-sync /absolute/path/to/project
```

---

## Good Practices

* default to `codex-ro` when inspecting unfamiliar code
* use `codex` for normal trusted development
* use `codex-full` only deliberately
* mount only one project at a time
* treat containers as disposable

---

## Limitations

AISandbox is a practical wrapper, not a perfect sandbox.

It does not protect against:

* malicious code in repositories you choose to trust
* unsafe commands you approve or run yourself
* destructive behavior in `codex-full`
* mistakes made in a writable container

Security still depends on:

* Docker isolation
* your mode selection
* your judgment

---

## Summary

AISandbox gives you a simple model:

* Docker controls what the container can access
* mount mode controls whether the project is writable
* Codex sandbox mode controls how much freedom Codex has inside the container
* you choose the risk level

When in doubt, use `codex-ro`.

## Auth Sync

If you already logged in with Codex on the host and want to copy that auth into a running project container:

```bash
./bin/auth-sync /absolute/path/to/project
````

This copies `~/.codex/auth.json` from the host into the running container.

