# R6080 firmware readiness — OpenWrt 25.12.7

**Purpose:** Pre-upgrade checklist. This document does not establish that any particular router is ready to flash.

## Release status

OpenWrt 25.12.7 is the current recommended stable release in the 25.12 series, released 2026-12-20. The release fixes a critical unauthenticated command-execution vulnerability in `uhttpd` and additional issues in core network services. Updating from 25.12.6 is security-relevant, but do not flash until the device-specific backup and recovery gates below pass.

Sources: [official 25.12.7 release notes](https://lists.openwrt.org/pipermail/openwrt-announce/2026-December/000092.html), [official downloads index](https://downloads.openwrt.org/), and [R6080 target image index](https://downloads.openwrt.org/releases/25.12.7/targets/ramips/mt76x8/).

## Exact R6080 sysupgrade image

- Model: NETGEAR R6080
- OpenWrt profile: `netgear,r6080`
- Target: `ramips/mt76x8`
- File: `openwrt-25.12.7-ramips-mt76x8-netgear_r6080-squashfs-sysupgrade.bin`
- Size: 6,095,115 bytes
- Official SHA-256: `23cab46c73d65d5de5bfb9bec249315394a2e9f9d1d856c8f507fdf753dcd325`

Before use, download the image to private local storage and rehash it against the official target index. A matching checksum verifies the file only; it does not prove the live router is ready for upgrade. Retain the previous firmware image as a rollback reference until the upgrade and all post-upgrade checks are complete.

## Required gates before applying

1. Confirm the physical model and hardware revision, then authenticate to the exact router and capture its current board/release, package list, and configuration.
2. Save a fresh protected backup, inspect it for network, firewall, DHCP, wireless, WireGuard, policy-routing rules, and nonstandard files, then checksum it.
3. Confirm the NMRP recovery path is available over direct Ethernet and retain the known-good current image.
4. Check overlay space and package compatibility. The R6080 has limited flash; avoid adding packages that do not fit.
5. Apply only in a separate maintenance window with stable power and a wired recovery host. Do not perform a remote-only flash.
6. After reboot, verify LAN/WAN, Wi-Fi, DNS, WireGuard handshakes, routes, firewall behavior, approved WAN exceptions, and a normal client that must remain on the VPN.

This checklist is guidance, not authorization to flash. Keep router exports, backups, keys, client identifiers, and audit output private.
