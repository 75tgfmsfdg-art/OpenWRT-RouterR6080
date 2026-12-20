# LuCI WireGuard and SNAT upstream review — 2026-12-20

## Merged WireGuard change

The upstream [LuCI pull request #9548](https://github.com/openwrt/luci/pull/9548) merged into `master` on 2026-12-18. It fixes re-import of an existing WireGuard peer whose public key matches. Previously, import could delete and recreate that peer, losing local UCI values such as `disabled`, `route_allowed_ips`, and the description. The merged change reuses the existing UCI peer, updates imported fields, and clears stale imported fields omitted by the new config.

Upstream reports testing with an OpenWrt 25.12.5 x86/64 QEMU system by overlaying the baseline and candidate LuCI JavaScript and verifying UCI state, kernel peer state, routes, and ESLint. That is useful evidence for the code change, but it is not an R6080 test.

### R6080 decision

This is relevant if a WireGuard peer configuration is re-imported through LuCI. It does not alter the router by itself, repair WAN connectivity, or prove that the currently installed R6080 LuCI package contains the merged commit. The project records last identify OpenWrt 25.12.2 and a LuCI package build from before the merge window. A package version string alone does not prove commit inclusion.

Before re-importing any peer, verify the installed `luci-proto-wireguard` package actually contains commit `e501fcf` or a backport. Preserve a current router backup. Do not replace LuCI from master just to obtain this fix.

## SNAT UI change still pending

The upstream [LuCI pull request #9130](https://github.com/openwrt/luci/pull/9130) remains open against `master`. It adjusts SNAT/NAT form validation so a stale SNAT address does not block changing the action to Masquerade, and clarifies the destination badge when no source zone is selected. The PR reports snapshot testing with LuCI 26.284.

This possible future UI improvement is separate from the merged WireGuard fix. It does not change router forwarding policy and is not a reason to use an unmerged development branch.

## Sources

- [LuCI PR #9548 — preserve peer settings on re-import](https://github.com/openwrt/luci/pull/9548).
- [LuCI PR #9130 — SNAT/NAT action validation](https://github.com/openwrt/luci/pull/9130).
