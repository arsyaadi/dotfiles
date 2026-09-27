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
| `ghostty` | Terminal config |
| `zellij` | Multiplexer config |
| `yazi` | Yazi config for the ssh file sidebar (single column, hidden files shown) |
| `nvim`, `lvim`, `zed` | Editor configs |
| `swiftbar` | Menu bar plugins |
| `devtools` | `~/bin/pr-*` scripts and their shared config |
| `claude` | Claude Code commands (`/pr-review`, `/pr-fix`) and the `pr-bug-hunter` agent |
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
| `github` | 5m | One submenu per gh account: PRs waiting for my review, new commits on PRs I already reviewed, my own PRs with CI state and unresolved comments |

## PR review and fix

From the GitHub menu, or from Claude Code directly:

- **`/pr-review`** looks for bugs in a PR (Opus for the diff, Sonnet for git history and scoring)
  and drafts the findings as inline comments. On someone else's PR the review stays pending until
  I submit it, which I do from the menu so the drafted summary is kept. On my own PR it's posted as
  a comment. Only the new commits get reviewed when I've reviewed the PR before.
- **`/pr-fix`** takes the unresolved review comments on my PR, makes the code changes in a separate
  worktree and opens it in Zed. I go through the diff, then either let the script commit, push and
  reply, or push myself and have it reply afterwards. Replies resolve the threads.

`/pr-review --lean` adds an over-engineering pass that needs the
[ponytail](https://github.com/DietrichGebert/ponytail) plugin:
`claude plugin marketplace add DietrichGebert/ponytail && claude plugin install ponytail@ponytail`.
Everything else only needs what's in the `claude` and `devtools` packages.

Claude never submits a review or pushes code on its own. Every write to GitHub goes through a small
script that decides what's allowed (`pr-review-post`, `pr-thread-reply`), and pushes are never
forced.

## Install

```bash
git clone git@github.com:arsyaadi/dotfiles.git ~/Desktop/projects/dotfiles
cd ~/Desktop/projects/dotfiles
brew bundle --file=Brewfile
stow -t ~ zsh starship ghostty zellij yazi nvim lvim zed swiftbar devtools claude
```

After that:

1. `gh auth login` for each GitHub account, then `gh auth switch --user <work account>`. The GitHub
   menu and the `gh` wrapper pick the accounts up from there.
2. SwiftBar: set the plugin folder to `~/.config/swiftbar` and turn on launch at login.
3. Put secrets in `~/.zshrc.local`.

The PR tools find local clones by scanning `$HOME` for the repo's origin remote, so there's nothing to
configure. `~/.config/devtools/config.example.sh` lists the optional overrides (folders to search
first, which accounts to show).

## Notes

- Assumes macOS on Apple Silicon (`/opt/homebrew`). The ssh sidebar needs Ghostty + Zellij + yazi,
  `/pr-fix` opens diffs in Zed, and the PR tools need Claude Code and `gh`.
- `.zshrc` has my own aliases and PATH entries mixed in; fork and trim.
- Pick packages: `stow zsh starship` works on its own, you don't need all of them.
- Anything that replaces a file instead of writing through the symlink (`sed -i`, some editors'
  settings UIs) breaks the link. Run `stow -R <package>` to fix it.
