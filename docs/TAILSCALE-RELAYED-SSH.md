# Remote OpenWrt SSH through a private Tailscale relay

This guide lets an owner reach a router's SSH service while away from home. A trusted, always-on computer on the home LAN relays one TCP port through Tailscale. It does not publish router SSH to the public internet or enable Tailscale Funnel.

## Requirements

- A supported Tailscale client on the home relay and the remote owner device, signed into the same tailnet.
- A home relay that stays powered on, connected to the internet, and able to reach the router's LAN SSH address.
- OpenWrt SSH already enabled on the LAN and a tested owner authentication method.
- Tailnet access rules that restrict the relay endpoint to owner-controlled devices.

If the home relay is off or disconnected, the relay path is unavailable. For direct access while the relay is off, a separately secured subnet router could advertise only the router's management address (for example, a single `/32`), but that requires IP forwarding, route approval, and a separate firewall/ACL review. Do not advertise the whole home network unless it is truly needed.

## Configure a narrow TCP relay

On the home relay, first confirm the router's actual LAN IP and SSH port from the router's own settings. Do not assume a default address.

Windows PowerShell (if Tailscale is installed in the default location):

```powershell
$RouterLanIp = "<router-lan-ip>"
& "$env:ProgramFiles\Tailscale\tailscale.exe" serve status
& "$env:ProgramFiles\Tailscale\tailscale.exe" serve --bg --tcp=2222 "tcp://${RouterLanIp}:22"
& "$env:ProgramFiles\Tailscale\tailscale.exe" serve status
```

On Linux or macOS, use the installed CLI with the same subcommands:

```sh
ROUTER_LAN_IP="<router-lan-ip>"
sudo tailscale serve status
sudo tailscale serve --bg --tcp=2222 "tcp://${ROUTER_LAN_IP}:22"
sudo tailscale serve status
```

Check that the status shows one TCP forwarder on the relay's tailnet address targeting only the router's SSH port. Do not run `tailscale funnel` for router management. Tailscale Serve access follows tailnet ACLs.

## Connect from the owner device

Install and sign in to Tailscale on the remote Windows, macOS, or Linux device. On Android, Termux can provide an OpenSSH client (`pkg install openssh`); on iOS, use a maintained SSH client that supports Tailscale connectivity.

Create a separate Ed25519 SSH key on that device and protect it with a passphrase. Keep the private key on the device. Add only the public key to the router using an already authenticated local router session; do not copy private keys or router exports into this repository. Keep the router's existing authentication working until the new key is verified.

From an authenticated local path, record the router's SSH host-key fingerprint. Through the relay, obtain the presented key and compare its SHA-256 fingerprint to that trusted local fingerprint before accepting it. Do not disable host-key checking to make a connection work.

Connect using the relay's Tailscale IP or tailnet DNS name:

```sh
ssh -p 2222 -i ~/.ssh/openwrt_owner root@<relay-tailnet-ip>
```

Use the equivalent private-key path for your client OS. The SSH username is the router account you intentionally enabled. Keep the relay endpoint and router account owner-only, and revoke the router's specific public-key line if the phone or computer is lost.

## Remove the relay

Windows PowerShell:

```powershell
& "$env:ProgramFiles\Tailscale\tailscale.exe" serve --tcp=2222 off
```

Linux/macOS:

```sh
sudo tailscale serve --tcp=2222 off
```

Check `tailscale serve status` afterward and make sure unrelated Serve endpoints remain as intended.

## References

- [Tailscale Serve CLI](https://tailscale.com/docs/reference/tailscale-cli/serve)
- [Tailscale Serve access controls](https://tailscale.com/docs/features/tailscale-serve)
- [Tailscale subnet routers for Windows](https://tailscale.com/docs/features/subnet-routers?tab=windows)
- [OpenWrt SSH documentation](https://openwrt.org/docs/guide-user/security/dropbear.public-key.auth)
