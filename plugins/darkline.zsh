# Darkline (native PDF reader and editor): https://anoma.ly/darkline/

# The installer picks the app's directory itself, by the same rule for every
# action, so install, update, and uninstall always act on the same copy.
_darkline_installer() {
  _run_remote_installer "https://anoma.ly/release/darkline/cli/stable/install-sh" \
    --env "READER_INSTALL=$CUSTOM_TOOLS_DIR" -- "$@"
}

if [[ -x "$CUSTOM_TOOLS_DIR/darkline" ]]; then
  uninstall-darkline() {
    info "Uninstalling Darkline..."
    _darkline_installer uninstall || return
    command rm -rf -- "$HOME/Library/Caches/anomaly.darkline"
    reload
  }

  _update_darkline() {
    info "Updating Darkline..."
    _darkline_installer
  }

  update-darkline() {
    _update_darkline || return
    reload
  }

  updates+=(_update_darkline)
else
  install-darkline() {
    info "Installing Darkline..."
    _darkline_installer || return
    reload
  }
fi
