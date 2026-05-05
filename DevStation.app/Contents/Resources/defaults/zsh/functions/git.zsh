# Git helper functions

gdiff() {
  git diff --no-index "$@" | bat --language=diff
}

gbranch() {
  git branch --format='%(refname:short)' | fzf --preview 'git log --oneline --graph --decorate {}' | xargs git checkout 2>/dev/null
}

gcommit() {
  git add -A && git commit -v "$@"
}

gpr() {
  gh pr create --web "$@"
}
