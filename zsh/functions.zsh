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

# wtbranch - worktree for any branch of this repo (local, origin or upstream): wtbranch BRANCH
# fetches only that branch if it isn't local yet, then opens it with worktrunk
wtbranch() {
  local b="$1" r
  [[ -z "$b" ]] && { print -u2 "usage: wtbranch BRANCH"; return 1; }
  if ! git show-ref --verify --quiet "refs/heads/$b"; then
    for r in origin upstream; do
      git ls-remote --exit-code --heads "$r" "$b" > /dev/null 2>&1 || continue
      git fetch "$r" "+refs/heads/${b}:refs/remotes/${r}/${b}" && git branch "$b" "${r}/${b}" || return 1
      # upstream only maps main in its refspec, so set tracking explicitly
      git config "branch.${b}.remote" "$r" && git config "branch.${b}.merge" "refs/heads/${b}"
      break
    done
    git show-ref --verify --quiet "refs/heads/$b" || { print -u2 "wtbranch: '$b' not found in origin or upstream"; return 1; }
  fi
  wt switch "$b"
}

# ado-setup-fork - bare-clone an Azure DevOps fork (origin), add the official repo as upstream and create the main worktree: ado-setup-fork REPO
ado-setup-fork() {
  local repo="$1"
  local base="git@ssh.dev.azure.com:v3/AmadeusBigDataPlatform/IaC"
  local fork_user="tobias.chavarria"
  [[ -z "$repo" ]] && { print -u2 "usage: ado-setup-fork REPO"; return 1; }
  [[ -e "$repo" ]] && { print -u2 "ado-setup-fork: '$repo' already exists"; return 1; }

  mkdir "$repo" && cd "$repo" || return 1
  git clone --bare --no-tags "$base/$repo.$fork_user" .bare || { cd .. && rmdir "$repo"; return 1; }
  echo "gitdir: ./.bare" > .git
  git config --local remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"
  git remote add --no-tags -t main upstream "$base/$repo"
  git config --local push.autoSetupRemote true && git config --local branch.autoSetupMerge simple
  git config --local user.name "Tobias Chavarria" && git config --local user.email "ptchavar@msp.amadeus.net"
  git fetch origin && git fetch upstream || return 1
  git worktree add main main && cd main
}
