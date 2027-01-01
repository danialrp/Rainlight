#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
label=local.desktop.rainlight.login
domain="gui/$(id -u)"
file="$HOME/Library/LaunchAgents/$label.plist"
template=$(mktemp)
trap 'rm -f "$template"' EXIT
plutil -replace ProgramArguments.2 -string "$PWD/Rainlight.app" -o "$template" "$PWD/$label.plist"
case "$1" in
 enable)
    plutil -lint "$template"
    test "$(plutil -extract ProgramArguments.2 raw "$template")" = "$PWD/Rainlight.app"
    codesign --verify --strict "$PWD/Rainlight.app"
    mkdir -p "$HOME/Library/LaunchAgents"
    if [[ -e "$file" ]]; then cmp "$template" "$file"; else install -m 644 "$template" "$file"; fi
    if ! launchctl print "$domain/$label" >/dev/null 2>&1; then
       launchctl bootstrap "$domain" "$file"
    fi
    ;;
 disable)
    cmp "$template" "$file"
    if launchctl print "$domain/$label" >/dev/null 2>&1; then launchctl bootout "$domain/$label"; fi
    mv "$file" "$HOME/.Trash/$label-$(date +%s).plist"
    ;;
 status) launchctl print "$domain/$label" ;;
 *) echo "Usage: login.sh enable|disable|status" >&2; exit 2 ;;
esac
