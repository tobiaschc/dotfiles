# cdf - cd to selected directory
cdf() {
  local dir
  dir=$(find ${1:-.} -path '*/\.*' -prune \
                  -o -type d -print 2> /dev/null | fzf +m) &&
  cd "$dir"
}

# fh - search in your command history and execute selected command
fh() {
  local cmd
  cmd=$(
    ([ -n "$ZSH_NAME" ] && fc -l 1 || history) |
      fzf +s --tac |
      sed 's/ *[0-9]* *//'
  ) || return

  print -z -- "$cmd"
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
