# go (Go programming language): https://golang.org/
# golangci-lint (Go linter): https://golangci-lint.run/

if exists go; then
  # change the default GOPATH from $HOME/go to $HOME/.go
  export GOPATH="$HOME/.go"
  path=("$GOPATH/bin" "${path[@]}")

  alias gob="command go build"
  alias gog="command go get"
  alias gom="command go mod"
  alias gor="command go run"
  alias gow="command go work"
  alias gmt="command go mod tidy"

  gmi() {
    local namespace
    if [[ $PWD == *github.com/* ]]; then
      namespace="github.com/${PWD##*github.com/}"
    else
      namespace=${PWD:t}
    fi

    command go mod init "$namespace" || return

    # A starter package main would break a directory that already has a package.
    local -a go_files=(*.go(N))
    (( $#go_files )) || command cp -- "$ZDOTFILES_DIR/plugins/golang/main.go" .
  }

  uninstall-go() {
    # The steps below remove golangci-lint and the build cache before brew
    # removes go, so a go that brew does not own must stop here.
    command brew list --formula go &>/dev/null || {
      error "go is not installed with Homebrew. Uninstall it with the tool that installed it."
      return 1
    }

    info "Uninstalling golangci-lint..."
    command brew uninstall golangci-lint

    info "Uninstalling go..."
    # The build cache lives outside $GOPATH, and only go knows where.
    command go clean -cache || warn "Could not clear the Go build cache"
    command brew uninstall go || return

    if confirm "Delete Go workspace (modules and installed binaries) in $GOPATH?" no; then
      # Go makes the module cache read-only, so rm -rf alone fails on it.
      command chmod -R u+w "$GOPATH" && command rm -rf -- "$GOPATH"
    fi

    reload
  }
else
  install-go() {
    info "Installing go..."
    command brew install --no-ask go || return

    info "Installing golangci-lint..."
    command brew install --no-ask golangci-lint || warn "Could not install golangci-lint"

    command go telemetry off 2>/dev/null

    reload
  }
fi
