# dotenvx (a secure dotenv): https://github.com/dotenvx/dotenvx

if [[ -x "$LOCAL_BIN_DIR/dotenvx" ]]; then
  uninstall-dotenvx() {
    info "Uninstalling dotenvx..."
    # The installer also links dx to dotenvx when nothing else owns that name.
    if [[ "$LOCAL_BIN_DIR/dx" -ef "$LOCAL_BIN_DIR/dotenvx" ]]; then
      command rm -f -- "$LOCAL_BIN_DIR/dx" || return
    fi

    command rm -f -- "$LOCAL_BIN_DIR/dotenvx" || return
    reload
  }

  _update_dotenvx() {
    info "Updating dotenvx..."
    _run_remote_installer "https://dotenvx.sh" -- --directory="$LOCAL_BIN_DIR"
  }

  update-dotenvx() {
    _update_dotenvx || return
    reload
  }
  updates+=(_update_dotenvx)
else
  install-dotenvx() {
    info "Installing dotenvx..."
    _run_remote_installer "https://dotenvx.sh" -- --directory="$LOCAL_BIN_DIR" || return
    reload
  }
fi
