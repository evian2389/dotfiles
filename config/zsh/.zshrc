  # Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
  # Initialization code that may require console input (password prompts, [y/n]
  # confirmations, etc.) must go above this block; everything else may go below.
  if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
  fi

source ~/.env

lime-export-api-key() {
  local lime_api_key
  lime_api_key="$(pass show ai/LIME_API_KEY)" || return
  export LIME_API_KEY="$lime_api_key"
}

export LANG=ko_KR.UTF-8
export LC_ALL=ko_KR.UTF-8

vclip() {
   wl-paste --no-newline --type text/plain | wl-copy --type 'text/plain;charset=utf-8'
}

autoload -Uz bracketed-paste-magic
zle -N bracketed-paste bracketed-paste-magic
zstyle ':bracketed-paste-magic' active-widgets '*paste*'
  
  source /usr/share/cachyos-zsh-config/cachyos-config.zsh
  
  # To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
  [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
  
  
  # BEGIN opam configuration
  # This is useful if you're using opam as it adds:
  #   - the correct directories to the PATH
  #   - auto-completion for the opam binary
  # This section can be safely removed at any time if needed.
  [[ ! -r '/home/orka/.opam/opam-init/init.zsh' ]] || source '/home/orka/.opam/opam-init/init.zsh' > /dev/null 2> /dev/null
  # END opam configuration
  
  export HELIX_RUNTIME=~/workspace/helix/runtime
  export EDITOR=helix
  export VISUAL=helix
  
  PATH=~/.local/bin:~/.cargo/bin:$PATH:~/.npm-packages/bin:~/.config/emacs/bin/:$(go env GOPATH)/bin
  

  unset SSH_AGENT_PID
  if [ "${gnupg_SSH_AUTH_SOCK_by:-0}" -ne $$ ]; then
    export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
  fi
  export GPG_TTY=$(tty)
  gpg-connect-agent updatestartuptty /bye >/dev/null
  
  alias em="emacs -nw"
  alias ls="exa -al"
  alias tt="taskwarrior-tui"
  alias vi="nvim"
  alias vim="nvim"
  
  # export ZELLIJ=zellij
  # export ZELLIJ_SESSION_NAME=main
  
  # if [[ -z "$ZELLIJ" ]]; then
  #     if [[ "$ZELLIJ_AUTO_ATTACH" == "true" ]]; then
  #         zellij attach -c
  #     else
  #         zellij
  #     fi
  
  #     if [[ "$ZELLIJ_AUTO_EXIT" == "true" ]]; then
  #         exit
  #     fi
  # fi

# Added by NemoClaw installer
export PATH="$HOME/.npm-global/bin:$PATH"

# NemoClaw PATH setup
export PATH="/home/jongho3/.local/bin:$PATH"
# end NemoClaw PATH setup

source /home/jongho3/.config/broot/launcher/bash/br

export PATH="/home/jongho3/dotfiles/.local/bin:$PATH" # pi-agent-rust installer PATH

# Node(fetch/undici)가 시스템 CA 번들을 신뢰하도록 — 사내 프록시 TLS 인스펙션 환경 필수
grep -q NODE_EXTRA_CA_CERTS ~/.zshrc || export NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt
