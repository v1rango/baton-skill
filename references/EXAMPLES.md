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
