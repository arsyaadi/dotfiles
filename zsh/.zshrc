# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  git
  autojump
  urltools
  bgnotify
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-history-enquirer
  brew
  zsh-z
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"
export PATH="/Applications/Docker.app/Contents/Resources/bin:$PATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

export EDITOR=nano

# User
# export USER=arstzy
export USER=arsya

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.

# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# starship
eval "$(starship init zsh)"

# rbenv
# export PATH="$HOME/.rbenv/bin:$PATH"
# eval "$(rbenv init -)"

export LDFLAGS="-L/opt/homebrew/opt/openssl@1.1/lib"
export CPPFLAGS="-I/opt/homebrew/opt/openssl@1.1/include"
export PKG_CONFIG_PATH="/opt/homebrew/opt/openssl@1.1/lib/pkgconfig"

# export PATH="/usr/local/opt/msodbcsql17/bin:$PATH"
# export PATH="/usr/local/opt/mssql-tools/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

export HOMEBREW_NO_AUTO_UPDATE=true
export PATH="/opt/homebrew/Cellar/neovim/0.9.5/bin:$PATH"
# export PATH="$PATH:/Users/apple/development/flutter/bin"
export PATH=$PATH:/usr/local/opt/curl/bin
# export PATH=$PATH:/usr/local/mysql/bin
# export PATH=$PATH:/usr/local/bin
# export PATH=$PATH:/Applications/Postgres.app/Contents/Versions/13/bin
# export PATH="/opt/homebrew/opt/php@7.2/bin:$PATH"
# export PATH="/opt/homebrew/opt/php@7.2/sbin:$PATH"
# export ANDROID_HOME=/Users/apple/Library/Android/sdk
# export PATH=$ANDROID_HOME/platform-tools:$PATH
# export PATH=$ANDROID_HOME/tools:$PATH
# export PATH=$ANDROID_HOME/tools/bin:$PATH
# export PATH="$PATH:/Users/apple/.dotnet/tools"
# export PATH=$PATH:$HOME/.dotnet/tools
# export DOTNET_ROOT=$HOME/dotnet
# export PATH=$PATH:$HOME/dotnet
# export DOTNET_ROOT=/usr/local/share/dotnet
# export PATH=$DOTNET_ROOT/sdk/6.0.300:$PATH
# export DOTNET_ROOT=/usr/local/share/dotnet
# export PATH=$PATH:/usr/local/share/dotnet
# export M2_HOME=/Applications/apache-maven-3.9.6
# export PATH=$PATH:$M2_HOME/bin
# export PATH="$HOME/.cargo/bin:$PATH"
# export PATH=$HOME/.local/bin:$PATH

# jenv path to manage version in java
export PATH="$HOME/.jenv/bin:$PATH"
eval "$(jenv init -)"

# export JAVA_HOME=$(/usr/libexec/java_home -v 11)
# export PATH=$JAVA_HOME/bin:$PATH

# export JAVA_HOME=/opt/homebrew/opt/openjdk@23/libexec/openjdk.jdk/Contents/Home
# export PATH=$JAVA_HOME/bin:$PATH

# export JAVA_HOME=$(/usr/libexec/java_home -v 17)
# export PATH=$JAVA_HOME/bin:$PATH

# export JAVA_HOME=/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home
# export PATH=$JAVA_HOME/bin:$PATH

## [Completion]
## Completion scripts setup. Remove the following line to uninstall
[[ -f /Users/apple/.dart-cli-completion/zsh-config.zsh ]] && . /Users/apple/.dart-cli-completion/zsh-config.zsh || true
## [/Completion]

# Add RVM to PATH for scripting. Make sure this is the last PATH variable change.
export PATH="$PATH:$HOME/.rvm/bin"

if command -v process-compose &> /dev/null; then
  process-compose completion zsh > ~/.process-compose-completion.zsh
  source ~/.process-compose-completion.zsh
fi

export PATH=$PATH:$HOME/.pnpm-global/bin

# aliases
# terminal
alias lvim='$HOME/.local/bin/lvim'
alias cls='clear'

# development
alias phs='php artisan serve'
alias pho='php artisan optimize'
alias phoc='php artisan optimize:clear'
alias pha='php artisan'
alias nrs='npm run serve'
alias nrd='npm run dev'
alias prd='pnpm run dev'
alias grm='go run main.go'
alias gbo='go build'
alias prg='pnpm run generate'

# tailscale: daemon stays up (launchd starts it at boot), only connect/disconnect → no sudo
# menu bar switch: ~/.config/swiftbar/tailscale.5s.sh
alias tailscale-run='tailscale up'
alias tailscale-stop='tailscale down'
alias ts-prod='tailscale set --accept-routes=true'
alias ts-dev='tailscale set --accept-routes=false'

alias services-list='sudo brew services list'

# zellij
alias zel='zellij'

# Git
alias gld='git pull origin dev'


# sm-penjualan-api:
alias deploy-be-dev1="~/bin/deploy-be-dev.sh dev1"
alias deploy-be-dev2="~/bin/deploy-be-dev.sh dev2"

# sm-penjualan-frontend
alias deploy-fe-dev1="~/bin/deploy-fe-dev.sh dev1"
alias deploy-fe-dev2="~/bin/deploy-fe-dev.sh dev2"
alias deploy-fe-prod="~/bin/deploy-fe-prod.sh"

# sm-hris-frontend (dashboard)
alias deploy-hris-dev="~/bin/deploy-hris-dev.sh"
alias deploy-hris-prod="~/bin/deploy-hris-prod.sh"

# sm-hris-absen-frontend
alias deploy-hris-absen-dev="~/bin/deploy-hris-absen-dev.sh"
alias deploy-hris-absen-prod="~/bin/deploy-hris-absen-prod.sh"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"


[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"


# PHP Versions
# export PATH="/opt/homebrew/opt/php@8.2/bin:$PATH"
# export PATH="/opt/homebrew/opt/php@8.2/sbin:$PATH"

# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# opencode
export PATH=$HOME/.opencode/bin:$PATH

# ENV opencode: secrets live in ~/.zshrc.local (not in the dotfiles repo)

# Docker sock
# export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"

# Added by Antigravity IDE
export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"

# Added by Antigravity IDE
export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"


# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

alias deploy-report-golang="~/bin/deploy-report-golang.sh"
export PATH="$HOME/bin:$PATH"

# ── Warp-style ssh: yazi (sftp) sidebar + remote host:cwd prompt, nothing installed on the server ──
# load keys saved to Keychain (ssh-add --apple-use-keychain) so yazi sftp can authenticate
ssh-add --apple-load-keychain -q 2>/dev/null

# tailnet node "Wireguard" advertises /32 routes for DigitalOcean IPs (dev included) → when accepted,
# dev traffic gets routed into the tailnet. keep tailscale running, only toggle accept-routes (no sudo)
_warp_tailscale() {
  local want
  case $1 in *prod*) want=true;; *dev*|*stg*) want=false;; *) return 0;; esac
  if ! tailscale status >/dev/null 2>&1; then
    [[ $want == false ]] && return 0   # disconnected = dev is fine
    if pgrep -x tailscaled >/dev/null; then
      echo "🔌 tailscale is disconnected, connecting…"
      tailscale up || return 1
    else
      echo "🔌 tailscaled is down, starting it (needs sudo this once)…"
      sudo brew services start tailscale >/dev/null || return 1
    fi
    repeat 30 { tailscale status >/dev/null 2>&1 && break; sleep 0.5 }
  fi
  [[ $(tailscale debug prefs 2>/dev/null | awk '/"RouteAll"/{gsub(/[ ,]/,"",$2); print $2}') == $want ]] && return 0
  # don't drop prod sessions still open in another pane/tab
  if [[ $want == false ]] && pgrep -f '^ssh (-t )?[^ ]*prod|sftp://[^ ]*prod' >/dev/null; then
    echo "⚠️  prod session still open, keeping tailscale routes on (dev may fail to connect)"; return 0
  fi
  echo "🔌 tailscale accept-routes=$want"
  tailscale set --accept-routes=$want || { echo "⚠️  denied, run once: sudo tailscale set --operator=\$USER"; return 1; }
}

ssh() {
  [[ $# -eq 1 && $1 != -* ]] && { _warp_tailscale $1 || return }
  # only wrap a bare `ssh <host>` inside zellij; flags / remote commands pass through untouched
  if [[ -z $ZELLIJ || $# -ne 1 || $1 == -* ]]; then command ssh "$@"; return; fi
  local h=$1 n=${1//[^A-Za-z0-9._-]/_} vfs=~/.config/yazi/vfs.toml side tab rc b64

  # register the host in yazi's vfs.toml once, resolved from ~/.ssh/config
  grep -qF "[sftp.\"$n\"]" $vfs 2>/dev/null || command ssh -G $h | awk -v n=$n '
    $1=="hostname"{H=$2} $1=="user"{U=$2} $1=="port"{P=$2}
    END{printf "\n[sftp.\"%s\"]\nhost = \"%s\"\nuser = \"%s\"\nport = %s\n", n, H, U, P}' >> $vfs

  tab=$(zellij action list-panes -a | awk -v p=terminal_$ZELLIJ_PANE_ID '{for(i=3;i<=NF;i++) if($i==p){print $1; exit}}')
  zellij action rename-tab -t $tab "🔒 $h"
  # YAZI_SSH_PANE: the sidebar's pane-sync plugin cds / opens vim in this pane
  side=$(zellij action new-pane -d right -n "📁 $h" -- env YAZI_CONFIG_HOME=$HOME/.config/yazi-sidebar \
    YAZI_SSH_PANE=terminal_$ZELLIJ_PANE_ID yazi "sftp://$n")
  zellij action move-pane -p $side left
  repeat 4 zellij action resize -p $side decrease right   # ~30% width
  zellij action focus-pane-id terminal_$ZELLIJ_PANE_ID

  # remote prompt: injected via --rcfile, lives in memory for the session only
  rc='[ -r /etc/profile ] && . /etc/profile
for f in ~/.bash_profile ~/.bash_login ~/.profile; do [ -r "$f" ] && { . "$f"; break; }; done
__warp_title() { printf "\033]2;%s:%s\007" "${HOSTNAME%%.*}" "${PWD/#$HOME/\~}"; }
__warp_git() { local b; b=$(git branch --show-current 2>/dev/null) && [ -n "$b" ] && printf " (%s)" "$b"; }
PROMPT_COMMAND="__warp_title${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
HISTCONTROL=ignorespace${HISTCONTROL:+:$HISTCONTROL}
PS1="\[\e[1;31m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0;35m\]\$(__warp_git)\[\e[0m\]\n\$ "'
  b64=$(print -rn -- $rc | base64 | tr -d '\n')
  {
    command ssh -t $h "if command -v bash >/dev/null 2>&1; then exec bash -c 'exec bash --rcfile <(echo $b64 | base64 -d) -i'; else exec \$SHELL -l; fi"
  } always {
    zellij action close-pane -p $side 2>/dev/null
    zellij action undo-rename-tab -t $tab 2>/dev/null
  }
}

# ── Warp-style AI command: type "# <request>" + Enter → replaced by a command (NOT executed) ──
_warp_accept_line() {
  if [[ $BUFFER != '# '* ]]; then zle .accept-line; return; fi
  local out
  zle -R "🤖 thinking..."
  out=$(claude -p --model haiku --tools "" --strict-mcp-config --no-session-persistence \
    --system-prompt 'Translate the request into ONE shell command for zsh on macOS. Output only the raw command: no markdown, no explanation. If impossible, output: # <short reason>' \
    "cwd: $PWD
request: ${BUFFER#\# }" </dev/null 2>&1) || { zle -M "claude failed: $out"; return; }
  BUFFER=$(print -r -- $out | sed '/^```/d')
  CURSOR=$#BUFFER
  zle -M ""
}
zle -N accept-line _warp_accept_line

# ── SSH picker: Ctrl+S → fzf over ~/.ssh/config hosts (+ Include), Enter = ssh (with sidebar) ──
unsetopt flow_control   # free Ctrl+S from XOFF
_warp_ssh_pick() {
  local h cfg=(~/.ssh/config ${~$(awk 'tolower($1)=="include"{print $2}' ~/.ssh/config)})
  h=$(awk 'tolower($1)=="host"{for(i=2;i<=NF;i++) if($i!~/[*?]/) print $i}' $cfg 2>/dev/null | sort -u |
    fzf --height 40% --reverse --prompt 'ssh ❯ ' --preview 'ssh -G {} | grep -E "^(hostname|user|port|identityfile) "')
  zle reset-prompt
  [[ -n $h ]] && { BUFFER="ssh $h"; zle .accept-line; }
}
zle -N _warp_ssh_pick
bindkey '^S' _warp_ssh_pick

# ── gh: run as the logged-in gh account that matches the repo, else the active account ──
# A repo matches account X when it was cloned through an SSH alias named X (git@X:owner/repo) or is
# owned by X. No config: any account from `gh auth login` works.
# Scripts (SwiftBar, pr-review) call the gh binary directly, so they always use the active account.
gh() {
  local origin cand token
  origin=$(git remote get-url origin 2>/dev/null)
  if [[ -n $origin ]]; then
    # candidates: the SSH host alias (git@<alias>:…) and the repo owner
    for cand in ${${origin#*@}%%:*} ${${origin%/*}##*[:/]}; do
      [[ $cand == github.com || $cand == https || -z $cand ]] && continue
      if token=$(command gh auth token --user "$cand" 2>/dev/null) && [[ -n $token ]]; then
        GH_TOKEN=$token command gh "$@"; return
      fi
    done
  fi
  command gh "$@"
}

# machine-local settings and secrets (gitignored in the dotfiles repo)
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
