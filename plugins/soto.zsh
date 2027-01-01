# soto (Git worktree workspaces): https://github.com/jcyamacho/soto

if exists soto; then
  source-cached-output soto shell init zsh

  alias sc="soto create"
  alias srm="soto remove"
  alias sw="soto switch"

  uninstall-soto() {
    local config_dir="${SOTO_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/soto}"

    info "Uninstalling soto..."
    command brew uninstall jcyamacho/tap/soto || return

    if confirm "Delete soto projects and setup scripts in $config_dir?" no; then
      command rm -rf -- "$config_dir"
    fi

    reload
  }
else
  install-soto() {
    info "Installing soto..."
    command brew install --no-ask jcyamacho/tap/soto || return
    reload
  }
fi
