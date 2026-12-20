# LuCI SNAT validation upstream review — 2026-12-20

## Finding

The upstream [openwrt/luci pull request #9130](https://github.com/openwrt/luci/pull/9130) is still open against `master`, not merged. It adjusts LuCI's SNAT/NAT form validation so a stale SNAT address does not block changing the action to Masquerade, and clarifies the destination badge when no source zone is selected. The PR reports testing on an OpenWrt snapshot (r37189) with LuCI 26.284.

## Applicability to this field kit

This is a possible future LuCI usability improvement for custom SNAT/NAT entries. It does not change router forwarding policy by itself and does not address WAN DHCP, WireGuard, interface routing, or general zone masquerading. The R6080 project notes use zone masquerading and the scoped FireStick IPv4 WAN exceptions. There is no evidence that this pending UI change applies to those deployed rules or is backported to OpenWrt 25.12.2.

## Decision

Do not cherry-pick the open PR or replace router packages from a development branch. Recheck the PR only if it is merged or backported to a supported release and a future task needs custom SNAT actions. Keep router configuration changes tied to the installed release and a current backup.

## Source

- [PR #9130 and its upstream review status](https://github.com/openwrt/luci/pull/9130).
