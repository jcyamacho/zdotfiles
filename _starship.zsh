# starship: https://starship.rs

export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$HOME/.config/starship.toml}"
export STARSHIP_LOG="${STARSHIP_LOG:-error}"

if ! exists starship; then
  info "Installing starship..."
  command brew install --no-ask starship || return
fi

if [[ $TERM != dumb ]]; then
  source-cached-output starship init zsh
fi

_starship_write_preset() {
  command mkdir -p -- "${STARSHIP_CONFIG:h}" || return
  command starship preset "${1:?_starship_write_preset: missing preset}" >| "$STARSHIP_CONFIG"
}

alias starship-preset-nerd-fonts='_starship_write_preset nerd-font-symbols'
alias starship-preset-no-nerd-font='_starship_write_preset no-nerd-font'
alias starship-preset-plain-text='_starship_write_preset plain-text-symbols'

starship-preset-custom() {
  command mkdir -p -- "${STARSHIP_CONFIG:h}" || return
  command cp -- "$ZDOTFILES_DIR/starship.toml" "$STARSHIP_CONFIG"
}

starship-config() {
  edit-wait "$STARSHIP_CONFIG" || return
  reload
}
