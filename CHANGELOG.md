# Changelog

All notable changes to Baton are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [0.1.0] — 2026-12-25

First public release.

### Added

- `baton` Agent Skill (`SKILL.md`) with create / resume / update workflows for `HANDOFF.md`.
- 10-section handoff template (`references/TEMPLATE.md`) and good-vs-bad examples (`references/EXAMPLES.md`), including counter-examples from real failures.
- POSIX `scripts/validate.sh`: checks required sections, warns above 150 lines, and flags common secret patterns.
- Filled demo handoff (`demo/HANDOFF.md`) and a 31s demo GIF (`assets/demo.gif`).
- `docs/test-log.md` recording real OpenCode 2.2.7 runs, failures found, and fixes.

### Verified

- Create → fresh-session resume across two models (`opencode/deepseek-v4.1-flash-free`, `opencode/big-pickle`) on OpenCode 2.2.7.
- Skill discovery from `.opencode/skills/baton` and `.claude/skills/baton`.
- Edge cases: missing, stale, and multiple handoffs; secret redaction; trigger phrases ("pass the baton", "continuing in another tool").
- Not yet run in Claude Code or Codex CLI — tracked as `good first issue` issues.

[0.1.0]: https://github.com/v1rango/baton-skill/releases/tag/v0.1.0
