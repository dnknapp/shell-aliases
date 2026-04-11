# shell-aliases

A collection of zsh git aliases and helpers, with a built-in command reference and fuzzy picker.

## Install

1. Clone this repo somewhere (e.g. `~/Sites/sandbox/shell-aliases`)
2. Add these lines to your `~/.zshrc`:

```zsh
ALIASES_DIR="$HOME/Sites/sandbox/shell-aliases"
source "$ALIASES_DIR/git.zsh"
source "$ALIASES_DIR/help.zsh"
source "$ALIASES_DIR/picker.zsh"
```

3. Reload your shell: `source ~/.zshrc`

The picker requires [fzf](https://github.com/junegunn/fzf): `brew install fzf`

## Usage

**`cmds`** — print all aliases grouped by topic with descriptions.

**`ctrl-option-m`** — open a fuzzy picker over all aliases and insert the selected command at the cursor.

**`gco`**, **`gbd`**, **`gm`** — checkout, delete, or merge a branch.

- Omit the branch name and press Enter to open a fuzzy branch picker (requires fzf).
- Tab completion lists branches sorted by most recently used.

## Adding aliases

Add a new `.zsh` file alongside `git.zsh`. Use `# --- Section ---` headers and `# comment` lines above each alias or function to document them — `cmds` will pick them up automatically.
