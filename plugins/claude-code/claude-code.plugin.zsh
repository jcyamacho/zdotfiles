# Claude (desktop app and Claude Code terminal agent): https://claude.com/download
if [[ -d "$HOMEBREW_PREFIX/Caskroom/claude" ]]; then
  typeset -g _claude_desktop_dir="$HOME/Library/Application Support/Claude"

  claude-desktop-config() {
    edit "$_claude_desktop_dir/claude_desktop_config.json"
  }

  claude-desktop-open() {
    local dir="${${1:-$PWD}:A}"
    [[ -d "$dir" ]] || { error "Not a directory: $dir"; return 1; }

    local encoded
    encoded="$(command jq -rn --arg p "$dir" '$p|@uri')" || { error "Failed to encode path: $dir"; return 1; }

    command open "claude://code/new?folder=$encoded"
  }

  alias cc-desktop="claude-desktop-open"

  uninstall-claude-desktop() {
    # --zap must be chosen before the single brew call that removes the app.
    local -a zap=()
    if confirm "Delete Claude desktop sessions, settings, MCP servers, and sign-in in $_claude_desktop_dir and ~/Library?" no; then
      zap=(--zap)
    fi

    info "Uninstalling claude desktop..."
    command brew uninstall "${zap[@]}" --cask --force claude || return

    # A plain uninstall leaves the Claude Code builds, VM image, and caches the
    # app downloaded.
    command rm -rf -- "$_claude_desktop_dir"/{claude-code,claude-code-vm,Cache,"Code Cache",GPUCache} \
      "$HOME/Library/Caches"/com.anthropic.claudefordesktop{,.ShipIt}

    reload
  }
else
  install-claude-desktop() {
    info "Installing claude desktop..."
    command brew install --no-ask --cask --adopt claude || return
    reload
  }
fi

# The native installer always places its launcher in ~/.local/bin.
if [[ -x "$HOME/.local/bin/claude" ]]; then
  typeset -g _claude_home="$HOME/.claude"

  uninstall-claude-code() {
    info "Uninstalling claude..."
    command rm -f -- "$HOME/.local/bin/claude" || return
    command rm -rf -- "$HOME/.local/share/claude"

    local state_file="$HOME/.claude.json"
    local worktrees_dir="$HOME/.claude-worktrees"
    if confirm "Delete Claude Code data in $_claude_home, $state_file, and $worktrees_dir, which the Claude desktop app also uses?" no; then
      command rm -rf -- "$_claude_home" "$state_file" "$state_file.backup" "$worktrees_dir"
    fi

    reload
  }

  claude-code-config() {
    edit "$_claude_home"
  }

  claude-skill-usage() {
    local days="${1:-30}"

    # Claude Code stores only a total count and the last use of each skill, so
    # the count is not limited to these days.
    command jq -r --argjson days "$days" '.skillUsage // {} | to_entries
      | map(select(.value.lastUsedAt / 1000 > now - $days * 86400))
      | sort_by(-.value.usageCount)[]
      | [.value.usageCount, (.value.lastUsedAt / 1000 | strflocaltime("%Y-%m-%d")), .key]
      | @tsv' "$HOME/.claude.json"
  }

  claude-code-settings-load-from-gist() {
    load-file-from-gist "$_claude_home/settings.json" "claude-code-settings"
  }

  claude-code-settings-save-to-gist() {
    save-file-to-gist "$_claude_home/settings.json" "claude-code-settings"
  }

  claude-commit() {
    _git_commit_with_generated_message env MAX_THINKING_TOKENS=0 claude -p \
      --safe-mode --tools "" --no-session-persistence --model haiku
  }

  _update_claude_code() {
    info "Updating claude code..."
    command claude update
  }

  update-claude-code() {
    _update_claude_code || return
    reload
  }

  update-claude-code-marketplaces() {
    info "Updating Claude Code marketplaces..."
    command claude plugin marketplace update
  }

  alias cc="command claude"
  # Claude Code disables some features while DO_NOT_TRACK is set.
  alias cc-full="command env -u DO_NOT_TRACK claude"
  alias cc-config="claude-code-config"
  alias cc-commit="claude-commit"

  updates+=(_update_claude_code update-claude-code-marketplaces)
else
  install-claude-code() {
    info "Installing claude code..."
    _run_remote_installer "https://claude.ai/install.sh" || return
    reload
  }
fi
