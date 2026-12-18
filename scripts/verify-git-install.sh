#!/usr/bin/env bash
# Install HEAD as an immutable Git package into an isolated agent directory and
# check that the installed footer replaces Pi's default in a real TUI.
set -euo pipefail

repository_root=$(git rev-parse --show-toplevel)
if ! git -C "$repository_root" diff --quiet || ! git -C "$repository_root" diff --cached --quiet; then
	echo "verify-git-install requires a clean tracked working tree" >&2
	exit 1
fi
command -v tmux >/dev/null || { echo "verify-git-install requires tmux" >&2; exit 1; }

commit=$(git -C "$repository_root" rev-parse HEAD)
repository_path=flurdy/pi-statusline
temporary_root=$(mktemp -d)
tmux_socket="pi-statusline-verify-$$"
server_pid=""
cleanup() {
	tmux -L "$tmux_socket" kill-server 2>/dev/null || true
	if [[ -n "$server_pid" ]]; then
		kill "$server_pid" 2>/dev/null || true
		wait "$server_pid" 2>/dev/null || true
	fi
	rm -rf "$temporary_root"
}
trap cleanup EXIT

http_root="$temporary_root/http-root"
bare_repository="$http_root/$repository_path.git"
mkdir -p "$(dirname "$bare_repository")"
git clone --bare --no-local "$repository_root" "$bare_repository" >/dev/null 2>&1
git --git-dir="$bare_repository" update-server-info

port=$(node -e 'const net = require("node:net"); const server = net.createServer(); server.listen(0, "127.0.0.1", () => { console.log(server.address().port); server.close(); });')
python3 -m http.server "$port" --bind 127.0.0.1 --directory "$http_root" >"$temporary_root/http-server.log" 2>&1 &
server_pid=$!
repository_url="http://localhost:$port/$repository_path.git"
for _ in $(seq 1 50); do
	git ls-remote "$repository_url" HEAD >/dev/null 2>&1 && break
	sleep 0.1
done
if ! git ls-remote "$repository_url" HEAD >/dev/null 2>&1; then
	cat "$temporary_root/http-server.log" >&2
	echo "temporary Git HTTP server did not become ready" >&2
	exit 1
fi

agent_dir="$temporary_root/agent"
work_dir="$temporary_root/work"
mkdir -p "$agent_dir" "$work_dir"
isolated_env=(
	env -u SECRET_API_KEY_PROJECT -u PI_STATUSLINE_OPENROUTER_PROJECT
	PI_CODING_AGENT_DIR="$agent_dir" PI_SKIP_VERSION_CHECK=1 PI_TELEMETRY=0
	GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=5"
	PI_STATUSLINE=compact PI_STATUSLINE_CODEX_QUOTA=0 PI_STATUSLINE_CLAUDE_QUOTA=0
	PI_STATUSLINE_PR=0 PI_STATUSLINE_BEADS=0 PI_STATUSLINE_K8S_CONTEXT=0
)
(cd "$work_dir" && "${isolated_env[@]}" pi install "git:$repository_url@$commit")
test "$(git -C "$agent_dir/git/localhost/$repository_path" rev-parse HEAD)" = "$commit"

printf -v pi_command '%q ' "${isolated_env[@]}" pi --no-session
printf '%s\n' 'set -g default-shell /bin/sh' 'set -g remain-on-exit on' >"$temporary_root/tmux.conf"
tmux -L "$tmux_socket" -f "$temporary_root/tmux.conf" new-session -d -x 140 -y 40 -c "$work_dir" "$pi_command"
screen=""
for _ in $(seq 1 60); do
	screen=$(tmux -L "$tmux_socket" capture-pane -p -t 0 2>/dev/null || true)
	grep -Eq '^π │ .* ctx │' <<<"$screen" && break
	sleep 0.5
done
if ! grep -Eq '^π │ .* ctx │' <<<"$screen"; then
	printf '%s\n' "$screen" >&2
	echo "installed statusline footer did not render" >&2
	exit 1
fi

echo "Verified Git package at immutable ref $commit renders its footer"
