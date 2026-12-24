# HANDOFF — invoice-cli — 2026-12-25 16:40

> Next session: read this file completely before touching the repo. Verify every claim against the repo, then start with Next steps item 1. If the Baton skill is available, load it first.

## Goal
Fix `invoice-cli export --csv` crashing on invoices with no line items, and ship v0.3.1.

## Status
Root cause found and fix implemented in `src/export/csv.ts`. Tests pass locally. Not yet committed or released.

## Changed files
- `src/export/csv.ts` — handle empty `items` array; emit header row only.
- `tests/export.test.ts` — added regression test for an invoice with zero items.
- `CHANGELOG.md` — added "0.3.1 — unreleased" entry.

## Decisions
- Export a header-only CSV for empty invoices instead of skipping the row — matches the documented schema and the JSON exporter.
- Rejected patching this downstream in `bin/invoice.js`; the bug belongs to the exporter.

## Verified
- `pnpm test` → 38 passed, 0 failed (2026-12-25 16:35).
- `node bin/invoice.js export demo/empty.json --csv` → header row only, exit code 0.

## Dead ends
- Tried defaulting `items` to `[{}]` — emits a fake blank line item; reverted.

## Open questions
- Should empty invoices end with a trailing newline? Existing tests do not check; minor, does not block.

## Next steps
1. Run `git diff` and commit the three changed files with message `fix(export): handle invoices without items`.
2. Bump version to `0.3.1` in `package.json` and move the CHANGELOG entry out of "unreleased".
3. Run `pnpm test && pnpm build`.
4. Tag `v0.3.1` and publish to npm.

## Constraints
- No new runtime dependencies.
- Keep Node 22+ support.
- Do not touch `src/import/` (separate PR in progress).

## Resume prompt
Read HANDOFF.md, verify the repo state against it, and continue from Next step 1.
