# Darkline (native PDF reader and editor): https://anoma.ly/darkline/

# Prints the path of every installed Darkline.app. The installer's own default
# is /Applications when that is writable, so a copy installed without this
# plugin can be there.
_darkline_apps() {
  local app bundle_id
  for app in /Applications/Darkline.app "$HOME/Applications/Darkline.app"; do
    bundle_id="$(command plutil -extract CFBundleIdentifier raw -o - "$app/Contents/Info.plist" 2>/dev/null)"
    if [[ $bundle_id == anomaly.darkline ]]; then
      builtin print -r -- "$app"
    fi
  done
}

_darkline_install() {
  # An installed copy is replaced where it is, so an update never adds a
  # second app.
  local -a apps=(${(f)"$(_darkline_apps)"})
  local app="${apps[1]:-$HOME/Applications/Darkline.app}"

  _run_remote_installer "https://anoma.ly/release/darkline/cli/stable/install-sh" \
    --env "READER_INSTALL=$CUSTOM_TOOLS_DIR" \
    --env "READER_APPLICATIONS=${app:h}"
}

if [[ -x "$CUSTOM_TOOLS_DIR/darkline" ]]; then
  uninstall-darkline() {
    info "Uninstalling Darkline..."
    local -a apps=(${(f)"$(_darkline_apps)"})
    if (( ${#apps} )); then
      command rm -rf -- "${apps[@]}" || return
    fi
    command rm -f -- "$CUSTOM_TOOLS_DIR/darkline" || return
    command rm -rf -- "$HOME/Library/Caches/anomaly.darkline"
    reload
  }

  _update_darkline() {
    info "Updating Darkline..."
    _darkline_install
  }

  update-darkline() {
    _update_darkline || return
    reload
  }

  updates+=(_update_darkline)
else
  install-darkline() {
    info "Installing Darkline..."
    _darkline_install || return
    reload
  }
fi
