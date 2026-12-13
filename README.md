# dotfiles

My macOS setup: Ghostty + Zellij for the terminal, zsh with starship, a few SwiftBar menu bar
plugins, and some scripts that let Claude Code review and fix GitHub pull requests.

Managed with [GNU Stow](https://www.gnu.org/software/stow/). Every top-level folder is a package
laid out like `$HOME`, and `stow <package>` symlinks it into place. The files in this repo are the
live config, so editing them here edits the real thing.

## What's in here

| Package | Contents |
|---|---|
| `zsh` | `.zshrc` (oh-my-zsh, starship, aliases, the shell tricks below) |
| `starship` | Prompt config |
| `ghostty` | Terminal config (Maki theme; wallpaper `maki-bg.jpg` is gitignored, add your own) |
| `zellij` | Multiplexer config |
| `fastfetch` | System info with an image logo (`maki.png` is gitignored, add your own) |
| `yazi` | Yazi config for the ssh file sidebar (single column, hidden files shown) |
| `nvim`, `lvim`, `zed` | Editor configs |
| `swiftbar` | Menu bar plugins |
| `nix` | nix-darwin flake (kept here, not stowed) |
| `Brewfile` | Everything installed with Homebrew |

## Shell

- **`ssh <host>` inside Zellij** opens a yazi sidebar on the left browsing the server over SFTP,
  renames the tab to the host, and gives the remote shell a prompt with `user@host:cwd (branch)`.
  Nothing gets installed on the server. The prompt is sent through `bash --rcfile` for that session
  only.
- **`# <request>` then Enter** asks Claude for a shell command and puts it on the prompt. It never
  runs by itself.
- **`Ctrl+S`** opens an fzf picker over the hosts in `~/.ssh/config`.
- **`gh`** runs as whichever logged-in account matches the repo (cloned through an SSH alias with
  that account's name, or owned by it), and as the active account everywhere else.
- Secrets go in `~/.zshrc.local`, which `.zshrc` sources and git ignores.

## Menu bar (SwiftBar)

| Plugin | Refresh | Does |
|---|---|---|
| `tailscale` | 5s | Shows prod/dev mode and switches between them (accept-routes on/off) without sudo. Specific to a tailnet where prod sits behind subnet routes; skip it otherwise |
| `devservers` | 10s | Lists local dev servers (php, node, go run, python…) with open and kill actions |
| `docker` | 30s | Colima status and containers, with start, stop, restart and logs |

## PR review and fix

That lives in its own repo now: [pr-tools](https://github.com/arsyaadi/pr-tools), with `/pr-review`,
`/pr-fix` (Claude Code, Codex, Antigravity) and the GitHub menu bar. Install it separately
(see Install below). My settings for it are in `~/.config/pr-tools/config` (not committed).

## Install

```bash
git clone git@github.com:arsyaadi/dotfiles.git ~/Desktop/projects/dotfiles
cd ~/Desktop/projects/dotfiles
brew bundle --file=Brewfile
stow -t ~ zsh starship ghostty zellij fastfetch yazi nvim lvim zed swiftbar
curl -fsSL https://raw.githubusercontent.com/arsyaadi/pr-tools/main/install.sh | bash
```

After that:

1. `gh auth login` for each GitHub account, then `gh auth switch --user <work account>`. The GitHub
   menu and the `gh` wrapper pick the accounts up from there.
2. SwiftBar: set the plugin folder to `~/.config/swiftbar` and turn on launch at login, then re-run
   the pr-tools installer for the GitHub menu.
3. Put secrets in `~/.zshrc.local`.

## Notes

- Assumes macOS on Apple Silicon (`/opt/homebrew`). The ssh sidebar needs Ghostty + Zellij + yazi.
- `.zshrc` has my own aliases and PATH entries mixed in; fork and trim.
- Pick packages: `stow zsh starship` works on its own, you don't need all of them.
- Anything that replaces a file instead of writing through the symlink (`sed -i`, some editors'
  settings UIs) breaks the link. Run `stow -R <package>` to fix it.
