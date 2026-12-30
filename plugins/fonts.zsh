# fonts (brew casks): https://brew.sh/

typeset -ga _font_casks=(
  font-monaspace
  font-hack-nerd-font
  font-jetbrains-mono
  font-jetbrains-mono-nerd-font
  font-fira-code
  font-fira-code-nerd-font
)
typeset -a _installed_font_casks=("$HOMEBREW_PREFIX/Caskroom"/${^_font_casks}(N/))

# install-recommended runs every installer that is defined, so this one exists
# only while a font is missing.
if (( $#_installed_font_casks < $#_font_casks )); then
  install-fonts() {
    info "Installing fonts..."
    command brew install --no-ask --cask --adopt "${_font_casks[@]}" || return
    reload
  }
fi
unset _installed_font_casks
