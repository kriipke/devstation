setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt INTERACTIVE_COMMENTS
setopt PROMPT_SUBST

HISTFILE="$DEVSTATION_HOME/state/zsh_history"
HISTSIZE=50000
SAVEHIST=50000

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh 2>/dev/null)
fi

for file in "$ZDOTDIR"/aliases/*.zsh; do
  [[ -f "$file" ]] && source "$file"
done

for file in "$ZDOTDIR"/functions/*.zsh; do
  [[ -f "$file" ]] && source "$file"
done
