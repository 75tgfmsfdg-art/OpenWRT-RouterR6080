#!/bin/sh
# Restricted, read-only audit dispatcher for a Netgear R6080 running OpenWrt.
# Installed as the forced command for a dedicated audit-only SSH key.
set -eu
umask 077

EXPECTED_COMMAND="persona-r6080-audit-v1"
if [ "${SSH_ORIGINAL_COMMAND:-}" != "$EXPECTED_COMMAND" ]; then
    printf '%s\n' "Denied: this key only permits $EXPECTED_COMMAND." >&2
    exit 126
fi

run_section() {
    label=$1
    shift
    printf '\n=== %s ===\n' "$label"
    if [ -x "$1" ] || command -v "$1" >/dev/null 2>&1; then
        if "$@" 2>&1; then
            rc=0
        else
            rc=$?
        fi
    else
        printf '%s\n' "not_available"
        rc=127
    fi
    printf 'exit_code=%s\n' "$rc"
}

printf '%s\n' "Persona R6080 restricted audit v1"
printf '%s\n' "Read-only: no configuration changes, service restarts, or package operations."

run_section "system_board" ubus call system board
run_section "openwrt_release" cat /etc/openwrt_release
run_section "kernel" uname -a
run_section "uptime" uptime
run_section "memory" free
run_section "overlay" df -h /overlay
run_section "interfaces" ip -brief address show
run_section "ipv4_rules" ip -4 rule show
run_section "ipv4_routes_all_tables" ip -4 route show table all
run_section "wireguard_interface_status" ubus call network.interface.WireguardVPN status
run_section "wireguard_latest_handshakes" wg show WireguardVPN latest-handshakes
run_section "wireguard_transfer" wg show WireguardVPN transfer
run_section "package_updates_available" apk list --upgradable

exit 0
