# Nub (all-in-one Node.js toolkit): https://nubjs.com/

if exists nub; then
  uninstall-nub() {
    info "Uninstalling Nub..."
    command brew uninstall nub || return
    command rm -rf -- "${XDG_CACHE_HOME:-$HOME/.cache}/nub" \
      "${XDG_DATA_HOME:-$HOME/.local/share}/nub/store"
    reload
  }
else
  install-nub() {
    info "Installing Nub..."
    command brew install --no-ask nub || return
    reload
  }
fi
