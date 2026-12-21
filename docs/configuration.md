# Configuration and layout

## Options

- `PI_STATUSLINE=auto|compact|table` — default `auto`.
- `PI_STATUSLINE_MIN_ROWS=45` — minimum terminal height before `auto` uses table mode.
- `PI_STATUSLINE_PR=0` — disable GitHub PR lookup.
- `PI_STATUSLINE_PR_TTL=120000` — PR cache TTL in milliseconds.
- `PI_STATUSLINE_GIT_DIVERGENCE=0` — hide the upstream ahead/behind commit counts.
- `PI_STATUSLINE_GIT_DIVERGENCE_TTL=30000` — upstream-divergence cache interval in milliseconds (minimum one second).
- `PI_STATUSLINE_GIT_DIVERGENCE_TIMEOUT` — lookup timeout in milliseconds (minimum 100 ms); defaults to 500 for a single repository and 2000 at a project-workspace root.
- `PI_STATUSLINE_GUARD_EMOJI=0` — show the session guard's full text label instead of its compact emoji.
- `PI_STATUSLINE_LAST_PROMPT=0` — hide the active-run/latest-prompt widget above the editor (recommended when prompts may be visible to others).
- `PI_STATUSLINE_K8S_CONTEXT=0` — hide the current `kubectl` context (shown by default when available).
- `PI_STATUSLINE_BEADS=0` — hide Beads work counts in the table footer.
- `PI_STATUSLINE_BEADS_TTL=30000` — Beads count refresh interval in milliseconds (minimum five seconds).
- `PI_STATUSLINE_BEADS_TIMEOUT=2000` — timeout for one Beads count lookup in milliseconds (minimum 250 ms).
- `PI_STATUSLINE_CODEX_QUOTA=0` — disable the Codex weekly-quota and credit-balance lookup and its `GPT` cell.
- `PI_STATUSLINE_CODEX_QUOTA_TTL=300000` — Codex quota refresh interval in milliseconds (minimum one minute).
- `PI_STATUSLINE_CODEX_QUOTA_STALE=900000` — age after which the last successful quota snapshot is marked stale (minimum one minute).
- `PI_STATUSLINE_CODEX_QUOTA_TIMEOUT=10000` — timeout for one Codex quota lookup in milliseconds (minimum one second).
- `PI_STATUSLINE_CODEX_BIN=codex` — Codex CLI executable to invoke.
- `PI_STATUSLINE_CLAUDE_QUOTA=0` — disable the Claude Code `/usage` lookup and its account cell. Set `1` to show `Claude ?` even when `/usage` returns a recognised subscription summary with no windows. Leave unset for automatic display.
- `PI_STATUSLINE_CLAUDE_QUOTA_TTL=900000` — Claude usage refresh interval in milliseconds (minimum one minute).
- `PI_STATUSLINE_CLAUDE_QUOTA_STALE=1800000` — age after which the last successful Claude snapshot is marked stale (minimum one minute).
- `PI_STATUSLINE_CLAUDE_QUOTA_TIMEOUT=10000` — timeout for one Claude usage lookup in milliseconds (minimum one second).
- `PI_STATUSLINE_QUOTA_CACHE=0` — disable the host-shared account quota cache; each footer then looks up on its own.
- `PI_STATUSLINE_QUOTA_CACHE_DIR=<absolute path>` — private directory for the shared cache (default `$XDG_RUNTIME_DIR/pi-statusline`, otherwise `pi-statusline` under `$XDG_CACHE_HOME` or `~/.cache`).
- `PI_STATUSLINE_OPENROUTER_WARN=0` — disable large-context OpenRouter warnings.
- `PI_STATUSLINE_OPENROUTER_WARN_TOKENS=500000` — absolute context-token warning interval; `0` disables token-based warnings.
- `PI_STATUSLINE_OPENROUTER_WARN_COST=2` — estimated uncached input-cost warning interval in dollars; `0` disables cost-based warnings.
- `PI_STATUSLINE_OPENROUTER_PROJECT=...` — project passed to `secret-api-key lookup openrouter_management`; falls back to `SECRET_API_KEY_PROJECT`.
- `PI_STATUSLINE_OPENROUTER_MANAGEMENT_KEY=...` — legacy explicit management key fallback; prefer the keyring lookup.
- `PI_STATUSLINE_OPENROUTER_CREDITS=0` — disable the OpenRouter credit-balance lookup even when a key is configured.
- `PI_STATUSLINE_OPENROUTER_CREDITS_TTL=300000` — OpenRouter balance refresh interval in milliseconds (minimum one minute).
- `PI_STATUSLINE_OPENROUTER_CREDITS_STALE=900000` — age after which the last successful balance is rendered dim (minimum one minute).
- `PI_STATUSLINE_OPENROUTER_CREDITS_TIMEOUT=5000` — timeout for one OpenRouter balance request in milliseconds (minimum 250 ms).

## Layout modes

See the [compact and table screenshots](../README.md#layouts).

### Compact footer

Compact mode is a single line. As space narrows, less-important cells are dropped before the line is truncated.

The full line uses five-block context and quota gauges. A red `GPT` gauge adds the account's credit balance (`GPT ▮▮▮▮▯ · 126 cr`); see [critical-only credits](data-sources.md#critical-only-credits). When it does not fit, [reset countdowns](#reset-countdowns) are dropped first, then those gauges shrink to three blocks, before the path, duration, PR and session cells are dropped. The guard, `ctx` and quota cells stay until the narrowest fallback, which keeps only the agent, guard, model, `ctx`, Kubernetes context, branch, divergence and session.

### Table footer

Table mode uses two bordered rows: location/session information on top, then model, capacity, usage, and session duration below. Like compact mode, it starts with five-block context and quota gauges and countdowns, then drops the countdowns and tries three blocks if needed before dropping the path or falling back to one line.

Filled-block counts round up from the rounded whole usage percentage, with zero empty and fill capped at the gauge width. For example, 14%, 26% and 52% fill one, two and three of five blocks. A five-block gauge is visually full from 81%, or a three-block gauge from 67%; full blocks do not mean the limit is reached. Colour still comes from usage, not block count: every gauge turns yellow at 40%; context turns red at 67%, GPT and Claude at 75%. Context and quota gauges shrink together.

Percentages and reset dates stay in `/quota`, not the footer. Reset times still invalidate expired quota windows, which show `?` until refreshed.

### Reset countdowns

Once an account window reaches yellow/warning usage (40%, using the same rounded percentage that colours its gauge), its gauge is followed by the time left until that window resets, rounded up: whole days for `GPT` and Claude `wk`, whole hours for Claude `5h`, for example `GPT ▮▮▮▯▯ 3d`, `Claude 5h ▮▮▮▯▯ 2h · wk ▮▮▮▯▯ 1d` or `GPT ▮▮▮▮▯ 3d · 126 cr`. Green gauges have no countdown: 39.4% stays green and 39.5% rounds to the warning boundary. This is the same at five or three blocks. A countdown under one unit shows `1d` or `1h`. It comes from the cached snapshot's reset time and never triggers a lookup. There is none when the provider reported no reset time, and none on a stale (`~`) snapshot; an expired window shows `?` as before. A young snapshot whose latest refresh failed keeps its countdown, as it keeps its gauge. Countdowns are the first quota detail dropped when the footer is tight. Claude `turn` telemetry has no countdown.

`PI_STATUSLINE=auto` (the default) selects table mode only when the terminal has at least 45 rows and is at least 100 columns wide. Otherwise it selects compact mode. `PI_STATUSLINE=compact` and `PI_STATUSLINE=table` request a layout explicitly; table mode still falls back to compact if its cells cannot fit.

### Session guard indicators

| Guard label | Footer | Meaning |
| --- | --- | --- |
| `acquiring` | ⏳ | Waiting for the worktree writer lease. |
| `implement`, one worktree lease | 🔒 | This session holds one worktree writer lease, not necessarily cwd. |
| `implement`, multiple worktree leases | 🔒N | This session holds N worktree writer leases (up to 32). |
| `implement`, zero or unavailable count | ✅ | Implement state without a reported worktree lease; may be a file-only grant. |
| `lazy` | 💤 | Implementation intent with no worktree lease; the next native write acquires only its own worktree. |
| `plan` | 🔍 | This session is guarded and read-only. |
| `conflict` | ⛔ | Another session prevented lease acquisition. |
| `lost` | 💥 | A previously held lease was lost. |
| `unguarded` | 🚨 | Guard protection is unavailable or disabled. |

One guard cell summarizes this session's authority in both layouts. The lock means this session holds worktree write authority, not that another session blocks it. Plan mode has no occupancy hint or background lock probe. Lease counts are used only in implement state; names and zero counts are never displayed. Missing or malformed counts do not imply a held lock.

Use `/leases` for full canonical identities, requested scopes, occupancy observations, and failures. The footer reads the `session-mode` and `session-mode-leases` statuses published in Pi without importing pi-session-mode. It does not infer authority from Beads or the launch directory. Guard enforcement, status publication, and `/leases` are unchanged.

Set `PI_STATUSLINE_GUARD_EMOJI=0` to preserve the full themed state label, adding a count only for multiple implement leases (for example, `implement 2`). A single lease or unavailable count remains `implement`. The distinct shapes, text fallback, and table above are the accessibility contract; colour is not required to distinguish states.

### Above-editor widget and prompt privacy

In TUI mode, the extension normally shows a dim, single-line, width-truncated latest-prompt line above the editor:

```text
Last [12:34]: [submitted prompt, truncated to the terminal width]
```

While an agent run is active, it separately adds the active parent-run model and thinking level above that prompt; this line updates if a model-tier router changes either during the run:

```text
Running: Terra 5 · thinking high
Last [12:34]: [submitted prompt, truncated to the terminal width]
```

The latest prompt is taken from your submitted input, so it can expose task details, identifiers, or secrets to anyone who can see your terminal, screenshots, recordings, or shared tmux session. Set `PI_STATUSLINE_LAST_PROMPT=0` before starting Pi to suppress both widget lines entirely.

## What it shows

- latest submitted prompt and its local submission time above the editor (single-line and width-truncated)
- active parent-run model and thinking level above that prompt; it updates when the model-tier router changes model or thinking mid-run
- hostname with a Nerd Font monitor icon
- current `kubectl` context when available
- current session name (truncated when necessary)
- one session guard cell, pinned in narrow and wide layouts, with a worktree count only for multiple implement leases and a documented text fallback
- `π` agent marker in its own cell; a compact model name such as `Sol 6.1`, `Terra 5.6`, or `Sonnet 5.5`, with `+` for a trailing GPT Pro variant and `OR` only for OpenRouter; and thinking level
- cautious context-capacity bar labelled `ctx` (green through 39%, yellow through 66%, then red); conversation context only, never subscription usage
- whatever model is active, the cached Codex account's weekly used capacity as `GPT`; its ChatGPT/Codex credit balance (`· 126 cr`, `· 0 cr` or `· ∞ cr`) appears only while that weekly gauge is red
- whatever model is active, the cached Claude Code account's 5-hour session and all-model weekly usage as `Claude 5h … · wk …` (just `Claude wk …` on plans without a 5-hour limit)
- for `pi-claude-cli` models, a separate `Claude turn …` cell when the adapter's latest binding window adds a warning, limit, overage or per-model window the account cell lacks
- both layouts use five-block context and quota gauges; account windows show a whole-day or whole-hour reset countdown at warning or critical usage; when space is tight the countdowns go first, then the gauges shrink to three blocks; fill is the used share, like `ctx`, and `/quota` provides percentages and exact reset times
- optional cached OpenRouter account credit balance labelled `OR`, immediately before the estimated session cost
- session duration
- abbreviated cwd
- worktree repo, branch, dirty/staged/untracked markers
- cached divergence from the configured upstream, shown as `⇡N` for unpushed local commits and `⇣N` for upstream commits not present locally
- cached GitHub PR number when available
- open Beads grouped by priority plus compact active and blocked counts in table mode when the cwd is inside a Beads workspace
- Pi-configured estimated cost in table mode (not provider billing or subscription usage)
- visible OpenRouter cost warnings outside the footer when large absolute context or estimated uncached input crosses a configured band
