#!/bin/bash
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# <swiftbar.hideSwiftBar>true</swiftbar.hideSwiftBar>
# Keep awake, lid closed included (pmset disablesleep), but only while online.
# Needs passwordless sudo for: /usr/bin/pmset disablesleep 0|1

SELF=${SWIFTBAR_PLUGIN_PATH:-$(cd "$(dirname "$0")" && pwd)/$(basename "$0")}
FLAG=~/.keepawake
PM="sudo -n /usr/bin/pmset disablesleep"

sleep_disabled() { [[ $(pmset -g | awk '/SleepDisabled/{print $2}') == 1 ]]; }
online() { curl -s -m5 -o /dev/null http://captive.apple.com; }
# sfconfig = base64 JSON for SF Symbol rendering (colors per symbol layer)
sf() { printf '%s' "$1" | base64; }

case $1 in
  on)  touch "$FLAG"; $PM 1; exit ;;
  off) rm -f "$FLAG"; $PM 0; exit ;;
esac

if [[ -f $FLAG ]]; then
  if online; then net=online; sleep_disabled || $PM 1
  else net=offline; sleep_disabled && $PM 0; fi
fi

if sleep_disabled; then state=awake
elif [[ $net == online ]]; then state=nosudo
elif [[ -f $FLAG ]]; then state=waiting
else state=off
fi

case $state in
  awake)
    echo "| sfimage=cup.and.heat.waves.fill sfconfig=$(sf '{"renderingMode":"Palette","colors":["#fab387","#fe640b"],"weight":"semibold"}')" ;;
  waiting)
    echo "| sfimage=wifi.exclamationmark sfconfig=$(sf '{"renderingMode":"Palette","colors":["#f9e2af","#df8e1d"],"weight":"semibold"}')" ;;
  nosudo)
    echo "| sfimage=exclamationmark.triangle.fill sfcolor=#f38ba8" ;;
  off)
    echo "| sfimage=moon.zzz" ;;
esac

echo "---"
case $state in
  awake)   echo "Melek terus, tutup lid aman | sfimage=checkmark.circle.fill" ;;
  waiting) echo "Offline, sleep dibolehin | sfimage=wifi.slash" ;;
  nosudo)  echo "pmset butuh password, cek sudoers | sfimage=lock.fill color=#f38ba8" ;;
  off)     echo "Sleep normal | sfimage=moon.zzz" ;;
esac
[[ -f $FLAG ]] && echo "Aktif sejak $(stat -f '%Sm' -t '%H:%M' "$FLAG") | size=12 color=#9399b2"
echo "---"
if [[ -f $FLAG ]]; then
  echo "Matikan keep awake | bash='$SELF' param1=off terminal=false refresh=true sfimage=power"
else
  echo "Nyalakan keep awake | bash='$SELF' param1=on terminal=false refresh=true sfimage=bolt.fill"
fi
