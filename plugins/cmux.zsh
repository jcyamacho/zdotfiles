# cmux (native macOS terminal for AI agents): https://www.cmux.dev/
if [[ -d "$HOMEBREW_PREFIX/Caskroom/cmux" ]]; then
  uninstall-cmux() {
    info "Uninstalling cmux..."
    command brew uninstall --cask --force cmux || return
    reload
  }
else
  install-cmux() {
    info "Installing cmux..."
    command brew install --no-ask --cask --adopt cmux || return
    reload
  }
fi
