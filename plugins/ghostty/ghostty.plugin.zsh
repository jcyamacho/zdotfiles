# ghostty (terminal emulator): https://ghostty.org/
typeset -g _ghostty_config_dir="$HOME/.config/ghostty"
typeset -g _ghostty_macos_config_dir="$HOME/Library/Application Support/com.mitchellh.ghostty"

# Ghostty reads config and config.ghostty from both directories.
_ghostty_has_config() {
  local -a files=(
    "$_ghostty_config_dir"/config{,.ghostty}(N)
    "$_ghostty_macos_config_dir"/config{,.ghostty}(N)
  )
  (( $#files ))
}

_ghostty_copy_config() {
  builtin print -r -- "Copying default config..."
  command mkdir -p -- "$_ghostty_config_dir" || return
  command cp -- "$ZDOTFILES_DIR/plugins/ghostty/config" "$_ghostty_config_dir/config" || return

  # Ghostty loads these after the XDG files, so they would override the copy.
  command rm -f -- "$_ghostty_macos_config_dir/"{config,config.ghostty}
}

if [[ -d "$HOMEBREW_PREFIX/Caskroom/ghostty" ]]; then
  alias ghostty-restore-config="_ghostty_copy_config"

  ghostty-config() {
    edit "$_ghostty_config_dir/config"
  }

  uninstall-ghostty() {
    info "Uninstalling ghostty..."
    command brew uninstall --cask --force ghostty || return

    if confirm "Delete Ghostty config in $_ghostty_config_dir?" no; then
      command rm -rf -- "$_ghostty_config_dir"
    fi

    reload
  }
else
  install-ghostty() {
    info "Installing ghostty..."
    command brew install --no-ask --cask --adopt font-monaspace || return
    command brew install --no-ask --cask --adopt ghostty || return
    _ghostty_has_config || _ghostty_copy_config
    reload
  }
fi
