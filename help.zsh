# List all aliases and functions with descriptions, grouped by topic.
# Parses # comments above each entry in *.zsh files (excluding this file).
# Add new topic files alongside git.zsh — they'll be picked up automatically.
function cmds() {
  local dir="$HOME/Sites/sandbox/shell-aliases"

  # Glob all *.zsh files in $dir, split into an array, then exclude help.zsh and picker.zsh
  local files=("${(@)${(f)$(ls "$dir"/*.zsh)}:#$dir/(help|picker).zsh}")

  # Pass 1: parse each .zsh file into tab-separated "section\tname\tdesc" lines
  #   - Usage: lines become the name column (e.g. "gnb <short-description>")
  #   - Entries without a Usage: line use the bare alias/function name
  # Pass 2: collect all rows, compute max name width, format into aligned columns
  awk '
    /^# --- .+ ---$/ {
      gsub(/^# --- | ---$/, "")
      section = $0; desc = ""; usage = ""; next
    }
    /^# / {
      line = substr($0, 3)
      if (line ~ /^Usage: /) {
        usage = substr(line, 8)
      } else if (line !~ /^Example:/ && desc == "") {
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
      display = (usage != "" ? usage : name)
      if (name != "") printf "%s\t%s\t%s\n", section, display, desc
      desc = ""; usage = ""; next
    }
    /^function [a-zA-Z_-]+\(\)/ {
      name = $0; sub(/^function /, "", name); sub(/\(\).*/, "", name)
      display = (usage != "" ? usage : name)
      if (name != "") printf "%s\t%s\t%s\n", section, display, desc
      desc = ""; usage = ""; next
    }
    /^[^#]/ { desc = ""; usage = "" }
  ' "${files[@]}" | awk -F'\t' '
    {
      secs[NR] = $1; names[NR] = $2; descs[NR] = $3
      if (length($2) > maxlen) maxlen = length($2)
    }
    END {
      fmt = "  %-" (maxlen + 2) "s %s\n"
      prev = ""
      for (i = 1; i <= NR; i++) {
        if (secs[i] != prev) {
          if (prev != "") printf "\n"
          printf "\033[1m%s\033[0m\n", secs[i]
          prev = secs[i]
        }
        printf fmt, names[i], descs[i]
      }
    }
  '
}
