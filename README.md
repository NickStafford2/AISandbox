# AISandbox

A small Docker-based launcher for running Codex against exactly one project directory at a time.

This project is built around a simple idea:

> Docker is the isolation boundary — not Codex.

---

## Security Philosophy

AISandbox assumes:

* Your **host machine is trusted**
* The **mounted repository may NOT be trusted**
* Codex has **full control inside the container**

Codex itself provides sandboxing (`read-only`, `workspace-write`, `danger-full-access`), but AISandbox treats Docker as the primary security layer. ([Codex CLI][1])

---

## ⚠️ Critical Warning

**Do NOT run AISandbox against untrusted repositories in writable or full-access mode.**

Repositories can contain:

* malicious scripts
* prompt injection attacks
* destructive commands

👉 If you are unsure, use:

```bash
./bin/aisandbox codex-ro /path/to/project
```

---

## What this gives you

* one reusable Docker image with Codex preinstalled
* simple CLI instead of long `docker run` commands
* networking disabled by default
* one container per project
* non-root execution
* multiple safety levels (read-only → full access)

---

## Build

```bash
./bin/aisandbox build
```

---

# Usage

## 🔒 Read-only mode (RECOMMENDED)

```bash
./bin/aisandbox codex-ro /absolute/path/to/project
```

* Codex sandbox: `read-only`
* Filesystem: read-only
* Network: disabled

Use for:

* reviewing code
* analyzing repos
* working with untrusted code

---

## ✏️ Standard mode (balanced)

```bash
./bin/aisandbox codex /absolute/path/to/project
```

* Codex sandbox: `workspace-write`
* Filesystem: writable (workspace only)
* Network: disabled

Use for:

* normal development
* editing files safely

Notes:

* `.git/` remains protected by Codex
* writes are limited to the workspace ([Codex CLI][1])

---

## 🌐 Network-enabled mode

```bash
./bin/aisandbox codex-net /absolute/path/to/project
```

* Codex sandbox: `workspace-write`
* Filesystem: writable
* Network: enabled

Use only when:

* installing dependencies
* calling APIs

⚠️ Risk:

* data exfiltration
* remote code execution
* Git push/pull if credentials are present

---

## 🔥 Full access mode (ADVANCED / UNSAFE)

```bash
./bin/aisandbox codex-full /absolute/path/to/project
```

* Codex sandbox: `danger-full-access`
* Filesystem: unrestricted inside container
* Network: depends on Docker mode
* No sandbox protections

This disables Codex sandboxing entirely. ([DeepWiki][2])

Use only when:

* debugging sandbox issues
* running inside a trusted container environment
* you explicitly want no restrictions

⚠️ This mode allows:

* unrestricted file modification
* arbitrary command execution
* potential destructive actions

👉 Treat this like `sudo` for your AI.

---

## 🖥️ Shell access

```bash
./bin/aisandbox shell /absolute/path/to/project
```

---

## 🧹 Cleanup

```bash
./bin/aisandbox down /absolute/path/to/project
```

---

# Trust Levels

| Mode       | Sandbox            | Filesystem | Network | Risk        |
| ---------- | ------------------ | ---------- | ------- | ----------- |
| codex-ro   | read-only          | Read-only  | None    | 🟢 Lowest   |
| codex      | workspace-write    | Limited    | None    | 🟡 Medium   |
| codex-net  | workspace-write    | Limited    | Yes     | 🟠 Elevated |
| codex-full | danger-full-access | Full       | Depends | 🔴 Highest  |

---

# Key Security Concepts

## Docker is the real sandbox

* Codex controls behavior inside the container
* Docker controls what the container can access

AISandbox relies on:

* mounting only one directory
* no access to your home directory
* optional network isolation

---

## Read-only mode is the safest option

Even without network access, writable environments can:

* modify your repository
* introduce bugs or malicious code
* corrupt files

Read-only mode prevents all writes.

---

## Workspace-write is the safe default for development

* allows editing files
* protects critical paths like `.git`
* limits write scope

---

## Full access removes all Codex protections

`danger-full-access` disables:

* filesystem restrictions
* sandbox enforcement

Use only if Docker isolation is sufficient.

---

## Git and credentials

AISandbox does NOT:

* mount your home directory
* expose SSH keys
* automatically configure Git trust

Result:

* Git push/pull typically fails unless configured
* repositories are treated as untrusted

---

# Good Practices

* Default to `codex-ro`
* Use `codex` only for trusted repos
* Avoid `codex-net` unless necessary
* Use `codex-full` only intentionally
* Mount only one project at a time
* treat containers as disposable

---

# Limitations

AISandbox is not a perfect sandbox.

It does NOT protect against:

* malicious code in trusted repos
* user mistakes (copy/paste, approvals)
* intentional misuse of network mode

Security depends on:

* Docker isolation
* user judgment
* correct mode selection

---

# Summary

AISandbox gives you a **practical, layered safety model**:

* Codex sandbox → controls behavior
* Docker → controls access
* You → control risk level

👉 When in doubt, use **read-only mode**.

---

[1]: https://openai-codex.mintlify.app/concepts/sandboxing?utm_source=chatgpt.com "Sandboxing - Codex CLI"
[2]: https://deepwiki.com/openai/codex/6.3-configuration-management?utm_source=chatgpt.com "Sandboxing and Security Policies | openai/codex | DeepWiki"
