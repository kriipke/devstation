# Project navigation functions

p() {
  local dir
  dir="$(zoxide query -i)"
  [[ -n "$dir" ]] || return
  cd "$dir"
  nvim .
}

workspace() {
  local dir="${1:-$PWD}"

  "$DEVSTATION_KITTY" \
    --config "$DEVSTATION_HOME/kitty/kitty.conf" \
    --single-instance \
    --instance-group devstation \
    --directory "$dir" \
    --session "$DEVSTATION_HOME/kitty/sessions/app-dev.conf"
}

devshell() {
  echo "Repo: $(basename "$PWD")"
  echo "Branch: $(git branch --show-current 2>/dev/null || true)"
  echo
  command -v mise >/dev/null 2>&1 && mise ls || true
  command -v direnv >/dev/null 2>&1 && direnv status || true
}

kwhere() {
  echo "Context: $(kubectl config current-context)"
  echo
  kubectl get ns
}

gitu() {
  lazygit
}
