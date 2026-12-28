# cloudflare (telemetry opt-outs, cf CLI, and WARP client): https://www.cloudflare.com/
export CF_SEND_TELEMETRY=false
export CREATE_CLOUDFLARE_TELEMETRY_DISABLED=1
export WRANGLER_SEND_METRICS=false

# cf (Cloudflare CLI): https://developers.cloudflare.com/cf/
# The package installs the same program as cf and cloudflare. Other tools also
# install a cf command, so the guard checks cloudflare.
if exists cloudflare; then
  cache-completion cf complete zsh

  _update_cf() {
    info "Updating cf..."
    # Inside a project that depends on cf, self-update changes that project's
    # copy instead of the global one.
    (builtin cd -q / && npm_config_ignore_scripts=true command cloudflare self-update)
  }

  update-cf() {
    _update_cf || return
    reload
  }

  updates+=(_update_cf)

  if exists npm; then
    uninstall-cf() {
      # npm uninstall succeeds for a package npm does not have.
      command npm ls -g --depth=0 cf &>/dev/null || {
        error "cf is not installed with npm. Uninstall it with the tool that installed it."
        return 1
      }

      info "Uninstalling cf..."
      command npm uninstall -g cf > /dev/null || return

      local config_dir="$HOME/Library/Preferences/cloudflare"
      if confirm "Delete cf config and credentials in $config_dir?" no; then
        command rm -rf -- "$config_dir"
      fi

      reload
    }
  fi
elif exists npm; then
  install-cf() {
    info "Installing cf..."
    command npm install -g --ignore-scripts cf > /dev/null || return
    reload
  }
fi

# Cloudflare WARP (VPN and Zero Trust client): https://developers.cloudflare.com/warp-client/
if [[ -d "$HOMEBREW_PREFIX/Caskroom/cloudflare-warp" ]]; then
  uninstall-cloudflare-warp() {
    local bundle_id="com.cloudflare.1dot1dot1dot1.macos"

    info "Uninstalling Cloudflare WARP..."
    command brew uninstall --cask --force cloudflare-warp || return
    command rm -rf -- "$HOME/Library/Caches/$bundle_id" \
      "$HOME/Library/Caches/com.plausiblelabs.crashreporter.data/$bundle_id"
    reload
  }
else
  install-cloudflare-warp() {
    info "Installing Cloudflare WARP..."
    command brew install --no-ask --cask --adopt cloudflare-warp || return
    reload
  }
fi
