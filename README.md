**English** · [Türkçe](README.tr.md)

# Baton — pass the baton between coding agents

> A tiny, dependency-free **Agent Skill** that writes and resumes `HANDOFF.md` files so a new session, model, or tool can continue work without starting from zero.

![Demo: session 1 writes HANDOFF.md, a fresh session on a different model resumes and finishes the release](assets/demo.gif)

*31s abridged replay of a real test run (OpenCode 2.2.7, `deepseek-v4.1-flash-free` → `big-pickle`). Full logs: [docs/test-log.md](docs/test-log.md).*

**Status:** `v0.1.0` ([release](https://github.com/v1rango/baton-skill/releases/tag/v0.1.0)) — tested end-to-end on OpenCode 2.2.7: create/resume across two models, `.opencode/skills` and `.claude/skills` paths, and edge cases (missing/stale/multiple handoffs, secret redaction, trigger phrases). A real Claude Code or Codex run is still pending — see [issues](https://github.com/v1rango/baton-skill/issues). See [docs/test-log.md](docs/test-log.md).

## The problem

You're mid-task. Context is almost full, or you want to switch from OpenCode to Claude Code/Codex, or you're stopping for the day. The next session knows nothing: not the goal, not the decisions, not the approaches that already failed. So the agent re-reads the repo, repeats dead ends, or asks you everything again.

## What Baton does

- **Create** — say "write a handoff" and the agent writes a compact `HANDOFF.md` with goal, status, changed files, decisions, verified results, dead ends, open questions, next steps, constraints, and a copy-paste resume prompt.
- **Resume** — say "resume from HANDOFF.md" in a fresh session. The agent reads it, verifies the repo state against it, and continues from step 1.
- **Update** — after a milestone, the handoff is updated in place.

No model calls, no dependencies, no server. Just a skill file, a template, a validator script, and a demo.

## Install

Baton is a standard Agent Skills directory (`SKILL.md` at the root). Copy or clone it as a skill folder named `baton`.

**OpenCode** (auto-discovered paths):

```bash
# global (all projects)
git clone https://github.com/v1rango/baton-skill ~/.config/opencode/skills/baton

# or project-level
mkdir -p .opencode/skills
cp -r /path/to/baton-skill .opencode/skills/baton
```

OpenCode also discovers compatible skills from `~/.claude/skills`, `~/.agents/skills`, `.claude/skills`, and `.agents/skills`.

**Other Agent Skills-compatible tools:** place the folder at `.claude/skills/baton/` (Claude Code) or your tool's skills directory. This cross-tool compatibility is the point; see [ROADMAP.md](ROADMAP.md) for what has actually been tested.

## Usage

In a coding-agent session:

```text
Write a handoff. I'm switching to another tool.
```

Then, in the new session (same repo):

```text
Read HANDOFF.md, verify the repo state, and continue from Next step 1.
```

Or just:

```text
Resume from handoff.
```

## What's inside

| Path | Purpose |
|---|---|
| `SKILL.md` | Skill definition and instructions for create / resume / update |
| `references/TEMPLATE.md` | The exact `HANDOFF.md` skeleton (10 required sections) |
| `references/EXAMPLES.md` | Good vs. bad entries |
| `scripts/validate.sh` | Checks required sections, line count, and obvious secrets |
| `demo/HANDOFF.md` | A realistic filled sample |
| `assets/demo.gif` | 31s demo of a real create → resume run |
| `docs/test-log.md` | Live test runs, failures found, and fixes |
| `CHANGELOG.md` | Release history |

Validate any handoff:

```bash
sh scripts/validate.sh demo/HANDOFF.md
```

## Tested with

Real create + fresh-session resume runs. Full logs, failures, and fixes: [docs/test-log.md](docs/test-log.md).

| Tool | Version | Model | Skill path | Verified |
|---|---|---|---|---|
| OpenCode | 2.2.7 | `opencode/deepseek-v4.1-flash-free` | `.opencode/skills/baton` | create, missing / stale / multiple handoffs, trigger phrases, secret redaction |
| OpenCode | 2.2.7 | `opencode/big-pickle` | `.opencode/skills/baton` | resumed a handoff written by another model; verified, bumped, committed, tagged |
| OpenCode (Claude Code–compatible path) | 2.2.7 | `opencode/deepseek-v4.1-flash-free` | `.claude/skills/baton` | skill loaded from `.claude/skills`, secret redaction |
| Claude Code | — | — | `.claude/skills/baton` | not tested yet — [#1](https://github.com/v1rango/baton-skill/issues/1) |
| Codex CLI | — | — | — | not tested yet — [#2](https://github.com/v1rango/baton-skill/issues/2) |

Environment: Linux, Node 26.13.1, git 2.56.1, POSIX `sh`. The skill itself has no runtime dependencies.

## Design principles

- **Short** — 120 lines max; paths, commands, and exact errors instead of prose.
- **Auditable** — `Verified` means the command was run and observed; everything else is marked unverified.
- **Remembers dead ends** — the next agent does not waste turns repeating failed approaches.
- **Safe** — no secrets; the validator flags common key patterns.
- **Portable** — plain Markdown and POSIX `sh`, following the [Agent Skills specification](https://agentskills.io/specification).

## Roadmap

See [ROADMAP.md](ROADMAP.md). Short version: test on a real OpenCode session → polish from failures → cross-tool checks → `v0.1.0` release with demo → optional `v0.2` CLI/MCP for exporting handoffs from closed sessions.

## License

[MIT](LICENSE)
