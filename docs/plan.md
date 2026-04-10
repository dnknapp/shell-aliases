# Plan: Shell Aliases Command Reference

## Context

All git aliases and functions live in `git.zsh`, sourced from `~/.zshrc`. A `cmds` command (in `help.zsh`) lists every alias and function with a short description, grouped by topic. The current branch adds two enhancements: usage signatures in the `cmds` output, and an fzf-powered alias picker widget.

---

## File Structure

```
~/Sites/sandbox/shell-aliases/
  git.zsh       # All git aliases + functions
  help.zsh      # The `cmds` listing function
  picker.zsh    # fzf alias picker widget (to be created)
  docs/
    plan.md     # This file
```

`~/.zshrc` sources all three files:
```zsh
ALIASES_DIR="$HOME/Sites/sandbox/shell-aliases"
source "$ALIASES_DIR/git.zsh"
source "$ALIASES_DIR/help.zsh"
source "$ALIASES_DIR/picker.zsh"   # add after picker.zsh is created
```

---

## Completed

- [x] `git.zsh` — all aliases and functions migrated from `.zshrc`
- [x] `help.zsh` — `cmds` function parses and displays grouped output
- [x] `.zshrc` — sources `git.zsh` and `help.zsh`

---

## Comment conventions in `git.zsh`

These are the source of truth for `cmds` parsing:

```zsh
# --- Section Name ---     ← section header

# Short description        ← first non-Usage/non-Example comment line above an entry
# Usage: alias <arg>       ← usage signature (optional; for entries that take arguments)
# Example: alias foo       ← ignored by parser
alias name="..."

# Short description
# Usage: fn <arg>
function fn() { ... }
```

Rules:
- Aliases with no arguments omit the `Usage:` line — `cmds` shows the bare alias name
- Aliases with arguments include a `Usage:` line — `cmds` shows the full signature
- Blank lines or non-comment lines reset the accumulated description

---

## Step 4 — Usage signatures in `cmds` output (Option 1)

**Goal:** When a `Usage:` comment exists above an entry, display the full usage signature as the name column instead of the bare alias/function name.

**Target output:**
```
Branching
  gnb <short-description>   Create a new branch
  gb                        List branches sorted by most recently used
  gco <branch-name>         Check out an existing local branch
```

**Changes to `help.zsh` — Pass 1 awk block:**

1. Add a `usage` variable (initialized to `""`) alongside `desc`.
2. When the parser hits a `# Usage: …` line, capture everything after `"Usage: "` into `usage`.
3. When emitting an alias or function line, use `(usage != "" ? usage : name)` as the name field in the tab-separated output.
4. Reset `usage` alongside `desc` when a blank/non-comment line is hit or after emitting an entry.

The second awk pass (formatting) needs no changes — it already left-pads the first column with `%-16s`, but after Option 1 the name field will be longer (e.g., `gnb <short-description>`). Widen the format string if needed once real output is seen.

**No other files change.**

---

## Step 5 — fzf alias picker widget (Option 4)

**Goal:** A ZSH widget bound to `Ctrl+G` that opens a fuzzy-searchable list of all aliases and pastes the selected command name into the prompt buffer.

**New file: `picker.zsh`**

```zsh
function _alias_picker() {
  if ! command -v fzf &>/dev/null; then
    zle -M "alias picker: fzf not found (brew install fzf)"
    return 1
  fi

  local selected
  selected=$(cmds | fzf --ansi --no-sort --height=40%)
  [[ -z "$selected" ]] && return

  # Extract the command name: first whitespace-delimited word on the line
  # Works whether the name column is a bare alias (gs) or a usage signature (gnb <arg>)
  local cmd
  cmd=$(echo "$selected" | awk '{print $1}')

  LBUFFER+="$cmd"
  zle reset-prompt
}

zle -N _alias_picker
bindkey '^G' _alias_picker
```

**Key design decisions:**
- `fzf --ansi` preserves the bold section headers from `cmds` output.
- The first word of the selected line is always the bare alias/function name — even after Step 4, where the name column may be `gnb <short-description>`, `$1` correctly extracts `gnb`.
- `LBUFFER+=` appends at the cursor position rather than replacing the buffer.
- `zle reset-prompt` redraws the prompt after insertion.

**After creating `picker.zsh`**, add to `~/.zshrc`:
```zsh
source "$ALIASES_DIR/picker.zsh"
```

**Dependency:** `fzf` must be installed. Check with `which fzf`; install via `brew install fzf` if missing.

---

## Verification

After completing Steps 4 and 5:

1. `source ~/.zshrc` (or open a new terminal)
2. Run `cmds` — entries with `Usage:` lines should show the full signature in the name column; entries without should show the bare alias
3. Press `Ctrl+G` — fzf list should open; selecting an entry pastes the command name at the cursor
4. Confirm existing aliases still work: `gs`, `gnb`, `gco`, etc.
5. Confirm `cmds` and `_alias_picker` do not appear in the `cmds` listing
