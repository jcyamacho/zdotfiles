# Claude (desktop app): https://claude.com/download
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
