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
