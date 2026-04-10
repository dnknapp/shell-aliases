function _alias_picker() {
  if ! command -v fzf &>/dev/null; then
    zle -M "alias picker: fzf not found (brew install fzf)"
    return 1
  fi

  local selected
  selected=$(cmds | fzf --ansi --exact --no-sort --height=40% --layout=reverse)
  [[ -z "$selected" ]] && return

  # Extract the command name: first whitespace-delimited word on the line.
  # Works whether the name column is a bare alias (gs) or a usage signature (gnb <arg>).
  local cmd
  cmd=$(echo "$selected" | awk '{print $1}')

  LBUFFER+="$cmd"
  zle reset-prompt
}

zle -N _alias_picker
bindkey '^[[109;7u' _alias_picker # ctrl-option-m
