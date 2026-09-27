#!/bin/bash
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Tailscale prod/dev switch. prod = accept-routes on (tailnet reaches prod), dev = routes off.
# Clicking a menu item re-runs this script with an action argument.

TS=/opt/homebrew/bin/tailscale
SELF=${SWIFTBAR_PLUGIN_PATH:-$(cd "$(dirname "$0")" && pwd)/$(basename "$0")}

connected() { "$TS" status >/dev/null 2>&1; }
wait_up() { for _ in $(seq 30); do connected && return; sleep 0.5; done; }

case $1 in
  prod) connected || { "$TS" up; wait_up; }; "$TS" set --accept-routes=true; exit ;;
  dev)  connected || { "$TS" up; wait_up; }; "$TS" set --accept-routes=false; exit ;;
  off)  "$TS" down; exit ;;
  start-daemon)
    osascript -e 'do shell script "/opt/homebrew/bin/brew services start tailscale" with administrator privileges'
    exit ;;
esac

if ! pgrep -x tailscaled >/dev/null; then state=down
elif ! connected; then state=off
elif [[ $("$TS" debug prefs 2>/dev/null | awk '/"RouteAll"/{gsub(/[ ,]/,"",$2); print $2}') == true ]]; then state=prod
else state=dev
fi

case $state in
  prod) echo "🔀 prod | color=#e64553,#f38ba8" ;;
  dev)  echo "🔀 dev" ;;
  off)  echo "⭘ ts off" ;;
  down) echo "⭘ ts down" ;;
esac
echo "---"
if [[ $state == down ]]; then
  echo "Start daemon (asks password) | bash='$SELF' param1=start-daemon terminal=false refresh=true"
  exit
fi
echo "Prod (routes on) | bash='$SELF' param1=prod terminal=false refresh=true checked=$([[ $state == prod ]] && echo true || echo false)"
echo "Dev (routes off) | bash='$SELF' param1=dev terminal=false refresh=true checked=$([[ $state == dev ]] && echo true || echo false)"
echo "---"
echo "Disconnect | bash='$SELF' param1=off terminal=false refresh=true checked=$([[ $state == off ]] && echo true || echo false)"
