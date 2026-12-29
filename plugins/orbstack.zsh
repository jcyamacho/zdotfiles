# OrbStack (Docker Desktop alternative): https://orbstack.dev/
if [[ -d "$HOMEBREW_PREFIX/Caskroom/orbstack" ]]; then
  if [[ -d "/Applications/OrbStack.app/Contents/MacOS/xbin" ]]; then
    path=("/Applications/OrbStack.app/Contents/MacOS/xbin" "${path[@]}")
  fi

  uninstall-orbstack() {
    # --zap must be chosen before the single brew call that removes the app.
    local -a zap=()
    if confirm "Delete all OrbStack data (Linux machines, containers, images, and volumes)?" no; then
      zap=(--zap)
    fi

    info "Uninstalling orbstack..."
    command brew uninstall "${zap[@]}" --cask --force orbstack || return
    reload
  }
else
  install-orbstack() {
    info "Installing orbstack..."
    command brew install --no-ask --cask --adopt orbstack || return
    reload
  }
fi
