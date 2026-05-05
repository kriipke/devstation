#!/bin/zsh
set -euo pipefail

APP_CONTENTS="$(cd "$(dirname "$0")/.." && pwd)"
APP_RESOURCES="$APP_CONTENTS/Resources"

APP_NAME="DevStation"
SUPPORT_DIR="$HOME/Library/Application Support/$APP_NAME"
DEFAULTS_DIR="$APP_RESOURCES/defaults"

KITTY_BIN="$APP_RESOURCES/kitty.app/Contents/MacOS/kitty"
NVIM_BIN="$APP_RESOURCES/nvim/bin/nvim"

mkdir -p "$SUPPORT_DIR"

export DEVSTATION_HOME="$SUPPORT_DIR"
export DEVSTATION_APP_CONTENTS="$APP_CONTENTS"
export DEVSTATION_RESOURCES="$APP_RESOURCES"
export DEVSTATION_KITTY="$KITTY_BIN"
export DEVSTATION_NVIM="$NVIM_BIN"

install_default_dir() {
  local name="$1"
  local src="$DEFAULTS_DIR/$name"
  local dst="$SUPPORT_DIR/$name"

  if [[ -d "$src" && ! -e "$dst" ]]; then
    cp -R "$src" "$dst"
  fi
}

install_default_dir "kitty"
install_default_dir "nvim"
install_default_dir "zsh"
install_default_dir "themes"
install_default_dir "bin"

mkdir -p "$SUPPORT_DIR/state/logs"
mkdir -p "$SUPPORT_DIR/state/health"
mkdir -p "$SUPPORT_DIR/cache"
mkdir -p "$SUPPORT_DIR/env"

CURRENT_VERSION="1"
INSTALLED_VERSION="$(cat "$SUPPORT_DIR/config-version" 2>/dev/null || echo 0)"

if [[ "$INSTALLED_VERSION" -lt "$CURRENT_VERSION" ]]; then
  if [[ -x "$APP_RESOURCES/scripts/migrate-config" ]]; then
    "$APP_RESOURCES/scripts/migrate-config" "$INSTALLED_VERSION" "$CURRENT_VERSION"
  fi
  echo "$CURRENT_VERSION" > "$SUPPORT_DIR/config-version"
fi

export XDG_CONFIG_HOME="$SUPPORT_DIR/xdg/config"
export XDG_DATA_HOME="$SUPPORT_DIR/xdg/data"
export XDG_CACHE_HOME="$SUPPORT_DIR/xdg/cache"
export XDG_STATE_HOME="$SUPPORT_DIR/xdg/state"

mkdir -p "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME"

export SHELL="/bin/zsh"
export ZDOTDIR="$SUPPORT_DIR/zsh"

export NVIM_APPNAME="devstation-nvim"
mkdir -p "$XDG_CONFIG_HOME/$NVIM_APPNAME"
ln -sfn "$SUPPORT_DIR/nvim" "$XDG_CONFIG_HOME/$NVIM_APPNAME"

export EDITOR="$NVIM_BIN"
export VISUAL="$NVIM_BIN"
export GIT_EDITOR="$NVIM_BIN"
export MANPAGER="$NVIM_BIN +Man!"

export TERM="xterm-kitty"
export COLORTERM="truecolor"

export PATH="$SUPPORT_DIR/bin:$APP_RESOURCES/nvim/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

if [[ -f "$SUPPORT_DIR/env/local.env" ]]; then
  source "$SUPPORT_DIR/env/local.env"
fi

TARGET_DIR="$HOME"

if [[ $# -gt 0 ]]; then
  arg="$1"
  if [[ -d "$arg" ]]; then
    TARGET_DIR="$arg"
    shift
  elif [[ -f "$arg" ]]; then
    TARGET_DIR="$(dirname "$arg")"
    NVIM_FILE="$arg"
    shift
    exec "$KITTY_BIN" \
      --config "$SUPPORT_DIR/kitty/kitty.conf" \
      --session "$SUPPORT_DIR/kitty/sessions/default.conf" \
      --single-instance \
      --instance-group devstation \
      --directory "$TARGET_DIR" \
      --title "DevStation" \
      nvim "$NVIM_FILE" "$@"
  fi
fi

exec "$KITTY_BIN" \
  --config "$SUPPORT_DIR/kitty/kitty.conf" \
  --session "$SUPPORT_DIR/kitty/sessions/default.conf" \
  --single-instance \
  --instance-group devstation \
  --directory "$TARGET_DIR" \
  --title "DevStation"
