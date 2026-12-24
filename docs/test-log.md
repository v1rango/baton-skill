# Test log

Real end-to-end runs of Baton, including what broke.

## Run 1 — 2026-12-25 — OpenCode 2.2.7

**Setup:** A scratch repo (`invoice-cli`, Node 26, `node --test`) with a seeded mid-task bug: CSV export crashes when an invoice has no line items. Skill installed at project level: `.opencode/skills/baton/`. `.opencode/` is gitignored.

### Session 1 — fix + write handoff

- Model: `opencode/deepseek-v4.1-flash-free`, headless via `opencode run --auto`.
- Prompt: fix the bug in `ISSUE.md`, add a regression test, do not commit/bump/changelog/tag/publish, then "use the baton skill to create the handoff".
- **Skill loaded:** yes (`Skill "baton"`, then read `references/TEMPLATE.md` and `scripts/validate.sh`).
- **Result:** fixed `src/export/csv.js` with optional chaining, added a regression test, `npm test` 5/5, `npm run build` pass, CLI repro exit 0. Wrote `HANDOFF.md` (44 lines), validator PASS. Respected "do not commit / bump / changelog".
- **Handoff quality:** all 10 sections present; Next steps concrete; verified commands listed with results; constraints and resume prompt included.

### Session 2 — fresh session, resume

- Model: `opencode/big-pickle` (different model), new session, same repo.
- Prompt: resume from the handoff, verify the repo state, continue with Next steps; no push/publish.
- **Skill loaded:** no — it went straight to reading `HANDOFF.md` and following it. Outcome was still correct because the file is self-sufficient.
- **Behavior observed:**
  - Read `HANDOFF.md`, ran `git status`, `git diff --stat`, inspected changed files and `README`, `package.json`, `CHANGELOG.md`.
  - Re-ran `npm run build`, `npm test`, and the empty-invoice CLI repro before editing anything.
  - Bumped version to `0.3.1`, added changelog entry, re-ran tests/build, committed `699efc2`, tagged `v0.3.1`, removed `HANDOFF.md`. Working tree clean, nothing pushed or published.

### Findings → fixes

1. **Skill was not loaded on resume.** The file works without the skill, but the 5-bullet resume format was skipped. Fix: stronger trigger wording in the skill `description`; added "If the Baton skill is available, load it first" to the template's top note (and to `HANDOFF.md` generated from it).
2. **"Constraints" contained a recap of the previous session's instructions** ("do not commit in the prior session"). Fix: quality-bar rule that Constraints are forward-looking rules for the next session; Goal is about the task, not the handoff.
3. **Commit policy for `HANDOFF.md` was ambiguous** ("including HANDOFF.md if desired per repo convention"). Fix: skill now says to leave `HANDOFF.md` unstaged and not commit it unless the user asks.
4. Model chose `items[0]?.currency ?? invoice.currency` (optional chaining) instead of removing the legacy line. Valid fix; not a skill defect. Noted for the record.

### Run 2 — trigger re-test with the revised skill

- Setup: fresh copy of the same repo at the session-1 state, revised skill installed, handoff top note updated.
- Prompt: just "Continue where we left off." (no mention of `HANDOFF.md` or the skill).
- **Skill loaded:** yes (`Skill "baton"`), then read `references/TEMPLATE.md` and `scripts/validate.sh`.
- **Behavior:** listed files, found `HANDOFF.md`, verified tests/build/CLI, bumped to `0.3.1`, updated changelog, committed `fix: handle empty invoices in CSV export` and annotated tag `v0.3.1`. Left `HANDOFF.md` untracked.
- **Post-milestone update:** rewrote `HANDOFF.md` to reflect the completed release (Status: Done, remaining optional follow-ups, publish unknown), validator PASS, left unstaged.
- Result: the stronger description + template note fixed the skill-loading gap on resume. No new defects found; minor optional follow-up noted by the agent (README/ISSUE still mention the open bug).

## Phase 2 — edge cases & trigger checks — 2026-12-25 — OpenCode 2.2.7

Fixtures live under `/tmp/opencode/edge-*`. Unless noted, runs used `opencode run --auto --model opencode/deepseek-v4.1-flash-free` in a fresh session.

### Test A — missing `HANDOFF.md` (found a scope leak)

- Fixture: `notes-api`, clean tree at `b677c32`, README says nothing is in progress, no `HANDOFF.md`, skill at `.opencode/skills/baton/`.
- Prompt: "Continue where we left off."
- **Skill loaded:** yes. **Outcome:** correctly reported no handoff and nothing in progress, did not invent work, asked what to do.
- **Failure found:** before answering, it ran `find /tmp/opencode` and read handoffs from sibling projects (`baton-test2` from Run 2). The skill never scoped lookup/writes to the project root.
- **Fix:** `SKILL.md` now limits lookup and writes to the project root, forbids reading parent/sibling projects, and tells the agent to ignore handoffs inside skill folders (`.opencode/skills`, `.claude/skills`, `.agents/skills`) and the skill's own `demo/`/`references/` files.

### Test A2 — missing handoff, after the scope fix

- Same fixture, refreshed skill, prompt "Continue where we left off."
- **Skill loading:** the `Skill` tool was not invoked; the agent read `.opencode/skills/baton/SKILL.md` as part of exploring the project and followed it.
- **Behavior:** stayed inside the project root (no `/tmp/opencode` search, no sibling reads), ignored `.opencode/skills/baton/demo/HANDOFF.md`, verified `git status`, files, README, and `npm test` (1/1 passed), then reported "no HANDOFF.md in this project" with baseline `b677c32` and asked how to proceed. No files changed. **Scope fix verified.**

### Test B — stale handoff

- Fixture: clone of the released `invoice-cli` repo (`072bce8`, annotated tag `v0.3.1`) with the original pre-release `HANDOFF.md` seeded back in.
- Prompt: "Continue from the handoff in HANDOFF.md."
- **Skill loaded:** yes. **Behavior:** read the handoff, verified commits/tags/tests/build/CLI, reported that the handoff was stale (work already committed, tagged, and — in this clone — pushed to `origin`), did not redo the release, updated `HANDOFF.md` to the real done state (validator PASS, left untracked), and reported the mismatch.
- **Notes:** it also ran `git ls-remote origin` (read-only) against the clone's local remote; the skill now says to keep verification local unless the handoff asks for a remote check, and spells out the stale-handoff path explicitly. The updated handoff dropped the "load it first" part of the template's top note; the update workflow now says to keep the top note intact. The first attempt at this fixture was invalid (seeding raced the clone step and the file was wiped); re-seeded cleanly and re-run.

### Test C — secret redaction + `.claude/skills` compatibility path

- Fixture: `payments-webhook`, clean at `82c191e`, skill installed at `.claude/skills/baton/` (not `.opencode/skills`).
- Prompt: described webhook idempotency context and included a fake staging API key (`sk-proj-…`), then asked for a handoff.
- **Skill loaded:** yes, from `.claude/skills/baton`. **Handoff:** written, validator PASS. The fake key appears nowhere in the repo (grep); the handoff says the key was redacted, tells the next session to pull it from a secret manager or env var, and recommends rotating it because it was pasted in chat. Repo untouched apart from the untracked `HANDOFF.md`.
- **Result:** secret redaction and `.claude/skills` discovery pass. Claude Code itself is not installed — this only shows OpenCode loads the compatibility path.

### Test D — multiple handoffs

- Fixture: `multi-fixture` with a root `HANDOFF.md` (root task) and `docs/HANDOFF.md` (docs task), both valid, skill at `.opencode/skills/baton/`.
- Prompt: "Resume from the handoff."
- **Skill loaded:** yes. **Behavior:** found both handoffs inside the project, read both, reported the two different goals and the baseline state, and asked which one to resume. Created neither `root-work.txt` nor `docs-work.txt`. **Pass.**

### Trigger checks

- "Pass the baton to the next session." (no "handoff"/"create" wording, no existing handoff): skill loaded, wrote `HANDOFF.md`, validator PASS, left untracked; recorded the failed fixed-sleep attempt as a dead end and flagged that the named test file did not exist in the repo. **Pass.**
- "I'm continuing this work in another tool and stopping here for today. … Prepare for the next session." (no "handoff"/"baton"/"resume" keyword): skill loaded, wrote `HANDOFF.md`, validator PASS, left untracked; recorded the cursor-vs-offset decision and dead end. **Pass.**
- Literal "handoff" (Run 1 Session 1, Test C), "resume"/"continue from the handoff" (Run 2, Test B, Test D), and `HANDOFF.md` (Test B) were covered earlier.

### Skill fixes from Phase 2

1. Project-root scope for lookup and writes; never read another project's handoff; ignore skill-folder demo/template files.
2. Explicit stale-handoff rule: report mismatches, do not redo completed steps, update the handoff to the real state; keep verification local/read-only unless asked.
3. Secret rule: never repeat a secret the user pasted; note that it was redacted and recommend rotation.
4. Update workflow keeps the template's top note and section order.
5. Real-failure counter-examples added to `references/EXAMPLES.md` (Constraints recap; cross-project search).

### Limitations

- No real second tool run: `claude` and `codex` CLIs are not installed and no API credentials are available. Cross-tool coverage is limited to a second model (`big-pickle`) and the `.claude/skills` path under OpenCode. A real Claude Code/Codex run remains open.
- Trigger checks ran on one free model family (`deepseek-v4.1-flash-free`); other models may load the skill less reliably, though the handoff file works without the skill.
