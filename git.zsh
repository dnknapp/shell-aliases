# Git Helpers

# --- Branching ---

# List branches sorted by most recently used
alias gb="git branch --sort=-committerdate"

# List remote branches sorted by most recently used
alias gbr="git fetch --prune && git branch -r --sort=-committerdate"

# Create a new branch
# Usage: gnb <short-description>
# Example: gnb style-switcher-modal
function gnb() {
  git checkout -b "$1" && git status -sb
}

# Check out an existing local branch — opens fzf picker if no argument given
# Usage: gco <branch-name>
# Example: gco issue-89-style-switcher-modal
function gco() {
  local branch="${1:-$(_pick_branch)}"
  [[ -z "$branch" ]] && return
  git checkout "$branch" && git status -sb
}

# Check out a remote branch that doesn't exist locally
# - Creates a local tracking branch from the remote
# Usage: gcor <branch-name>
# Example: gcor issue-89-style-switcher-modal
function gcor() {
  git checkout --track "origin/$1" && git status -sb
}

# Delete a local branch after it's been merged — opens fzf picker if no argument given
# Usage: gbd <branch-name>
# Example: gbd issue-89-style-switcher-modal
function gbd() {
  local branch="${1:-$(_pick_branch)}"
  [[ -z "$branch" ]] && return
  git branch -d "$branch"
}


# --- Committing ---

# Stage all changes and commit with a message
# - Uses git add -A, so stages everything not in .gitignore
# - Use git add -p instead if you want to stage changes selectively by hunk
# Usage: gc "<message>"
# Example: gc "feat: add style switcher modal"
function gc() {
  git add -A && git commit -m "$1"
}

# Undo the last commit, keeping changes staged (destructive — rewrites history)
# - Safe on unpushed commits; avoid on pushed branches
alias gundo="git reset HEAD~1 --soft"

# Unstage all staged changes
alias gun="git restore --staged ."


# --- Pulling, Merging & Sync ---

# Pull the current branch
alias gpl="git pull"

# Switch to dev and pull latest
function gdev() {
  git checkout dev && git pull && git status -sb
}

# Merge a branch into the current branch — opens fzf picker if no argument given
# Usage: gm <branch-name>
# Example: gm feature/my-branch
function gm() {
  local branch="${1:-$(_pick_branch)}"
  [[ -z "$branch" ]] && return
  git merge "$branch"
}

# Merge dev into current branch (to stay in sync mid-feature)
alias gmd="git merge dev"

# Merge main into current branch
alias gmm="git merge main"

# Sync current branch: rebase on remote changes, then push
# Safe on shared branches — only rebases local unpushed commits
alias gsync="git pull --rebase && git push"

# Push current branch and set upstream in one step
# Works on any branch without typing the branch name
alias gpu="git push -u origin HEAD"

# Prune stale remote-tracking branches
alias gfp="git fetch --prune"


# --- Stash ---

# Save uncommitted changes to the stash
alias gst="git stash"

# Restore the most recently stashed changes
alias gstp="git stash pop"


# --- Status & Diff ---

# Short status (cleaner than git status)
# Example output: M src/App.jsx, ?? newfile.js
alias gs="git status -s"

# Diff of staged changes — review before committing
alias gd="git diff --staged"

# Diff of unstaged changes
alias gdiff="git diff"


# --- GitHub Issues ---

# List the open issues
alias ghil="gh issue list"

# View an issue in terminal
# Usage: ghiv <issue-#>
# Example: ghiv 89
alias ghiv="gh issue view"

# View an issue with comments
# Usage: ghivc <issue-#>
# Example: ghivc 89
function ghivc() {
  gh issue view "$1" --comments
}

# Post a comment on an issue
# Usage: ghipc <issue-#> <comment>
# Example: ghipc 89 "This is a comment"
function ghipc() {
  gh issue comment "$1" --body "$2"
}

# Create a new branch from dev w/ issue, start tracking it
# - Switches to dev, pulls latest,
# - creates branch with correct naming format
# - pushes so that the issue moves into the github dev column
# Usage: gnbi <issue-#> <name>
# Example: gnbi 89 style-switcher-modal
function gnbi() {
  git checkout dev && git pull && git checkout -b "issue-$1-$2" && gpu && git status -sb
}


# --- GitHub Pull Requests ---

# List open PRs
alias ghprl="gh pr list"

# Show PR status for current branch
alias ghprs="gh pr status"

# Open current branch's PR in browser
alias ghprw="gh pr view --web"

# Approve the current branch's PR
alias ghpra="gh pr review --approve"

# Open a feature → dev PR
# - Encodes the sub-issue 'closes' syntax required to move issue to Code Review
# Usage: ghprc-feat <issue-#> "<feature>"
# Example: ghprc-feat 89 "Add style switcher modal"
function ghprc-feat() {
  gh pr create --base dev --title "$2" --body "closes #$1"
}

# Open a dev → main release PR
# - Encodes the parent 'closes-all' syntax required to move all issues to Staged
# Usage: ghprc-rel <parent-#> "<release>"
# Example: ghprc-rel 84 "Style switcher"
function ghprc-rel() {
  gh pr create --base main --head dev --title "Release: $2" --body "closes-all #$1"
}


# --- Branch Picker ---

# fzf branch picker — used by gco, gbd, gm when called with no argument
function _pick_branch() {
  git branch --sort=-committerdate | sed 's/^[* ]*//' \
    | fzf --height=40% --layout=reverse
}


# --- History ---

# Compact visual log, last 20 commits
alias gl="git log --oneline --graph --decorate -20"

# Full log across all branches
alias gll="git log --oneline --graph --decorate --all"


# --- Completions ---

# Complete local branch names, sorted by most recently used
function _complete_branches() {
  local -a matches
  matches=(${(f)"$(git branch --sort=-committerdate 2>/dev/null | sed 's/^[* ]*//')"})
  compadd -l -d matches -- $matches
}

# Complete remote branch names (strips origin/ prefix), sorted by most recently used
function _complete_remote_branches() {
  local -a matches
  matches=(${(f)"$(git branch -r --sort=-committerdate 2>/dev/null | sed 's|^[* ]*origin/||;/HEAD/d')"})
  compadd -l -d matches -- $matches
}

compdef _complete_branches        gco gbd gm
compdef _complete_remote_branches gcor
