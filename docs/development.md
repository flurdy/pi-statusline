# Development

## Install from a local checkout

`make apply` links the checkout as `~/.pi/agent/extensions/flurdy-statusline`. Override
the destination with `PI_AGENT_DIR` or `PI_EXTENSIONS_DIR`. `make verify-apply` verifies
the link, not the extension already loaded in a running Pi process.

For attended bulk installs, the workspace supplies its link planner via
`WORKSPACE_LINK_PLANNER` and uses `make apply-plan` followed by
`make apply EXPECT_PLAN_SHA256=<digest>`.

Restart Pi after the first install; use `/reload` after later changes. For a one-off
test, use `pi -e ./index.ts` without another installed copy of the extension.

## Checks

Use Node.js 22.19.0 from [`.nvmrc`](../.nvmrc):

```bash
npm ci
npm run check
```

`npm run check` runs tests, typechecking, and an exact package-contents check. Pi
supplies the runtime peer dependencies; development currently pins Pi 1.10.0.
After committing, `npm run verify:git-install` installs `HEAD` as an immutable Git
package into a temporary agent directory and checks the footer in an isolated TUI.
It requires `tmux` and Python 3.

## Related components

- The [Claude Code statusline](https://github.com/flurdy/ai-tools/tree/main/claude/statusline) stays in ai-tools. It shares this footer's visual conventions but no code; change both when a shared convention changes.
- The ai-tools [quota helpers](https://github.com/flurdy/ai-tools/tree/main/pi/quota) (`codex-quota`, `claude-quota`, `openrouter-quota`) import `codex-quota.ts`, `claude-usage.ts` and `openrouter-credits.ts` from a sibling checkout of this repository. Keep those modules' exports stable, or update the helpers in the same change.
