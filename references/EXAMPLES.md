# Good vs. bad handoff entries

The template only works if the entries are specific. Compare.

## Changed files

- **Bad:** "Modified several files to fix the bug."
- **Good:** "`src/export/csv.ts` — handle empty `items` array; emit header row only."

Rule: exact path + one line of what and why.

## Verified

- **Bad:** "Tests probably pass."
- **Good:** "`pnpm test` → 38 passed, 0 failed (2026-12-25 16:35)."
- **Good:** "Unverified — `pnpm build` not run yet."

Rule: a command and its observed result, or mark it unverified.

## Dead ends

- **Bad:** "Tried some DB stuff, didn't work."
- **Good:** "Tried SQLite WAL mode — CI test run deadlocked; reverted in `a1b2c3d`. Do not retry unless CI image changes."

Rule: what was tried, why it failed, when it is worth revisiting.

## Open questions

- **Bad:** "Some edge cases remain."
- **Good:** "Should empty invoices end with a trailing newline? Existing tests do not check; blocks step 2."

Rule: a decision someone can make, not a vague worry.

## Next steps

- **Bad:** "Continue implementation."
- **Good:** "Add `limit`/`offset` pagination to `GET /orders` in `src/api/orders.ts`, with tests in `tests/api/orders.test.ts`."

Rule: an action another agent can start immediately.

## Resume prompt

- **Bad:** "Continue the project."
- **Good:** "Read HANDOFF.md, verify the repo state against it, and continue from Next step 1."

Rule: copy-pasteable into a brand-new session.

## Project scope

- **Bad (from a real run):** With no `HANDOFF.md` in the project root, the agent ran `find /tmp/opencode` and read handoffs from two sibling projects before reporting that none existed.
- **Good:** Look in the project root only. Report "no `HANDOFF.md` at the project root; tree is clean at `b677c32`" and ask how to proceed.

Rule: never read a handoff (or anything else) from another project to fill the gap.

## Constraints

- **Bad (from a real run):** "Do not commit, do not bump the version, and do not tag in this session."
  That is a recap of the *previous* session's instructions; the next session does not need it and may be blocked by it.
- **Good:** "Do not push or publish; keep commits and tags local unless the user asks."
- **Good (from a real run):** "Leave `HANDOFF.md` unstaged unless the user asks to commit it."

Rule: constraints are rules for the next session, not a transcript of the last one.
