# flutter (multi-platform app framework): https://flutter.dev/

if [[ -d "$HOMEBREW_PREFIX/Caskroom/flutter" ]]; then
  uninstall-flutter() {
    info "Uninstalling flutter..."
    command brew uninstall --cask --force flutter || return
    command rm -rf -- "${PUB_CACHE:-$HOME/.pub-cache}"
    reload
  }
else
  install-flutter() {
    info "Installing flutter..."
    command brew install --no-ask --cask --adopt flutter || return
    command flutter --disable-analytics
    reload
  }
fi
