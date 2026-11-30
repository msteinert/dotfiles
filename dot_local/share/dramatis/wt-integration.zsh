# Themed agent identities for worktrunk (wt), via dramatis.
#
# Source from ~/.zshrc:
#   source ~/.local/share/dramatis/wt-integration.zsh
#
# The idea: a name is a *slot*, not a description. Worktrees drift across
# purposes, so the identity stays put while the work churns through it.
# Ordered picking (-o) means you grow a familiar recurring cast rather than
# meeting a new stranger every time.
#
# Per-repo themes: set once with `wtt <theme>`, stored in the repo's git config
# so it sticks. Falls back to $WT_NAME_THEME, then "moons".
: "${WT_NAME_THEME:=moons}"
_dramatis=${commands[dramatis]:-~/.local/bin/dramatis}

# wtt [theme] -- show or set this repo's theme (git config wt.nametheme)
wtt() {
  if [[ -n ${1:-} ]]; then
    git config wt.nametheme "$1" && print -r -- "theme for $(basename $(git rev-parse --show-toplevel)): $1"
  else
    git config wt.nametheme 2>/dev/null || print -r -- "$WT_NAME_THEME (default)"
  fi
}

# Resolve theme: explicit arg > repo config > env > default
_wt_theme() {
  print -r -- "${1:-$(git config wt.nametheme 2>/dev/null || print -r -- "$WT_NAME_THEME")}"
}

# wtn [theme] -- next unused name for this repo (stable until claimed)
wtn() { "$_dramatis" -ouw "$(_wt_theme "${1:-}")"; }

# wtr [theme] -- roster: which names are in play here, and what's next
wtr() {
  local theme root
  theme=$(_wt_theme "${1:-}")
  root=$(git rev-parse --show-toplevel 2>/dev/null)
  print -r -- "in use:"
  git worktree list --porcelain 2>/dev/null |
    awk -v skip="$root" '/^worktree /{sub(/^worktree /,""); if ($0 != skip) {n=split($0,p,"/"); print "  " p[n]}}'
  print -r -- "next up ($theme):"
  "$_dramatis" -ouw -n 3 "$theme" | sed 's/^/  /'
}

# wtc [theme] -- create a worktree+branch under the next name, and cd there
# The name must be resolved before wt runs, so this is a function, not a wt alias.
wtc() {
  local name
  name=$(wtn "$@") || return
  print -r -- "→ $name"
  wt switch --create "$name"
}

# wts [theme] -- same, but also open a tmux session named <repo>/<name>
# Matches the session naming pattern <repo>/<name>. '/' is deliberate: ':' and '.'
# break `tmux switch-client -t`, since tmux parses targets as session:window.pane.
wts() {
  local name repo
  name=$(wtn "$@") || return
  repo=$(basename "$(git rev-parse --show-toplevel)") || return
  print -r -- "→ $repo/$name"
  wt switch --create "$name" --no-cd \
    -x tmux -- new-session -A -s "$repo/$name" -c '{{ worktree_path }}'
}
