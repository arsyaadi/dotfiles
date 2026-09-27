# Optional overrides for the local dev tools (SwiftBar GitHub menu, ~/bin/pr-*).
# Everything works without this file. To override something:
#   cp ~/.config/devtools/config.example.sh ~/.config/devtools/config.sh   (gitignored)
# and uncomment what you need. Sourced by bash; no secrets here (tokens come from `gh auth`).

# Where to look for local clones first, in order. By default the tools scan $HOME for a clone whose
# origin remote matches the PR's repo, and pick the most recently used one if there are several.
# Set this when you want a specific folder to win.
# PROJECT_DIRS=("$HOME/code/work" "$HOME/code/personal")

# Which gh accounts the SwiftBar GitHub menu shows, in this order. By default: every account from
# `gh auth status`, the active one first.
# GH_ACCOUNTS=(work-login personal-login)
