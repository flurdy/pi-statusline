# Pi Statusline

A Pi extension that replaces the default footer with a compact view of your model,
context usage, optional account quotas, and Git state.

## Layouts

**Compact** — a single line for smaller terminals.

![Compact Pi footer with model, context, GPT quota, and Git branch](https://raw.githubusercontent.com/flurdy/pi-statusline/main/docs/images/compact.png)

**Table** — location and Git above model, context, and quotas.

![Table Pi footer with separate location and usage rows](https://raw.githubusercontent.com/flurdy/pi-statusline/main/docs/images/table.png)

Screenshots use sample data. Auto mode chooses the table at 100 columns and 45 rows
when it fits. Set `PI_STATUSLINE=compact` or `PI_STATUSLINE=table` to request a layout.

## Install

```bash
pi install git:github.com/flurdy/pi-statusline@<commit-or-tag>
```

Restart Pi after installing. Use a [Nerd Font](https://www.nerdfonts.com/) for icons
and disable other footer extensions; the last one loaded wins. For a local checkout,
see [Development](https://github.com/flurdy/pi-statusline/blob/main/docs/development.md#install-from-a-local-checkout).

The above-editor widget can show your last submitted prompt and active run.
Set `PI_STATUSLINE_LAST_PROMPT=0` before starting Pi to hide it on shared screens.

## Reference

- [Configuration, layout, and indicators](https://github.com/flurdy/pi-statusline/blob/main/docs/configuration.md)
- [Git, Beads, quotas, and caching](https://github.com/flurdy/pi-statusline/blob/main/docs/data-sources.md)
- [Development and verification](https://github.com/flurdy/pi-statusline/blob/main/docs/development.md)

## Optional tools

Missing tools hide only their own cells. See the [options](https://github.com/flurdy/pi-statusline/blob/main/docs/configuration.md#options)
to disable a lookup even when its tool is installed.

| Tool | Cell | Without it |
|---|---|---|
| `git` | dirty markers, linked-worktree repository, upstream divergence | Hidden; Pi still supplies the branch name. |
| [`gh`](https://cli.github.com/), signed in | PR number | Hidden. |
| `kubectl` | Kubernetes context | Hidden. |
| [Codex CLI](https://github.com/openai/codex), signed in | `GPT` quota and credits | Hidden, and not retried until `/reload`. Other lookup failures show `GPT ?`. |
| [Claude Code](https://docs.anthropic.com/en/docs/claude-code), signed in | `Claude` usage windows | Hidden, and not retried until `/reload`. Other lookup failures show `Claude ?`. |
| `secret-api-key` with an `openrouter_management` entry | `OR` credit balance | Hidden; nothing is looked up unless a project or management key is configured. |
| Beads (`bd`) | open, active and blocked work in table mode | Hidden. |
| `project-workspace` | workspace-wide divergence and Beads counts | Hidden at a workspace root; nearest-repository counts still apply inside members. |
| [pi-session-mode](https://github.com/flurdy/pi-session-mode) | session guard | Hidden. |
| [pi-claude-cli](https://github.com/flurdy/pi-claude-cli) | `Claude turn` | Hidden. |
