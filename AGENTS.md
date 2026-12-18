# Agent Instructions

## Development

- Use the Node.js version in `.nvmrc`.
- Use the root npm scripts for tests, typechecking, package checks, and immutable Git-install verification.
- Keep `package.json#files` an exact runtime allowlist: every non-test root `.ts` file plus `README.md`. Do not package tests, fixtures, scripts, local configuration, or evidence.
- Keep Pi packages as `*` peers with exact development pins; never add them as runtime dependencies.
- Every external tool and companion extension stays optional: a missing one hides only its own cell. Cover new sources in the missing-tools footer test and the README's optional-tools table.
- ai-tools quota helpers import `codex-quota.ts`, `claude-usage.ts` and `openrouter-credits.ts` from a sibling checkout. Keep their exports and error messages stable, or update ai-tools in the same change.
- `fixtures/` holds copies of producer samples from ai-tools (`pi/quota/fixtures`, `shared/project-workspace/tests/fixtures`); refresh them when those contracts change.
- Keep task-scoped tracking in the Coding Agent Workbench workspace Beads store; do not initialize a competing store here.

## Delivery

- Trunk-based local-main delivery; no pull requests.
- Run `npm run check` and, after committing, `npm run verify:git-install`.
- Stage explicit paths and commit locally. Never push, tag, publish, or change a live installed extension link without explicit approval immediately beforehand.
- Keep generated output under ignored `.artifacts/`.
