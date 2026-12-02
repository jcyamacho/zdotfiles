# cloudflare (telemetry opt-outs and WARP client): https://www.cloudflare.com/
export CREATE_CLOUDFLARE_TELEMETRY_DISABLED=1
export WRANGLER_SEND_METRICS=false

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
