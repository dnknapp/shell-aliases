# Plan: Shell Aliases Command Reference

## Context

All current aliases and functions live inline in `~/.zshrc`. The goal is to move them to version-controlled files in `~/Sites/sandbox/shell-aliases/`, and add a command (`cmds`) that lists every alias and function with a short description parsed from the existing `#` comments, displayed in columns grouped by topic.

---

## File Structure

```
~/Sites/sandbox/shell-aliases/
  git.zsh     # All git aliases + functions (migrated from .zshrc)
  help.zsh    # The `cmds` listing function
  docs/
    plan.md   # This file
```

`.zshrc` will be modified to:
1. Remove the inline git helpers block
2. Source the two new files

---

## Step 1 — Create `git.zsh`

Migrate all functions and aliases from `.zshrc` verbatim, preserving the existing comment structure exactly. The `# --- Topic ---` section separators are the source of truth for grouping in `cmds`.

---

## Step 2 — Create `help.zsh`

A `cmds` function that parses `git.zsh` (and any future `*.zsh` files added to the project) and prints a columnar listing grouped by topic.

**Parsing rules:**
- `# --- Topic ---` → section header
- `# Git Helpers` style top-level comment → section header for the functions block
- `#` lines above an alias/function → candidate description (first non-Usage/non-Example line wins)
- Blank line or non-comment line resets the collected description

**Output format:**
```
Git Helpers
  nb           Create a new branch from dev
  co           Check out an existing local branch
  ...

Status & Diff
  gs           Short status (cleaner than git status)
  gd           Diff of staged changes — review before committing
  ...
```

---

## Step 3 — Modify `~/.zshrc`

Remove the `# Git Helpers` block and all inline aliases/functions. Replace with:
```zsh
# Shell aliases
ALIASES_DIR="$HOME/Sites/sandbox/shell-aliases"
source "$ALIASES_DIR/git.zsh"
source "$ALIASES_DIR/help.zsh"
```

---

## Notes

- **Command name**: `cmds` (`help` is a zsh built-in)
- **Adding future topics**: Create a new `<topic>.zsh` file — `cmds` globs `*.zsh` automatically (excluding `help.zsh`)
- **Comment convention to maintain**: Keep `# --- Section ---` headers and `#` description comments above each alias/function for `cmds` to parse correctly

---

## Verification

1. Open a new terminal (or `source ~/.zshrc`)
2. Run `cmds` — should print all sections with names and descriptions
3. Confirm existing aliases still work: `gs`, `nb`, `prl`, etc.
4. Confirm `cmds` itself does not appear in the listing

---

## Option 1 — Inline usage signature in `cmds` output

The parser in `help.zsh` currently skips `Usage:` lines. Instead, extract the usage signature and display it inline as the command name, so the listing shows the full call signature rather than just the alias.

**Changes to `help.zsh`:**
- In the awk parser, capture the `Usage:` line for each entry
- Use the usage signature (e.g. `gnb <short-description>`) as the name column instead of the bare alias

**Output:**
```
Branching
  gnb <short-description>   Create a new branch
  gco <branch-name>         Check out an existing local branch
```

For aliases with no `Usage:` line (no arguments), display the bare alias name as before. No new files needed — change is self-contained to `help.zsh`.

---

## Option 4 — fzf alias picker (keybinding)

A ZSH widget bound to a key that opens a fuzzy-searchable list of all aliases, and pastes the selected one into the prompt buffer.

**New file: `picker.zsh`**

Contains:
1. `_alias_picker` — a ZSH widget that pipes `cmds` output into `fzf`, extracts the alias name from the selected line, and appends it to `$LBUFFER`
2. `zle -N _alias_picker` to register the widget
3. `bindkey '^G'` to bind it to `Ctrl+G`
4. A `--preview` command passed to fzf that shows the `Usage:` and `Example:` for the selected alias (parsed from the source `.zsh` files)

**Changes to `.zshrc`:**
- Add `source "$ALIASES_DIR/picker.zsh"` alongside the existing source lines

**Dependency:** `fzf` must be installed (`brew install fzf`). The widget should check for fzf and print a friendly error if missing.
