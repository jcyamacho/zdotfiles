# Cursor (IDE and terminal agent): https://www.cursor.com/

# Homebrew ships Cursor as the grok-build-app cask.
if [[ -d "$HOMEBREW_PREFIX/Caskroom/grok-build-app" ]]; then
  cr() {
    command cursor --classic "${@:-$PWD}"
  }

  uninstall-cursor() {
    info "Uninstalling cursor..."
    command brew uninstall --cask --force grok-build-app || return
    reload
  }
else
  install-cursor() {
    info "Installing cursor..."
    command brew install --no-ask --cask --adopt grok-build-app || return
    reload
  }
fi

# The native CLI installer always uses ~/.local/bin. Appended so that, when it
# is already on $path as $CUSTOM_TOOLS_DIR, it keeps its position.
path+=("$HOME/.local/bin")

if [[ -x "$HOME/.local/bin/cursor-agent" ]]; then
  uninstall-cursor-cli() {
    info "Uninstalling cursor CLI..."
    if [[ "$HOME/.local/bin/agent" -ef "$HOME/.local/bin/cursor-agent" ]]; then
      command rm -f -- "$HOME/.local/bin/agent" || return
    fi

    # The CLI also installs a `cursor` shim that forwards to the IDE or agent.
    command rm -f -- "$HOME/.local/bin/cursor" "$HOME/.local/bin/cursor-agent" || return
    command rm -rf -- "$HOME/.local/share/cursor-agent" || return
    reload
  }

  _update_cursor_cli() {
    info "Updating cursor CLI..."
    command cursor-agent update
  }

  update-cursor-cli() {
    _update_cursor_cli || return
    reload
  }

  updates+=(_update_cursor_cli)
else
  install-cursor-cli() {
    info "Installing cursor CLI..."
    _run_remote_installer "https://cursor.com/install" || return
    reload
  }
fi
