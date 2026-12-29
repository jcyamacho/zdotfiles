# git utils (bulk pull and hook scaffolding): https://git-scm.com/docs

git-config() {
  edit "$HOME/.gitconfig"
}

git-pull-all() {
  setopt localoptions pipefail

  local base_dir="${1:-$PWD}"

  # If current dir is a git repo, just pull it
  if command git -C "$base_dir" rev-parse --git-dir &>/dev/null; then
    command git -C "$base_dir" pull --ff-only
    return
  fi

  if [[ ! -d "$base_dir" ]]; then
    error "Directory not found: $base_dir"
    return 1
  fi

  info "Pulling all repos in: $base_dir"
  builtin print ""

  local result=0
  local dir

  for dir in "$base_dir"/*(N/); do
    command git -C "$dir" rev-parse --git-dir &>/dev/null || continue

    builtin print -r -- "${fg[cyan]}->$reset_color ${dir:t}"

    command git -C "$dir" pull --ff-only 2>&1 | command sed 's/^/  /' || result=1

    builtin print ""
  done

  if (( result == 0 )); then
    info "Done."
  else
    warn "Completed with errors."
  fi

  return $result
}

git-hook() {
  local hook_name="${1:?Usage: git-hook <hook-name>}"

  # --git-path resolves core.hooksPath (husky, lefthook, etc.) against the
  # repository root and falls back to the common hooks dir in linked worktrees.
  local hooks_dir
  hooks_dir="$(command git rev-parse --path-format=absolute --git-path hooks)" || return
  local hook_file="$hooks_dir/$hook_name"

  if [[ ! -f "$hook_file" ]]; then
    command mkdir -p -- "$hooks_dir" || return
    if [[ -f "$hook_file.sample" ]]; then
      command cp -- "$hook_file.sample" "$hook_file" || return
      info "Created $hook_file (from sample)"
    else
      builtin print -r -- '#!/bin/sh' > "$hook_file" || return
      info "Created $hook_file"
    fi
  fi

  # Git skips hooks that are not executable, including existing ones.
  [[ -x "$hook_file" ]] || command chmod +x "$hook_file" || return

  edit "$hook_file"
}

# Commits the staged changes with a message that "$@" writes.
# The command gets the instruction as its last argument and the changes on
# stdin, and must print only the message.
_git_commit_with_generated_message() {
  local stat
  stat="$(command git diff --cached --stat)" || return
  [[ -n "$stat" ]] || { error "Nothing staged to commit."; return 1; }

  # Lockfiles are noise and .env files may hold secrets, so the model sees
  # only their names in the stat. Pathspecs are relative to the current
  # directory, but the commit takes the whole index, so these start at the root.
  local diff
  diff="$(command git diff --cached -- :/ \
    ':(top,exclude,glob)**/.env' ':(top,exclude,glob)**/.env.*' \
    ':(top,exclude,glob)**/*.lock' ':(top,exclude,glob)**/*.lockb' \
    ':(top,exclude,glob)**/package-lock.json' ':(top,exclude,glob)**/pnpm-lock.yaml' \
    ':(top,exclude,glob)**/go.sum')" || return

  # A repository without commits has no log.
  local recent_commits
  recent_commits="$(command git log --format=%s -n 10 2>/dev/null)"

  local changes="<diffstat>
$stat
</diffstat>

<diff>
$diff
</diff>

<recent_commits>
$recent_commits
</recent_commits>"

  local instruction="Write a commit message for the staged changes in the diffstat and diff.

<format>
- Use Conventional Commits 1.0.0: <type>(<scope>): <summary>
- Allowed types: feat, fix, refactor, docs, chore, test, ci, build
- Reuse a scope from the recent commits when one fits
- Subject line under 50 chars (excluding type and scope)
- For material changes, add a blank line then a body explaining what and why
- Output only the commit message, no quotes or code blocks
</format>

<style>
- Imperative mood: \"add feature\" not \"added feature\"
- Summary in lowercase
- Describe the change, not the intent or benefit
</style>"

  # Agents such as codex exec echo the whole prompt and their progress on
  # stderr, so show it only when the command fails.
  local stderr_file
  stderr_file="$(command mktemp)" || return

  local msg result=0
  {
    msg="$(command "$@" "$instruction" <<<"$changes" 2>"$stderr_file")" || result=$?
    (( result == 0 )) || command cat -- "$stderr_file" >&2
  } always {
    command rm -f -- "$stderr_file"
  }
  (( result == 0 )) || return "$result"

  [[ -n "$msg" ]] || { error "No commit message generated."; return 1; }

  command git commit --message "$msg"
}

alias gpa="git-pull-all"
alias ghk-pre-commit="git-hook pre-commit"
alias ghk-commit-msg="git-hook commit-msg"
alias ghk-post-merge="git-hook post-merge"
alias ghk-post-checkout="git-hook post-checkout"
alias ghk-pre-push="git-hook pre-push"
