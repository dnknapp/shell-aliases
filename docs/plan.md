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
