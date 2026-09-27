# Shared settings for the local dev tools (SwiftBar plugins, ~/bin/pr-*, the gh wrapper in .zshrc).
# Copy to config.sh (gitignored) and edit:
#   cp ~/.config/devtools/config.example.sh ~/.config/devtools/config.sh
# Sourced by bash and zsh. No secrets here; tokens come from `gh auth`.

# Where local clones live, searched in order. The PR tools match repos by their origin remote, so
# folder names don't have to match repo names. On duplicates the first directory wins.
PROJECT_DIRS=("$HOME/code/work" "$HOME/code/personal")

# gh accounts shown in the SwiftBar GitHub menu, in this order. Each must be logged in
# (`gh auth login`, check with `gh auth status`). Keep the work account active:
#   gh auth switch --user work-login
GH_ACCOUNTS=(work-login personal-login)

# Side-project account for the `gh` wrapper in .zshrc: inside repos cloned through an SSH host alias
# with this name (git@personal-login:owner/repo.git) or owned by it, gh runs as this account.
# Leave empty to always use the active account.
GH_SIDE_ACCOUNT=personal-login
