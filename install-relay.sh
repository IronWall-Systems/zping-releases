#!/usr/bin/env bash
# ZPing Game Server Relay — one-line VPS installer.
#
#   curl -fsSL https://raw.githubusercontent.com/IronWall-Systems/zping-releases/main/install-relay.sh \
#     | sudo bash -s -- --secret <SHARED_TOKEN> [--relay-auth-secret <HMAC_SECRET>]
#
# The relay is a pure userspace forwarder: `smoltcp` terminates every client
# TCP connection and UDP flows are re-originated with ordinary sockets. The
# host needs **no** TUN device, no `ip_forward`, no `rp_filter`, no
# MASQUERADE/FORWARD/NAT rules and no `warp-cli`. This installer binds the
# three UDP ports directly and removes any state left by older releases.
#
# Options:
#   --secret TOKEN           shared token, must match the client (required)
#   --relay-auth-secret KEY  HMAC-SHA256 secret for relay token verification (optional)
#   --port N                 framed tunnel port    (default 44354)
#   --stun-port N            STUN-mimic port       (default 3478)
#   --dns-port N             UDP/53 Smart lane + arm probe (default 53, 0 disables)
#   --mtu N                  tunnel MTU            (default 1360)
#   --binary PATH            install a locally built binary instead of downloading
#   --uninstall              stop and remove everything this script installs
set -euo pipefail

UNIT_NAME="zping-relay"
BIN_PATH="/usr/local/bin/zping-relay"
CONF_PATH="/etc/zping-relay.conf"
SYSCTL_FILE="/etc/sysctl.d/99-zping.conf"
TUN_SCRIPT="/usr/local/bin/zping-tun.sh"
LEGACY_CONF_DIR="/etc/zping-relay"
RELEASES="https://github.com/IronWall-Systems/zping-releases/releases/latest/download"
RULE_TAG="zping"

SECRET=""
RELAY_AUTH_SECRET=""
PORT="44354"
STUN_PORT="3478"
DNS53_PORT="53"
MTU="1360"
BINARY=""
UNINSTALL="no"

while [ $# -gt 0 ]; do
  case "$1" in
    --secret)           SECRET="${2:-}"; shift 2 ;;
    --relay-auth-secret) RELAY_AUTH_SECRET="${2:-}"; shift 2 ;;
    --port)             PORT="${2:-}"; shift 2 ;;
    --stun-port)        STUN_PORT="${2:-}"; shift 2 ;;
    --dns-port)         DNS53_PORT="${2:-}"; shift 2 ;;
    --mtu)              MTU="${2:-}"; shift 2 ;;
    --binary)           BINARY="${2:-}"; shift 2 ;;
    --uninstall)        UNINSTALL="yes"; shift ;;
    -h|--help)          sed -n '2,27p' "$0"; exit 0 ;;
    *) echo "install-relay: unknown option '$1'" >&2; exit 2 ;;
  esac
done

if [ "$(id -u)" -ne 0 ]; then
  echo "install-relay: run as root (sudo bash ...)" >&2
  exit 1
fi

log() { echo "install-relay: $*"; }

# --- legacy iptables cleanup -------------------------------------------------
# Older releases added zping-tagged rules plus tun1 forwarding/NAT, some
# without a comment. Remove every rule that mentions zping, tun1, the old
# 10.99.0.0/24 tunnel subnet, or the old blanket MASQUERADE on the egress NIC.
# Docker rules and anything else on the host are left untouched.
purge_legacy_firewall() {
  local table egress
  egress="$(egress_nic || true)"
  for table in filter nat mangle raw; do
    iptables-save -t "$table" 2>/dev/null | awk -v e="$egress" '
      /^-A / {
        line = $0
        old_masq = (line ~ /^-A POSTROUTING / && line ~ /-j MASQUERADE/ && e != "" && line ~ ("-o " e " "))
        if (line ~ /zping/ || line ~ /tun1/ || line ~ /10\.99\.0\.0\/24/ ||
            line ~ /--to-port 44354/ || old_masq)
          print substr(line, 4)
      }' | while read -r chain rest; do
        [ -n "$chain" ] || continue
        # shellcheck disable=SC2086
        iptables -t "$table" -D "$chain" $rest 2>/dev/null || true
      done || true
  done
}

purge_legacy_network() {
  ip link show tun1 >/dev/null 2>&1 && ip link del tun1 2>/dev/null || true
  ip link show CloudflareWARP >/dev/null 2>&1 && ip link del CloudflareWARP 2>/dev/null || true
  ip link show warp0 >/dev/null 2>&1 && ip link del warp0 2>/dev/null || true
}

# Old docs asked users to allow all traffic on the now-deleted TUN device.
# Those ufw rules are inert but confuse `ufw status`; remove both families.
purge_legacy_ufw() {
  command -v ufw >/dev/null 2>&1 || return 0
  ufw status 2>/dev/null | grep -q "^Status: active" || return 0
  ufw --force delete allow in on tun1 >/dev/null 2>&1 || true
}

# Stop, disable and remove Cloudflare WARP if it is present. The relay no
# longer needs it, and a half-working warp-svc only causes DNS surprises.
purge_warp() {
  systemctl stop warp-svc >/dev/null 2>&1 || true
  systemctl disable warp-svc >/dev/null 2>&1 || true
  if command -v dpkg >/dev/null 2>&1 && dpkg -s cloudflare-warp >/dev/null 2>&1; then
    DEBIAN_FRONTEND=noninteractive apt-get purge -y cloudflare-warp >/dev/null 2>&1 || true
    log "purged cloudflare-warp (apt)"
  elif command -v rpm >/dev/null 2>&1 && rpm -q cloudflare-warp >/dev/null 2>&1; then
    rpm -e cloudflare-warp >/dev/null 2>&1 || true
    log "purged cloudflare-warp (rpm)"
  fi
  rm -rf /var/lib/cloudflare-warp /etc/cloudflare-warp 2>/dev/null || true
}

# Geo/WARP data left by old builds (geosite.dat, warp-domains.txt, ...).
purge_legacy_data() {
  rm -rf "$LEGACY_CONF_DIR" 2>/dev/null || true
  rm -f /etc/zping-relay/geo/*.dat /etc/zping-relay/*.dat 2>/dev/null || true
  rm -f /etc/zping-relay/warp-domains.txt 2>/dev/null || true
  rm -f /usr/local/share/zping-relay/*.dat 2>/dev/null || true
}

egress_nic() {
  ip route get 1.1.1.1 2>/dev/null | awk '{for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit }}'
}

# --- uninstall ---------------------------------------------------------------
if [ "$UNINSTALL" = "yes" ]; then
  log "uninstalling"
  systemctl stop "$UNIT_NAME" 2>/dev/null || true
  systemctl disable "$UNIT_NAME" 2>/dev/null || true
  rm -f "/etc/systemd/system/$UNIT_NAME.service" "$CONF_PATH" "$SYSCTL_FILE" "$TUN_SCRIPT"
  systemctl daemon-reload
  purge_legacy_firewall
  purge_legacy_network
  purge_legacy_ufw
  log "done (the $BIN_PATH binary was left in place; remove it manually if wanted)"
  exit 0
fi

# --- install -----------------------------------------------------------------
if [ -z "$SECRET" ]; then
  echo "install-relay: --secret <token> is required (must match the client's relay token)" >&2
  exit 2
fi
for p in "$PORT" "$STUN_PORT" "$DNS53_PORT"; do
  case "$p" in (*[!0-9]* | "") echo "install-relay: bad port '$p'" >&2; exit 2 ;; esac
done

# 1. binary
if [ -n "$BINARY" ]; then
  [ -x "$BINARY" ] || { echo "install-relay: --binary '$BINARY' not found" >&2; exit 1; }
  install -m 0755 "$BINARY" "$BIN_PATH"
  log "installed binary from $BINARY"
else
  log "downloading $RELEASES/zping-relay-linux-x86_64"
  TMP="$(mktemp)"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL -o "$TMP" "$RELEASES/zping-relay-linux-x86_64"
  else
    wget -qO "$TMP" "$RELEASES/zping-relay-linux-x86_64"
  fi
  install -m 0755 "$TMP" "$BIN_PATH"
  rm -f "$TMP"
  log "installed $BIN_PATH"
fi
"$BIN_PATH" --help >/dev/null || { echo "install-relay: binary is not runnable on this host" >&2; exit 1; }

# 2. remove everything the old TUN/WARP design left behind
purge_warp
purge_legacy_data
purge_legacy_network
purge_legacy_firewall
purge_legacy_ufw
rm -f "$SYSCTL_FILE" "$TUN_SCRIPT"
log "purged legacy WARP, Geo, TUN and iptables state"

# 3. config (root-only, never in the unit file itself)
cat > "$CONF_PATH" <<EOF
# zping relay ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â managed by install-relay.sh
PLG_PORT=$PORT
PLG_STUN_PORT=$STUN_PORT
PLG_DNS_PORT=$DNS53_PORT
PLG_MTU=$MTU
PLG_TOKEN=$SECRET
RELAY_AUTH_SECRET=$RELAY_AUTH_SECRET
EOF
chmod 0600 "$CONF_PATH"
log "wrote $CONF_PATH"

# 4. free UDP/53 if systemd-resolved owns it (its stub binds 127.0.0.53:53)
if [ "$DNS53_PORT" = "53" ] && systemctl is-active --quiet systemd-resolved 2>/dev/null; then
  mkdir -p /etc/systemd/resolved.conf.d
  cat > /etc/systemd/resolved.conf.d/99-zping.conf <<'EOF'
# zping relay binds UDP/53 directly.
[Resolve]
DNSStubListener=no
EOF
  systemctl restart systemd-resolved 2>/dev/null || true
  log "disabled systemd-resolved stub listener so the relay can bind UDP/53"
fi

# 5. systemd unit – a single userspace process, no helper scripts
cat > "/etc/systemd/system/$UNIT_NAME.service" <<EOF
[Unit]
Description=zping Game Server Relay (userspace forwarder)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
EnvironmentFile=$CONF_PATH
ExecStart=$BIN_PATH --port \${PLG_PORT} --stun-port \${PLG_STUN_PORT} --dns-port \${PLG_DNS_PORT} --token \${PLG_TOKEN} --stats 60 --mtu \${PLG_MTU}
Environment=RELAY_AUTH_SECRET=\${RELAY_AUTH_SECRET}
Restart=always
RestartSec=2
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable "$UNIT_NAME" >/dev/null 2>&1
systemctl restart "$UNIT_NAME"
log "service $UNIT_NAME running (restart=always)"

# 6. firewall: only SSH + the relay UDP ports, no NAT/FORWARD at all
if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
  ufw allow 22/tcp >/dev/null 2>&1 || true
  ufw allow "$STUN_PORT"/udp >/dev/null 2>&1 || true
  ufw allow "$PORT"/udp >/dev/null 2>&1 || true
  [ "$DNS53_PORT" = "0" ] || ufw allow "$DNS53_PORT"/udp >/dev/null 2>&1 || true
  ufw allow 27000:30000/udp >/dev/null 2>&1 || true
  log "opened SSH and UDP $STUN_PORT/$PORT/$DNS53_PORT + 27000:30000/udp via ufw"
else
  ensure_input() { # ensure_input <proto> <port>
    local proto="$1" port="$2"
    iptables -C INPUT -p "$proto" --dport "$port" -j ACCEPT 2>/dev/null && return 0
    iptables -I INPUT 1 -p "$proto" --dport "$port" -j ACCEPT \
      -m comment --comment "$RULE_TAG" 2>/dev/null || true
  }
  ensure_input tcp 22
  ensure_input udp "$STUN_PORT"
  ensure_input udp "$PORT"
  [ "$DNS53_PORT" = "0" ] || ensure_input udp "$DNS53_PORT"
  iptables -C INPUT -p udp --dport 27000:30000 -j ACCEPT 2>/dev/null \
    || iptables -I INPUT 1 -p udp --dport 27000:30000 -j ACCEPT \
         -m comment --comment "$RULE_TAG" 2>/dev/null || true
  iptables -C INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT 2>/dev/null \
    || iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT \
         -m comment --comment "$RULE_TAG" 2>/dev/null || true
  log "opened SSH and UDP $STUN_PORT/$PORT/$DNS53_PORT + 25000:30000/udp via iptables INPUT"
fi

log "all set – userspace forwarding, no TUN and no NAT:"
log "  port=$PORT stun=$STUN_PORT dns=$DNS53_PORT mtu=$MTU"
log "  dynamic lane pool: 27000-30000/udp (3-5 ports per session)"
systemctl --no-pager status "$UNIT_NAME" | head -5 || true
