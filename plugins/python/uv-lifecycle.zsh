# python uv lifecycle (install/update/uninstall): https://docs.astral.sh/uv/

# The explicit version keeps uv from reading the .python-version of the current
# project, which would make that version the default.
_install_latest_uv_python() {
  command uv python install 3 --upgrade --default \
    --preview-features python-install-default
}

if exists uv; then
  _update_uv_resources() {
    info "Updating python..."
    command uv python upgrade || return
    _install_latest_uv_python || return
    info "Updating tools..."
    command uv tool upgrade --all
  }

  update-uv() {
    info "Updating uv..."
    command brew upgrade --no-ask uv || return
    _update_uv_resources || return
    reload
  }

  alias update-python="update-uv"

  uninstall-uv() {
    # The steps below delete Pythons and tools before brew removes uv, so a uv
    # that brew does not own must stop here instead of failing halfway.
    command brew list --formula uv &>/dev/null || {
      error "uv is not installed with Homebrew. Uninstall it with the tool that installed it."
      return 1
    }

    info "Uninstalling uv..."
    command uv cache clean

    local uv_python_dir="$(command uv python dir)"
    local uv_tool_dir="$(command uv tool dir)"

    # Deleting the directories alone would leave broken links in ~/.local/bin.
    command uv tool uninstall --all || return
    command uv python uninstall --all || return

    command brew uninstall uv || return

    [[ "$uv_python_dir" == "$HOME"/* ]] && command rm -rf -- "$uv_python_dir"
    [[ "$uv_tool_dir" == "$HOME"/* ]] && command rm -rf -- "$uv_tool_dir"

    reload
  }

  alias uninstall-python="uninstall-uv"

  function venv-sync {
    local python_flag=(${PYTHON_VERSION:+"--python=$PYTHON_VERSION"})
    local venv_dir=${VENV_DIR:-".venv"}

    # skip non-python projects
    if [[ ! -f pyproject.toml && ! -f requirements.txt && ! -f requirements-dev.txt ]]; then
      warn "No Python project found."
      return
    fi

    (( $+functions[deactivate] )) && deactivate

    # uv project. A pyproject.toml without requirements files is one too, and
    # uv sync creates its missing uv.lock.
    if [[ -f uv.lock || ( -f pyproject.toml && ! -f requirements.txt && ! -f requirements-dev.txt ) ]]; then
      UV_PROJECT_ENVIRONMENT="$venv_dir" command uv sync "${python_flag[@]}" || return
      builtin source "${venv_dir}/bin/activate" || return
      return
    fi

    # legacy repos
    if [[ ! -d "$venv_dir" ]]; then
      command uv venv "$venv_dir" "${python_flag[@]}" --seed || return
    fi

    builtin source "${venv_dir}/bin/activate" || return

    if [[ -f requirements-dev.txt ]]; then
      command uv pip install -r requirements-dev.txt
    elif [[ -f requirements.txt ]]; then
      command uv pip install -r requirements.txt
    fi
  }

  updates+=(_update_uv_resources)
else
  alias install-python="install-uv"

  install-uv() {
    info "Installing uv..."
    command brew install --no-ask uv || return
    builtin rehash

    info "Installing python..."
    _install_latest_uv_python || return

    reload
  }
fi
