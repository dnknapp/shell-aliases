# List all aliases and functions with descriptions, grouped by topic.
# Parses # comments above each entry in *.zsh files (excluding this file).
# Add new topic files alongside git.zsh — they'll be picked up automatically.
function cmds() {
  local dir="$HOME/Sites/sandbox/shell-aliases"

  # Pass 1: parse each .zsh file into tab-separated "section\tname\tdesc" lines
  # Pass 2: format into columnar output grouped by section
  awk '
    /^# --- .+ ---$/ {
      gsub(/^# --- | ---$/, "")
      section = $0; desc = ""; next
    }
    /^# / {
      line = substr($0, 3)
      if (line !~ /^(Usage|Example):/ && desc == "") {
        if (section == "" && line ~ /^[A-Z]/) {
          section = line
        } else {
          desc = line
        }
      }
      next
    }
    /^alias [^=]+=/ {
      name = $0; sub(/^alias /, "", name); sub(/=.*/, "", name)
      if (name != "") printf "%s\t%s\t%s\n", section, name, desc
      desc = ""; next
    }
    /^function [a-zA-Z_-]+\(\)/ {
      name = $0; sub(/^function /, "", name); sub(/\(\).*/, "", name)
      if (name != "") printf "%s\t%s\t%s\n", section, name, desc
      desc = ""; next
    }
    /^[^#]/ { desc = "" }
  ' "${(@)${(f)$(ls "$dir"/*.zsh)}:#$dir/help.zsh}" | awk -F'\t' '
    {
      if ($1 != prev) {
        if (prev != "") printf "\n"
        printf "\033[1m%s\033[0m\n", $1
        prev = $1
      }
      printf "  %-16s %s\n", $2, $3
    }
  '
}
