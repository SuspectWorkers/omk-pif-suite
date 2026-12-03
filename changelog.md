# OMK PIF Suite Changelog

## v1.8.5
- Added RKP `ProvisioningInfo` CBOR parser (`OID 1.3.6.1.4.1.11129.2.1.30`) in `common.sh` to extract `map[3]` manufacturer and `map[5][1]` approval status from live keyboxes.
- Added pre-zygote `post-fs-data.sh` sync so `ro.product.manufacturer` (and `ro.product.manufacturer_for_attestation` / `ro.product.vendor.manufacturer` on Android 14+) matches the active keybox `RKP map[3]` before `zygote` initializes `Build.MANUFACTURER`, eliminating TEE RKP manufacturer mismatch detections without creating runtime `Build` vs `libc` property inconsistencies.
- Updated Specter keybox selection to prefer `APPROVED` RKP entries over `NOT_APPROVED` ones while still falling back if needed.
- Added `/data/adb/omk_pif_sync_no_mfr_spoof` opt-out flag, WebUI toggle (`no_mfr_spoof`), and reboot-needed indicator when a newly installed keybox changes `RKP map[3]`.

## v1.8.4
- Automatically populates Oh My KeyMint `scoop` in `injector.toml` with all installed user apps (`pm list packages -3`, excluding root managers) while keeping `[filter]` `block_android_package = true` and `allow_unknown_package = false` intact so every user app receives the emulated locked-bootloader TEE.
- Updated boot sync (`service.sh`) to preserve working fingerprints and live keyboxes on reboot instead of overwriting them unconditionally.

## v1.8.3
- Fixed critical `mksh` dynamic variable scoping bug in `common.sh` (`_write_injector_main_enabled` / `toml_verify_injector_safe`) that prevented `[main].enabled = true` from being written to `/data/misc/keystore/omk/injector.toml`.
- Added atomic PID locking (`omk_action.lock.d`) in `action.sh` and single-flight/re-attach guards in WebUI (`app.js`) so two `action.sh` or verification runs cannot execute concurrently.
- Added `check_required_modules()` and WebUI detection for disabled `Oh My KeyMint` / `PlayIntegrityFork` modules or stopped OMK RPC socket, plus automatic recovery of `[main].enabled = true` and `spoofProvider = 0`.
- Fixed `_run_probe_once` so `Basic` reflects the actual Play Integrity response without false positives.

## v1.8.2
- Added `Basic` / `Device` / `Strong` status badges above the status pill on the `AUTO` screen with hierarchical checks.
- Smart skip in `AUTO` mode: skips updating keybox and fingerprint when all three Play Integrity checks already pass; replaces banned keyboxes or rotates fingerprints until all three pass otherwise.
- Added sequential green/red checkmark animations (`MEETS_BASIC_INTEGRITY`, `MEETS_DEVICE_INTEGRITY`, `MEETS_STRONG_INTEGRITY`) to the result overlay.
- Updated bilingual `README.md` / `README.ru.md`.

## v1.8.1
- Redesigned `AUTO` mode with a centered VPN-style animated power button reflecting live protection status (`ON` / `BASIC` / `AUTO`).
- Rewrote project documentation (`README.md` + `README.ru.md`) with a clean English/Russian switcher.

## v1.8.0
- Added module auto-update (`updateJson` + `update.json`).
- Renamed `Basic` mode to **`AUTO`** and simplified it to one centered full-action button (all manual tools moved cleanly to **`PRO`**).
- Added live human-readable step-by-step trace under the loading spinner during sync, keybox CRL checks, and fingerprint auto-selection.
- Fixed Google Play Integrity `-8` (`TOO_MANY_REQUESTS` / throttling) by resetting Play Store's local throttling window counters during cleanup and retrying automatically.
- Kept OMK `[filter]` safety guard, atomic config updates, and safe rollback in `uninstall.sh`.

## v1.7.0
- Added proprietary autonomous background Play Integrity verification system with daily quota guard.
- Added strict OMK `[filter]` safety validation and `uninstall.sh` rollback.
