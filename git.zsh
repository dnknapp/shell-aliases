# Git Helpers

# --- Common Git ---

# List branches sorted by most recently used
alias gb="git branch --sort=-committerdate"

# List remote branches sorted by most recently used
alias gbr="git fetch --prune && git branch -r --sort=-committerdate"

# Create a new branch
# Usage: gnb <short-description>
# Example: gnb style-switcher-modal
function gnb() {
  git checkout -b "$1"
}

# Check out an existing local branch
# Usage: gco issue-89-style-switcher-modal
function gco() {
  git checkout "$1"
}

# Check out a remote branch that doesn't exist locally
# - Creates a local tracking branch from the remote
# Usage: gcor issue-89-style-switcher-modal
function gcor() {
  git checkout --track "origin/$1"
}

# Stage all changes and commit with a message
# - Uses git add -A, so stages everything not in .gitignore
# - Use git add -p instead if you want to stage changes selectively by hunk
# Usage: gc "<message>"
# Example: gc "feat: add style switcher modal"
function gc() {
  git add -A && git commit -m "$1"
}

# Delete a local branch after it's been merged
# Usage: gbd <branch-name>
# Example: gbd issue-89-style-switcher-modal
function gbd() {
  git branch -d "$1"
}

# Switch to dev and pull latest
alias gdev="git checkout dev && git pull"


# --- Pulling & Merging ---

# Merge dev into current branch (to stay in sync mid-feature)
alias gmd="git merge dev"

# Remove remote-tracking references for branches that no longer exist on the remote.
alias gfp="git fetch --prune"

# --- Pushing ---

# Push current branch and set upstream in one step
# Works on any branch without typing the branch name
alias gpu="git push -u origin HEAD"



# --- Status & Diff ---

# Short status (cleaner than git status)
# Example output: M src/App.jsx, ?? newfile.js
alias gs="git status -s"

# Diff of staged changes — review before committing
alias gd="git diff --staged"

# --- GitHub Issues ---

# List the open issues
alias ghil="gh issue list"

# View an issue in terminal
# Usage: ghiv <issue-number>
# Example: ghiv 89
alias ghiv="gh issue view"

# View an issue with comments
# Usage: ghivc <issue-number> 
# Example: ghivc 89
function ghivc() {
  gh issue view "$1" --comments
}

# Post a comment on an issue
# Usage: ghipc <issue-number> <comment>
# Example: ghipc 89 "This is a comment"
function ghipc() {
  gh issue comment "$1" --body "$2"
}

# Create a new branch from dev w/ issue, start tracking it
# - Switches to dev, pulls latest,
# - creates branch with correct naming format
# - pushes so that the issue moves into the github dev column
# Usage: gnbi <issue-number> <short-description>
# Example: gnbi 89 style-switcher-modal
function gnbi() {
  git checkout dev && git pull && git checkout -b "issue-$1-$2" && gpu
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
# Usage: ghprc-feature <issue-number> "<title>"
# Example: ghprc-feature 89 "Add style switcher modal"
function ghprc-feature() {
  gh pr create --base dev --title "$2" --body "closes #$1"
}

# Open a dev → main release PR
# - Encodes the parent 'closes-all' syntax required to move all issues to Staged
# Usage: ghprc-release <parent-issue-number> "<feature-name>"
# Example: ghprc-release 84 "Style switcher"
function ghprc-release() {
  gh pr create --base main --head dev --title "Release: $2" --body "closes-all #$1"
}



# --- History ---

# Compact visual log, last 20 commits
alias gl="git log --oneline --graph --decorate -20"

# Full log across all branches
alias gll="git log --oneline --graph --decorate --all"


