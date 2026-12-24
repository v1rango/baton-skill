# Baton roadmap

Working name: **Baton** (repo `baton-skill`, skill name `baton`).
Goal: a portable, auditable handoff skill for coding agents — then, only if useful, a small CLI/MCP companion.

## Phase 0 — Scaffold ✅ (today)

- [x] Prerequisites checked (Node 26, pnpm 12, git 2.56, gh 2.107 logged in, OpenCode 2.2.7, Docker 29)
- [x] Project folder + git init
- [x] `SKILL.md` v0.1 draft, template, examples, validator, demo, README skeleton, ROADMAP
- [x] Name collisions checked: `baton-skill` free on npm at check time; only tiny GitHub repos with that name

## Phase 1 — Real OpenCode test (Day 1–2)

- [x] Install into a scratch repo at `.opencode/skills/baton`
- [x] Run a real mid-task session, ask for a handoff, inspect `HANDOFF.md`
- [x] Start a brand-new OpenCode session in the same repo, resume from handoff (different model)
- [x] Fix every failure mode observed — see [docs/test-log.md](docs/test-log.md)
- [x] Acceptance: the new session continues from the handoff and finishes the release steps without asking what happened; file 44 lines; all 10 sections pass the validator
- [x] Trigger re-test: "Continue where we left off." loaded the skill and completed the release from the handoff

## Phase 2 — Cross-tool & edge cases (Day 3)

- [x] Test in a second tool if available — Claude Code / Codex are not installed, so substituted: fresh OpenCode session on a different model (`big-pickle`) and the `.claude/skills/baton` compatibility path under OpenCode
- [ ] Real Claude Code / Codex run (blocked: CLIs and API credentials not installed — issues [#1](https://github.com/v1rango/baton-skill/issues/1) and [#2](https://github.com/v1rango/baton-skill/issues/2))
- [x] Edge cases: missing HANDOFF.md, stale handoff (files changed), multiple handoffs, update after milestone, secret redaction — see [docs/test-log.md](docs/test-log.md)
- [x] Add `bad handoff` counter-example in docs from a real failure — `references/EXAMPLES.md` (Constraints recap + project-scope leak)
- [x] Confirm SKILL.md description triggers correctly for "handoff", "baton", "resume", "continue in another tool"

## Phase 3 — Release v0.1.0 (Day 4) — shipped 2026-12-25

- [x] `git commit`, create GitHub repo `baton-skill` via `gh`, push
- [x] 30–45s demo GIF at top of README (OpenCode → handoff → new session resume) — `assets/demo.gif` (31s, abridged replay of the real test run)
- [x] README "tested with" table with real versions
- [x] Tag `v0.1.0` + GitHub Release notes — https://github.com/v1rango/baton-skill/releases/tag/v0.1.0
- [x] Issues opened: Claude Code test ([#1](https://github.com/v1rango/baton-skill/issues/1)), Codex CLI test ([#2](https://github.com/v1rango/baton-skill/issues/2)), README translations ([#4](https://github.com/v1rango/baton-skill/issues/4)) as `good first issue`; CLI export ([#3](https://github.com/v1rango/baton-skill/issues/3)) as `enhancement` (dropped ntfy — keep scope on the issue tracker)

## Phase 4 — Launch & feedback (Day 5)

- [ ] LinkedIn post: "Agents don't need shared memory; they need a shift note" + demo
- [ ] Show HN, X thread, Reddit, Persian dev communities (ویرگول / توییتر فارسی)
- [ ] Pin repo on GitHub profile; add to profile README
- [ ] Collect feedback from 5–10 users; log requests
- [ ] Track: number of users who complete one create + resume cycle

## Phase 5 — v0.2 CLI/MCP (only after validation)

- [ ] `baton export` from local session files (OpenCode first, then Claude Code) for closed-session recovery — issue [#3](https://github.com/v1rango/baton-skill/issues/3)
- [ ] `baton status`, `baton validate`, `baton list` (multiple handoffs in `.baton/`)
- [ ] Optional MCP tools: `write_handoff`, `read_handoff`
- [ ] Only ship what users actually asked for

## Not doing (for now)

- No web app, no server, no accounts, no telemetry
- No dependency on any model provider
- No "memory" database — Baton transfers context once; it does not try to remember everything
