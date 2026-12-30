#!/bin/sh
# Install a restricted RSA SSH key for read-only R6080 audits.
# Run only from an already-authenticated root/admin shell on the router.
set -eu
umask 077
set -f

PUBKEY_FILE="${1:-/root/persona-r6080-audit.pub}"
DISPATCHER_SOURCE="${2:-/root/persona_r6080_dispatcher.sh}"
AUTHORIZED_KEYS="/etc/dropbear/authorized_keys"
DISPATCHER="/usr/libexec/persona-r6080-dispatcher"
BACKUP_DIR="/root/persona-r6080-backups"
MARKER="Persona-R6080-restricted-audit"
EXPECTED_COMMAND="persona-r6080-audit-v1"

fail() {
    printf 'ERROR: %s\n' "$1" >&2
    exit 1
}

[ "$(id -u)" = "0" ] || fail "Run from an authenticated root shell."
[ -f "$PUBKEY_FILE" ] && [ ! -L "$PUBKEY_FILE" ] || fail "Public-key file must be a regular, non-symlink file."
[ -f "$DISPATCHER_SOURCE" ] && [ ! -L "$DISPATCHER_SOURCE" ] || fail "Dispatcher source must be a regular, non-symlink file."
[ -s "$PUBKEY_FILE" ] || fail "Public-key file is empty."
[ "$(wc -c < "$PUBKEY_FILE")" -le 4096 ] || fail "Public-key file exceeds 4 KiB."
[ "$(wc -l < "$PUBKEY_FILE")" -le 1 ] || fail "Provide exactly one OpenSSH public-key line."
[ "$(wc -c < "$DISPATCHER_SOURCE")" -le 8192 ] || fail "Dispatcher source exceeds 8 KiB."
grep -Fq "$EXPECTED_COMMAND" "$DISPATCHER_SOURCE" || fail "Dispatcher does not contain the expected fixed command."

KEY_LINE=$(sed -n '1p' "$PUBKEY_FILE")
[ -n "$KEY_LINE" ] || fail "Public-key line is empty."
set -- $KEY_LINE
[ "$#" -ge 2 ] || fail "Malformed OpenSSH public key."
[ "$1" = "ssh-rsa" ] || fail "This installer accepts RSA public keys only."
PUBKEY_BLOB=$2
case "$PUBKEY_BLOB" in
    *[!A-Za-z0-9+/=]*) fail "Public-key blob contains invalid base64 characters." ;;
esac
printf '%s' "$PUBKEY_BLOB" | base64 -d >/dev/null 2>&1 || fail "Public-key blob is not valid base64."

AVAILABLE_KB=$(df -Pk /overlay | awk 'NR == 2 { print $4 }')
case "$AVAILABLE_KB" in
    ''|*[!0-9]*) fail "Unable to determine overlay free space." ;;
esac
[ "$AVAILABLE_KB" -ge 32 ] || fail "At least 32 KiB of overlay space is required."

[ ! -e "$AUTHORIZED_KEYS" ] || [ -f "$AUTHORIZED_KEYS" ] || fail "authorized_keys exists but is not a regular file."
[ ! -L "$AUTHORIZED_KEYS" ] || fail "Refusing a symlinked authorized_keys file."
[ ! -e "$DISPATCHER" ] || [ -f "$DISPATCHER" ] || fail "Dispatcher destination exists but is not a regular file."
[ ! -L "$DISPATCHER" ] || fail "Refusing a symlinked dispatcher destination."

mkdir -p /etc/dropbear /usr/libexec "$BACKUP_DIR"
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
if [ -f "$AUTHORIZED_KEYS" ]; then
    cp -p "$AUTHORIZED_KEYS" "$BACKUP_DIR/authorized_keys.$STAMP.bak"
fi
if [ -f "$DISPATCHER" ] && ! cmp -s "$DISPATCHER" "$DISPATCHER_SOURCE"; then
    cp -p "$DISPATCHER" "$BACKUP_DIR/dispatcher.$STAMP.bak"
fi

AUTHORIZED_LINE="command=\"$DISPATCHER\",no-port-forwarding,no-agent-forwarding,no-X11-forwarding,no-pty ssh-rsa $PUBKEY_BLOB $MARKER"
if [ -f "$AUTHORIZED_KEYS" ] && grep -Fq "$MARKER" "$AUTHORIZED_KEYS"; then
    grep -Fqx "$AUTHORIZED_LINE" "$AUTHORIZED_KEYS" || fail "A different key already uses this marker; refusing to overwrite it."
fi

# Install and verify the fixed dispatcher before authorizing the key.
TMP_DISPATCHER="$DISPATCHER.tmp.$$"
cp "$DISPATCHER_SOURCE" "$TMP_DISPATCHER"
chmod 700 "$TMP_DISPATCHER"
mv -f "$TMP_DISPATCHER" "$DISPATCHER"
[ -x "$DISPATCHER" ] || fail "Dispatcher executable verification failed."

if [ ! -f "$AUTHORIZED_KEYS" ]; then
    : > "$AUTHORIZED_KEYS"
fi
if ! grep -Fqx "$AUTHORIZED_LINE" "$AUTHORIZED_KEYS"; then
    printf '%s\n' "$AUTHORIZED_LINE" >> "$AUTHORIZED_KEYS"
fi
chmod 600 "$AUTHORIZED_KEYS"
grep -Fqx "$AUTHORIZED_LINE" "$AUTHORIZED_KEYS" || fail "Authorized-key verification failed."

printf '%s\n' "Installed restricted Persona R6080 audit key."
printf '%s\n' "Forced command: $EXPECTED_COMMAND"
printf '%s\n' "Backups: $BACKUP_DIR"
printf '%s\n' "Dropbear was not restarted; existing sessions were not interrupted."
printf '%s\n' "No shell, PTY, agent forwarding, X11 forwarding, or TCP port forwarding is allowed."
