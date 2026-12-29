# Codex (CLI and ChatGPT desktop app): https://developers.openai.com/codex/cli

if [[ -d "$HOMEBREW_PREFIX/Caskroom/chatgpt" ]]; then
  uninstall-chatgpt() {
    # --zap must be chosen before the single brew call that removes the app.
    local -a zap=()
    if confirm "Delete ChatGPT desktop app data and sign-in in ~/Library?" no; then
      zap=(--zap)
    fi

    info "Uninstalling chatgpt..."
    command brew uninstall "${zap[@]}" --cask --force chatgpt || return

    # A plain uninstall leaves the caches the app downloaded.
    command rm -rf -- "$HOME/Library/Caches"/{Codex,com.openai.codex,com.openai.sky.CUAService}

    reload
  }
else
  install-chatgpt() {
    info "Installing chatgpt..."
    command brew install --no-ask --cask --adopt chatgpt || return
    reload
  }
fi

if [[ -d "$HOMEBREW_PREFIX/Caskroom/codex" ]]; then
  alias cdx="codex"
  alias cdx-config="codex-config"
  alias cdx-commit="codex-commit"

  codex-config() {
    edit "${CODEX_HOME:-$HOME/.codex}"
  }

  codex-commit() {
    _git_commit_with_generated_message codex exec --ephemeral \
      --ignore-user-config --ignore-rules --sandbox read-only \
      -m gpt-6-luna -c model_reasoning_effort=low
  }

  update-codex-marketplaces() {
    info "Updating Codex marketplaces..."
    command codex plugin marketplace upgrade
  }

  updates+=(update-codex-marketplaces)

  codex-clear-archived-sessions() {
    local archive_dir="${CODEX_HOME:-$HOME/.codex}/archived_sessions"
    local -a archived_sessions
    archived_sessions=("$archive_dir"/*(N))
    if (( ${#archived_sessions[@]} == 0 )); then
      info "No archived sessions to remove in $archive_dir"
      return 0
    fi

    command rm -rf -- "${archived_sessions[@]}" || return
    info "Removed ${#archived_sessions[@]} archived session(s) from $archive_dir"
  }

  uninstall-codex() {
    info "Uninstalling codex..."
    command brew uninstall --cask --force codex || return

    local codex_home="${CODEX_HOME:-$HOME/.codex}"
    if confirm "Delete Codex data in $codex_home, which the ChatGPT desktop app also uses?" no; then
      command rm -rf -- "$codex_home"
    fi

    reload
  }
else
  install-codex() {
    info "Installing codex..."
    command brew install --no-ask --cask --adopt codex || return
    reload
  }
fi
