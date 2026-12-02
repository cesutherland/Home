# ZSH Theme - Preview: https://cl.ly/f701d00760f8059e06dc
# Thanks to gallifrey, upon whose theme this is based

local return_code="%(?..%{$fg_bold[red]%}%? ↵%{$reset_color%})"

# user@host badge: colored over SSH/mosh or inside a container (incus exec
# doesn't set SSH_*), color hashed from the hostname. Plain %n locally.
# Pin a color with HOST_COLOR (0-255), e.g.
# `incus config set <ctr> environment.HOST_COLOR=208`.
_user_host() {
  local remote=$HOST_COLOR
  [[ -n "$SSH_CONNECTION$SSH_CLIENT" || -e /dev/incus/sock || -e /dev/lxd/sock || -e /run/host/container-manager ]] && remote=1
  if [[ -z $remote ]]; then
    local virt=$(systemd-detect-virt -c 2>/dev/null)
    [[ -n $virt && $virt != none ]] && remote=1
  fi
  if [[ -z $remote ]]; then
    MY_USER_HOST="%F{white}%n%f"
    return
  fi

  local -a palette=(39 45 51 75 81 87 82 118 154 190 226 220 214 208 209 203 198 201 207 213 171 177 141 147 123 159 121 156 192 228 216 210)
  # Exported so tmux.conf can color status-left to match.
  export HOST_COLOR=${HOST_COLOR:-${palette[$(( $(print -rn -- ${HOST%%.*} | cksum | cut -d' ' -f1) % ${#palette} + 1 ))]}}
  MY_USER_HOST="%K{$HOST_COLOR}%F{16}%B %n@%m %b%f%k"
}
_user_host

# Unused –
function get_git_branch {
  echo $(git rev-parse --abbrev-ref HEAD 2> /dev/null);
}

function get_git_remote {
  echo $(git config --get branch.$branch.remote)
}

function parse_git_unpushed {
  local branch=`get_git_branch`
  local remote=`get_git_remote`
  if [[ "$remote" == "" ]]; then
    # No remote
    echo -e "❌"
  else
    local pushed=$(git branch -v | grep "^* $branch")
    if [[ $pushed =~ "\[ahead [0-9]*" ]]
    then
      # Unpushed
      echo -e "🌱"
    else
      # Pushed
      echo -e "🌼"
    fi
  fi
}

ZSH_THEME_GIT_PROMPT_PREFIX="%{$fg_bold[yellow]%}  "
ZSH_THEME_GIT_PROMPT_SUFFIX="%{$reset_color%}"

ZSH_THEME_GIT_PROMPT_DIRTY=" %{$fg_bold[red]%}✗"
ZSH_THEME_GIT_PROMPT_CLEAN=" %{$reset_color%}"

ZSH_THEME_GIT_PROMPT_ADDED="%{$fg_bold[red]%}✚%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_MODIFIED="%{$fg_bold[red]%}✹%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_DELETED="%{$fg_bold[red]%}✖%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_RENAMED="%{$fg_bold[red]%}➜%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_UNMERGED="%{$fg_bold[red]%}═%{$reset_color%}"
ZSH_THEME_GIT_PROMPT_UNTRACKED="%{$fg_bold[red]%}✭%{$reset_color%}"

PROMPT='${MY_USER_HOST} %{$fg_bold[blue]%}%4~%{$reset_color%} $(git_prompt_info)$(git_prompt_status)$(parse_git_unpushed)%{$reset_color%}
$ '
RPS1="${return_code}"
