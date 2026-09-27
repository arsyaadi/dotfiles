#!/bin/bash
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Local dev servers: listening TCP ports owned by dev runtimes (php, node, go run, python, ...).
# Clicking "Kill" re-runs this script with: kill <pid>

export PATH=/usr/bin:/bin:/usr/sbin:/sbin

if [[ $1 == kill ]]; then kill "$2"; exit; fi

# dev runtime = known interpreter, a `go run` binary, or a binary built inside a project dir
is_dev() {
  case ${1##*/} in php|node|bun|deno|python*|Python|ruby|java|air|dlv) return 0 ;; esac
  [[ $1 == */go-build*/exe/* || $1 == "$HOME"/Desktop/* || $1 == "$HOME"/code/* || $1 == "$HOME"/go/bin/* ]]
}

rows=()
while read -r pid port; do
  exe=$(ps -o comm= -p "$pid") || continue
  is_dev "$exe" || continue
  cwd=$(lsof -a -p "$pid" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p')
  [[ $cwd == / ]] && continue   # launchd daemons (e.g. agentmemory), not dev servers
  rows+=("$port|$pid|${exe##*/}|${cwd##*/}")
done < <(lsof -nP -iTCP -sTCP:LISTEN -Fpn 2>/dev/null |
  awk '/^p/{p=substr($0,2)} /^n/{sub(/.*:/,"",$0); print p, $0}' | sort -u -k2,2n)

if (( ${#rows[@]} == 0 )); then
  echo "| sfimage=bolt.slash"
  echo "---"
  echo "No dev servers running"
  exit
fi

echo "${#rows[@]} | sfimage=bolt.fill"
echo "---"
for r in "${rows[@]}"; do
  IFS='|' read -r port pid cmd proj <<<"$r"
  echo ":$port  $cmd · ${proj:-?} | font=Menlo size=12"
  echo "--Open http://localhost:$port | href=http://localhost:$port"
  echo "--Kill (pid $pid) | bash='$SWIFTBAR_PLUGIN_PATH' param1=kill param2=$pid terminal=false refresh=true color=red"
done
