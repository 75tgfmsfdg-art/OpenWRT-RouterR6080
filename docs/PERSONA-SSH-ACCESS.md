# Restricted Persona SSH access

This guide describes a narrowly scoped, read-only SSH identity for collecting R6080 diagnostics. It is optional and must not replace the router's normal administrator account.

## Security model

The dedicated key is restricted in Dropbear's `authorized_keys` entry with:

- A fixed forced command: `persona-r6080-audit-v1`.
- No interactive shell or PTY.
- No TCP port forwarding.
- No agent forwarding.
- No X11 forwarding.

The dispatcher accepts only the exact fixed command and runs a short allowlist of read-only system, route, WireGuard, storage, and package-status checks. It does not edit UCI configuration, restart services, install packages, or expose a network listener.

The installer:

- Requires an already-authenticated root shell.
- Accepts one RSA OpenSSH public-key line from a local file; no key is embedded in this repository.
- Checks the key format, dispatcher source, and available overlay space.
- Preserves existing `authorized_keys` and dispatcher files under `/root/persona-r6080-backups`.
- Adds the restricted key idempotently and verifies the installed files.
- Does not restart Dropbear or interrupt existing sessions.

## Deployment

1. Create a dedicated RSA key pair on the trusted administration workstation. Keep the private key outside the repository and protect it with a passphrase.
2. Copy only the public-key file and the two scripts to the router using an already-authenticated administrator session. Example router-side paths:

   - `/root/persona-r6080-audit.pub`
   - `/root/persona_r6080_dispatcher.sh`
   - `/root/install_persona_r6080_key.sh`

3. Review the files on the router, then run:

   ```sh
   sh /root/install_persona_r6080_key.sh \
     /root/persona-r6080-audit.pub \
     /root/persona_r6080_dispatcher.sh
   ```

4. From the trusted workstation, test the forced command:

   ```sh
   ssh -i ~/.ssh/persona-r6080-audit \
     -o IdentitiesOnly=yes \
     -o BatchMode=yes \
     root@<router-host> persona-r6080-audit-v1
   ```

5. Confirm that the command returns only the bounded audit sections and that an ordinary shell request is denied.

If key authentication fails, do not weaken SSH algorithms, enable password login, or change firewall exposure to make the key work. Diagnose compatibility from an existing authenticated administrator session first.

## Rollback

From an existing authenticated administrator session:

1. Remove the exact line marked `Persona-R6080-restricted-audit` from `/etc/dropbear/authorized_keys`.
2. Restore a prior `authorized_keys` or dispatcher backup from `/root/persona-r6080-backups` if needed.
3. Verify the dedicated key no longer authenticates.

The installer intentionally does not restart Dropbear. No service restart is required for the file-level rollback to take effect for new connections.

## Privacy

Never commit router exports, public or private SSH keys, local addresses, client identifiers, WireGuard peer data, or audit output. The repository's `private/` and `reports/` paths are excluded by `.gitignore`; keep live diagnostics there.
