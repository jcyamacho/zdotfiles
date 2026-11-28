# STARTUP_PROFILING
[[ -n ${ZDOTFILES_PROFILE_STARTUP:-} ]] && zmodload zsh/zprof
# STARTUP_PROFILING end

ZDOTFILES_DIR="${ZDOTFILES_DIR:-$HOME/.zdotfiles}"

# CACHE
ZDOTFILES_CACHE_DIR="${ZDOTFILES_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/zdotfiles}"
typeset -g _zdotfiles_completions_dir="$ZDOTFILES_CACHE_DIR/completions"
[[ -d "$_zdotfiles_completions_dir" ]] || command mkdir -p -- "$_zdotfiles_completions_dir"
# CACHE end

typeset -gU path
typeset -gU fpath
fpath=("$_zdotfiles_completions_dir" "${fpath[@]}")

# CUSTOM_TOOLS_DIR
CUSTOM_TOOLS_DIR="${CUSTOM_TOOLS_DIR:-$HOME/.local/bin}"
[[ -d "$CUSTOM_TOOLS_DIR" ]] || command mkdir -p -- "$CUSTOM_TOOLS_DIR"
path=("$CUSTOM_TOOLS_DIR" "${path[@]}")
# CUSTOM_TOOLS_DIR end

# UTILS
builtin source "$ZDOTFILES_DIR/_utils.zsh"
# UTILS end

# UPDATES
typeset -gUa updates=()

_update_zdotfiles() {
  info "Updating zdotfiles..."
  command git -C "$ZDOTFILES_DIR" pull --ff-only
}

update-zdotfiles() {
  _update_zdotfiles || return
  reload
}

updates+=(_update_zdotfiles)

update-all() {
  local -a failed=()
  local update
  for update in "${updates[@]}"; do
    "$update" || failed+=("$update")
    builtin print
  done

  # reload replaces an interactive shell, so report failures before it.
  (( ${#failed} )) && error "Failed updates:" "${(@)failed#_update_}"
  reload || return
  return $(( ${#failed} > 0 ))
}
# UPDATES end

# BREW
builtin source "$ZDOTFILES_DIR/_brew.zsh"
# BREW end

# STARSHIP
builtin source "$ZDOTFILES_DIR/_starship.zsh"
# STARSHIP end

# HISTORY
# macOS defaults to 1000 saved commands, written only when a shell exits.
# Each shell loads the whole file at startup, about 1.4 ms per 1000 entries.
HISTSIZE=10000
SAVEHIST=10000
builtin setopt share_history hist_ignore_dups hist_ignore_space
# HISTORY end

# COMPLETIONS
# compinit runs before antidote sources the plugins: plugins call compdef, and
# fzf-tab has to load after completion is initialized.
autoload -Uz compinit

typeset -g _zdotfiles_zcompdump="$ZDOTFILES_CACHE_DIR/zcompdump-$ZSH_VERSION"

# Left to itself, compinit reuses the dump while the number of completion files
# on $fpath matches it, so it misses one completion replacing another, and it
# audits every directory on each start. Instead, the dump is rebuilt only when
# a directory on $fpath is newer than it: a directory's mtime changes when a
# file is added or removed, which is what picks up the completions
# cache-completion writes while plugins load.
() {
  local dir
  for dir in "${fpath[@]}"; do
    [[ "$dir" -nt "$_zdotfiles_zcompdump" ]] || continue
    command rm -f -- "$_zdotfiles_zcompdump"
    break
  done
}

if [[ -s "$_zdotfiles_zcompdump" ]]; then
  # -C loads the dump without the $fpath scan or the audit.
  compinit -C -d "$_zdotfiles_zcompdump"
else
  compinit -i -d "$_zdotfiles_zcompdump"
fi

[[ "${_zdotfiles_zcompdump}.zwc" -nt "$_zdotfiles_zcompdump" ]] ||
  builtin zcompile "$_zdotfiles_zcompdump" 2>/dev/null

# Lowercase input also matches uppercase, so `cd doc` completes Documents.
builtin zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
# COMPLETIONS end

# ANTIDOTE
ANTIDOTE_DIR="${ANTIDOTE_DIR:-$HOME/.antidote}"
ANTIDOTE_HOME="${ANTIDOTE_HOME:-$HOME/.cache/antidote}"
if [[ ! -d "$ANTIDOTE_DIR" ]] &&
  ! command git clone --depth=1 https://github.com/mattmc3/antidote.git "$ANTIDOTE_DIR"; then
  error "Could not clone Antidote, so plugins are not loaded. Open a new shell to retry."
  return 1
fi

# Lazy-load antidote from its functions directory.
fpath=("$ANTIDOTE_DIR/functions" "${fpath[@]}")
autoload -Uz antidote

# Set the root name of the plugins files (.txt and .zsh) antidote will use.
typeset zsh_plugins="${ZDOTFILES_DIR}/.zsh_plugins"

# Generate a new static file whenever .zsh_plugins.txt is updated, or when the
# plugin clones it sources are gone: antidote bundle clones them again.
if [[ ! "${zsh_plugins}.zsh" -nt "${zsh_plugins}.txt" || ! -d "$ANTIDOTE_HOME" ]]; then
  info "Generating static plugins file..."
  typeset _zsh_plugins_tmp
  _zsh_plugins_tmp="$(command mktemp "${zsh_plugins}.zsh.XXXXXX")" || return

  {
    if ZDOTFILES_DIR="$ZDOTFILES_DIR" antidote bundle \
      < "${zsh_plugins}.txt" >| "$_zsh_plugins_tmp"; then
      command mv -f -- "$_zsh_plugins_tmp" "${zsh_plugins}.zsh"
    fi
  } always {
    command rm -f -- "$_zsh_plugins_tmp"
    unset _zsh_plugins_tmp
  }
fi

# Compile the static plugins file for faster sourcing.
[[ "${zsh_plugins}.zsh.zwc" -nt "${zsh_plugins}.zsh" ]] ||
  builtin zcompile "${zsh_plugins}.zsh" 2>/dev/null

# zsh-autosuggestions otherwise wraps every widget again before each prompt.
# It loads last, so wrapping once at the first prompt covers every plugin.
ZSH_AUTOSUGGEST_MANUAL_REBIND=1

# Source your static plugins file.
builtin source "${zsh_plugins}.zsh"
unset zsh_plugins

_update_antidote() {
  info "Updating antidote..."
  antidote update
}

update-antidote() {
  _update_antidote || return
  reload
}

updates+=(_update_antidote)
# ANTIDOTE end

# STARTUP_PROFILING_RESULTS
if [[ -n ${ZDOTFILES_PROFILE_STARTUP:-} ]]; then
  zprof
fi
# STARTUP_PROFILING_RESULTS end

# RECOMMENDED_TOOLS
# Keep this list in sync with the Recommended section in README.md.
install-recommended() {
  local -a installers=()
  (( $+functions[install-fzf] )) && installers+=(install-fzf)
  (( $+functions[install-zoxide] )) && installers+=(install-zoxide)
  (( $+functions[install-atuin] )) && installers+=(install-atuin)
  (( $+functions[install-carapace] )) && installers+=(install-carapace)
  (( $+functions[install-yazi] )) && installers+=(install-yazi)

  if (( $#installers == 0 )); then
    info "All recommended tools are already installed"
    return 0
  fi

  local -a failed=()

  # Each installer ends with reload, which would replace the shell after the
  # first one. The deferral ends with this scope instead of an unset, which
  # would hide a caller's own deferral.
  () {
    local _zdotfiles_reload_deferred=1
    local installer
    for installer in "${installers[@]}"; do
      "$installer" || failed+=("$installer")
    done
  }

  (( ${#failed} )) && error "Failed installers:" "${(@)failed#install-}"
  reload || return
  return $(( ${#failed} > 0 ))
}
# RECOMMENDED_TOOLS end
