# cdf - cd to selected directory
cdf() {
  local dir
  dir=$(find ${1:-.} -path '*/\.*' -prune \
                  -o -type d -print 2> /dev/null | fzf +m) &&
  cd "$dir"
}

# fh - search in your command history (exact match) and put selected command in the prompt
fh() {
  local cmd
  cmd=$(
    ([ -n "$ZSH_NAME" ] && fc -l 1 || history) |
      fzf +s --tac -e |
      sed 's/ *[0-9]* *//'
  ) || return

  print -z -- "$cmd"
}

# fv - fzf (default file list) with bat preview, open the selection in nvim: fv [dir|zoxide-query]
fv() {
  local dir="${1:-.}" file
  if [[ ! -d "$dir" ]]; then
    dir=$(zoxide query -- "$1" 2>/dev/null) || { print -u2 "fv: no directory matches '$1'"; return 1; }
  fi

  local -a find_cmd=(fd --type f --hidden
    --exclude .git --exclude node_modules --exclude .venv
    --exclude Library --exclude .cache --exclude .npm --exclude .cargo
    --exclude .pyenv --exclude .Trash --exclude .local/share --exclude .docker
    --exclude Music --exclude Movies)
  # $HOME is huge: also cap the depth
  [[ "${dir:A}" == "$HOME" ]] && find_cmd+=(--max-depth 4)

  file=$(cd "$dir" && "${find_cmd[@]}" | fzf --preview 'bat -n --color=always {}') || return

  nvim "$dir/$file"
}

# wtfork - worktree for a teammate's fork branch: wtfork REPO.FORK BRANCH
# fetches it from the fork (URL derived from `upstream`) into FORK/BRANCH and opens it with worktrunk
wtfork() {
  local u n
  u=$(git config remote.upstream.url) || return 1
  n="${1#*.}/$2"
  git fetch "${u%/*}/$1" "+${2}:refs/heads/${n}" || return 1
  # URL as remote lets a plain `git pull --rebase` update the branch from the fork
  git config "branch.${n}.remote" "${u%/*}/$1"
  git config "branch.${n}.merge" "refs/heads/${2}"
  wt switch "$n"
}
