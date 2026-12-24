#!/bin/bash
# Run as the signed-in user. Only Codex itself runs on the schedule.
set -euo pipefail
umask 077
cd "$HOME"
[[ $(uname -s) == Darwin && $EUID -ne 0 ]] || { echo "Запустите на Mac без sudo."; exit 1; }
label=education.itgarden.codex.plugins
target="gui/$UID"
agent="$HOME/Library/LaunchAgents/$label.plist"
if [[ ${1:-} == --stop ]]; then
  launchctl bootout "$target/$label" 2>/dev/null || true
  if [[ -f "$agent" ]]; then mv "$agent" "$agent.disabled"; fi
  echo "Автообновление IT Garden отключено. Плагин остаётся в Codex."
  exit
fi
[[ $# == 0 ]] || { echo "Для установки запусти без параметров, для остановки используй --stop."; exit 2; }
source_url=https://github.com/glitchy-swg/itgarden-lead-status.git
codex_bin=$(command -v codex || true)
if [[ -z "$codex_bin" ]]; then
  for path in /Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex /Applications/Codex.app/Contents/Resources/codex; do
    if [[ -x "$path" ]]; then codex_bin="$path"; break; fi
  done
fi
[[ "$codex_bin" = /* && -x "$codex_bin" ]] || { echo "Нужен Codex CLI с командой plugin."; exit 1; }
export CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
[[ "$CODEX_HOME" = /* ]] || exit 1
export GIT_TERMINAL_PROMPT=0
"$codex_bin" plugin marketplace add "$source_url" --ref main
"$codex_bin" plugin add itgarden-lead-status-live@itgarden-work
"$codex_bin" plugin list --marketplace itgarden-work
mkdir -p "$HOME/Library/LaunchAgents"
tmp=$(mktemp "$agent.XXXXXX")
trap 'rm -f "$tmp"' EXIT
plutil -create xml1 "$tmp"
plutil -insert Label -string "$label" "$tmp"
plutil -insert ProgramArguments -array "$tmp"
args=("$codex_bin" plugin marketplace upgrade itgarden-work)
for i in "${!args[@]}"; do plutil -insert "ProgramArguments.$i" -string "${args[$i]}" "$tmp"; done
plutil -insert RunAtLoad -bool true "$tmp"
plutil -insert StartInterval -integer 3600 "$tmp"
plutil -insert WorkingDirectory -string "$HOME" "$tmp"
plutil -insert EnvironmentVariables -dictionary "$tmp"
plutil -insert EnvironmentVariables.GIT_TERMINAL_PROMPT -string 0 "$tmp"
plutil -insert EnvironmentVariables.CODEX_HOME -string "$CODEX_HOME" "$tmp"
plutil -insert EnvironmentVariables.PATH -string "/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin:/usr/local/bin:$(dirname "$codex_bin")" "$tmp"
plutil -lint "$tmp"
if launchctl print "$target/$label" >/dev/null 2>&1; then launchctl bootout "$target/$label"; fi
mv "$tmp" "$agent"
launchctl bootstrap "$target" "$agent"
launchctl print "$target/$label" | grep -E 'program =|run interval|state ='
