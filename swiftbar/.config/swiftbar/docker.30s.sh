#!/bin/bash
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Colima + docker containers. Menu actions re-run this script with an action argument.

export PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin

case $1 in
  colima) colima "$2"; exit ;;
  ctr)    docker "$2" "$3" >/dev/null; exit ;;
  # logs open in a new Ghostty window
  logs)   open -na Ghostty.app --args -e docker logs -f --tail 200 "$2"; exit ;;
esac

# docker ps fails when colima is down; much cheaper than `colima status` (0.03s vs 0.6s CPU)
if ! ctrs=$(docker ps -a --format '{{.Names}}|{{.State}}|{{.Status}}|{{.Image}}' 2>/dev/null); then
  echo "| sfimage=shippingbox"
  echo "---"
  echo "Colima stopped"
  echo "Start colima | bash='$SWIFTBAR_PLUGIN_PATH' param1=colima param2=start terminal=false refresh=true"
  exit
fi

running=$(grep -c '|running|' <<<"$ctrs")
echo "$running | sfimage=shippingbox.fill"
echo "---"
[[ -z $ctrs ]] && echo "No containers"
while IFS='|' read -r name state status image; do
  [[ -z $name ]] && continue
  [[ $state == running ]] && dot="🟢" || dot="⚪️"
  echo "$dot $name | font=Menlo size=12"
  echo "--$status · $image | size=11"
  if [[ $state == running ]]; then
    echo "--Stop | bash='$SWIFTBAR_PLUGIN_PATH' param1=ctr param2=stop param3=$name terminal=false refresh=true"
    echo "--Restart | bash='$SWIFTBAR_PLUGIN_PATH' param1=ctr param2=restart param3=$name terminal=false refresh=true"
    echo "--Logs | bash='$SWIFTBAR_PLUGIN_PATH' param1=logs param2=$name terminal=false"
  else
    echo "--Start | bash='$SWIFTBAR_PLUGIN_PATH' param1=ctr param2=start param3=$name terminal=false refresh=true"
  fi
done <<<"$ctrs"
echo "---"
echo "Stop colima | bash='$SWIFTBAR_PLUGIN_PATH' param1=colima param2=stop terminal=false refresh=true color=red"
