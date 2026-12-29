# brew (package manager for macOS): https://brew.sh/
export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_ANALYTICS=1

export HOMEBREW_PREFIX="/opt/homebrew"

# Only login shells have brew on $path at this point, so check the file. A
# non-login shell would otherwise reinstall Homebrew.
if [[ ! -x "$HOMEBREW_PREFIX/bin/brew" ]]; then
  info "Installing brew..."
  _run_remote_installer "https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh" || return
fi

# Appended, not prepended: in login shells, path_helper also puts Homebrew after
# the system and $CUSTOM_TOOLS_DIR entries, so a tool present in both resolves
# the same way in every shell.
path=("${path[@]}" "$HOMEBREW_PREFIX"/{bin,sbin})

# Homebrew's completions must be on $fpath before compinit runs, which is why
# this file is sourced from zshrc.sh instead of loaded as a plugin.
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" "${fpath[@]}")

_update_brew() {
  info "Updating brew..."
  command brew update || return
  info "Upgrading brew packages..."
  command brew upgrade --no-ask --greedy || return
  info "Cleaning up brew..."
  command brew cleanup --prune=all
}

update-brew() {
  _update_brew || return
  reload
}

updates+=(_update_brew)
