# Git Helpers

# Create a new branch from dev
# - Switches to dev, pulls latest,
# - creates branch with correct naming format
# - pushes so that the issue moves into the github dev column
# Usage: nb <issue-number> <short-description>
# Example: nb 89 style-switcher-modal
function nb() {
  git checkout dev && git pull && git checkout -b "issue-$1-$2" && gpu
}

# Check out an existing local branch
# Usage: co issue-89-style-switcher-modal
function co() {
  git checkout "$1"
}

# Check out a remote branch that doesn't exist locally
# - Creates a local tracking branch from the remote
# Usage: cor issue-89-style-switcher-modal
function cor() {
  git checkout --track "origin/$1"
}

# Open a feature → dev PR
# - Encodes the sub-issue 'closes' syntax required to move issue to Code Review
# Usage: pr-feature <issue-number> "<title>"
# Example: pr-feature 89 "Add style switcher modal"
function pr-feature() {
  gh pr create --base dev --title "$2" --body "closes #$1"
}

# Open a dev → main release PR
# - Encodes the parent 'closes-all' syntax required to move all issues to Staged
# Usage: pr-release <parent-issue-number> "<feature-name>"
# Example: pr-release 84 "Style switcher"
function pr-release() {
  gh pr create --base main --head dev --title "Release: $2" --body "closes-all #$1"
}

# Delete a local branch after it's been merged
# Usage: gbd <branch-name>
# Example: gbd issue-89-style-switcher-modal
function gbd() {
  git branch -d "$1"
}

# Stage all changes and commit with a message
# - Uses git add -A, so stages everything not in .gitignore
# - Use git add -p instead if you want to stage changes selectively by hunk
# Usage: gc "<message>"
# Example: gc "feat: add style switcher modal"
function gc() {
  git add -A && git commit -m "$1"
}

# --- Status & Diff ---

# Short status (cleaner than git status)
# Example output: M src/App.jsx, ?? newfile.js
alias gs="git status -s"

# Diff of staged changes — review before committing
alias gd="git diff --staged"


# --- Branching & Navigation ---

# List branches sorted by most recently used
alias gb="git branch --sort=-committerdate"

# Switch to dev and pull latest
alias gdev="git checkout dev && git pull"


# --- Pushing ---

# Push current branch and set upstream in one step
# Works on any branch without typing the branch name
alias gpu="git push -u origin HEAD"


# --- Pulling & Merging ---

# Merge dev into current branch (to stay in sync mid-feature)
alias gmd="git merge dev"

# Remove remote-tracking references for branches that no longer exist on the remote.
alias gfp="git fetch --prune"


# --- History ---

# Compact visual log, last 20 commits
alias gl="git log --oneline --graph --decorate -20"

# Full log across all branches
alias gll="git log --oneline --graph --decorate --all"


# --- GitHub CLI ---

# List the open issues
alias gil="gh issue list"

# List open PRs
alias prl="gh pr list"

# Show PR status for current branch
alias prs="gh pr status"

# Open current branch's PR in browser
alias prw="gh pr view --web"

# Approve the current branch's PR
alias pra="gh pr review --approve"

# View an issue without leaving terminal
# Usage: issue 89
alias issue="gh issue view"
