# Baton — pass the baton between coding agents

> A tiny, dependency-free **Agent Skill** that writes and resumes `HANDOFF.md` files so a new session, model, or tool can continue work without starting from zero.

**Status:** `v0.1.0-dev` — tested end-to-end on OpenCode 2.2.7: create/resume across two models, `.opencode/skills` and `.claude/skills` paths, and edge cases (missing/stale/multiple handoffs, secret redaction, trigger phrases). A real Claude Code or Codex run is still pending. See [docs/test-log.md](docs/test-log.md).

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

Validate any handoff:

```bash
sh scripts/validate.sh demo/HANDOFF.md
```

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
