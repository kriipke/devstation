# DevStation helper functions

devstation-root() {
  cd "$DEVSTATION_HOME"
}

devstation-edit() {
  "$DEVSTATION_NVIM" "$DEVSTATION_HOME"
}

devstation-logs() {
  cd "$DEVSTATION_HOME/state/logs"
}

devstation-reload-kitty() {
  kill -SIGUSR1 "$KITTY_PID"
}

devstation-session() {
  local session

  session="$(
    find "$DEVSTATION_HOME/kitty/sessions" \
      -maxdepth 1 \
      -type f \
      -name '*.conf' \
      | sort \
      | fzf
  )"

  [[ -n "$session" ]] || return 1

  "$DEVSTATION_KITTY" \
    --config "$DEVSTATION_HOME/kitty/kitty.conf" \
    --session "$session" \
    --single-instance \
    --instance-group devstation
}
