# Changelog

## v0.4.0-alpha — Windows tray and safer switching (pre-release)

- Choose a named source from the Windows notification area. Use Hide to tray to keep
  screen-hop running, or close the window to quit.
- View both sources side by side, refresh the current input, and distinguish an unverified
  last request from a monitor-confirmed input. Keyboard focus is visible throughout setup.
- Rescan for displays, go back a step, and save light or dark mode. Existing local setups
  and source names are preserved. New source names must be distinct.
- Check the monitor model as well as its handle and reject conflicting safety rules.
  Setup now requires consecutive observations of B and checks whether returning to A is allowed.
- Reuse verified switch results, clear stale history on conflicting reads, and stop retrying
  when there is insufficient time to verify another write.
- Refresh the dependency lockfile and replace the outdated YAML parser used by the monitor
  database. CI checks the locked dependencies against RustSec before publishing.

Exit the app and run the new installer on each PC. The Windows build is unsigned.
Real switching still depends on the monitor, GPU and cable. Keep the monitor button accessible.

## v0.3.2-alpha — source names and Windows app identity (pre-release)

### Added

- Source A and Source B can be renamed later in Settings without recapturing either monitor input.
  Saved names are trimmed, validated, persisted in the existing local configuration, and reflected
  immediately in the switch flyout.
- Added supplied screen-hop artwork to the native window title bar, taskbar, executable, Explorer,
  Start-menu shortcuts, installer, uninstaller, and Apps list.
- Added a multi-resolution Windows icon with 16, 20, 24, 32, 40, 48, 64, 128, and 256 px frames.

### Fixed

- Centered the switch glyph with its button label.
- Centered the light/dark glyphs and selected-theme checkmarks inside their buttons.

### Verification

- 72 automated tests pass across the workspace; formatting and strict Clippy are clean.
- Release application and installer builds complete successfully, and their extracted embedded
  icons match the intended 32 px frame exactly.

## v0.3.1-alpha — corrected first-run package (pre-release)

### Fixed

- Opens local setup cleanly when an exact retired LAN configuration is still on disk, without
  importing obsolete hosts or aliases into the new configuration.
- Keeps setup warnings and the green action button visible in short windows by scrolling the
  wizard body independently from its footer.
- Recommends the sole monitor with a recognizable model name and hides duplicate handles that
  cannot be addressed independently.

### Distribution

- Rebuilds the corrected local-switching code as a new prerelease. Use this package instead of the
  earlier `v0.3.0-alpha` installer, whose attached binary predates these first-run fixes.

## v0.3.0-alpha — local two-input reset (pre-release)

### Changed

- Refocused screen-hop on one local PC controlling one selected monitor with two captured inputs.
- Replaced peer routing, pairing, discovery, distributed ownership, presets, and network state with
  a versioned local configuration and guarded A/B source selection.
- Made normal startup open the real local product; design preview is now explicit.
- Replaced the multi-PC interface with a compact toggle, explicit source selection, and guided
  one-PC round-trip setup.
- Recognize retired LAN configuration as an upgrade case so first-run local setup opens cleanly
  without trusting obsolete peer or alias values.
- Keep setup warnings and actions visible with a scrollable wizard body, identify the sole named
  monitor as the best match, and hide duplicate handles that cannot be addressed independently.

### Removed

- LAN sockets and mDNS discovery.
- Mesh secrets, peer identities, encryption/handshake code, lease locks, and replicated ownership.
- Peer, partition, stranded-peer, desk-map, and multi-monitor preset surfaces.
- The packaged raw-input writer and legacy two-PC diagnostic flow.

### Safety

- The backend accepts only Source A or Source B and resolves those slots to two distinct,
  locally observed `u16` values at the actuation boundary.
- Incomplete, corrupt, duplicate, out-of-range, or blocked configuration fails closed.
- Inactive-input read failure no longer prevents a return write when the monitor handle remains
  available; accepted writes with unavailable read-back remain explicitly inconclusive.
- Hardware addressing uses the backend's unique local handle rather than collapsing identical
  displays onto a fingerprint; model-wide quirks are applied separately.
- Invalid local/user quirk files disable writes instead of silently dropping safety restrictions.

### Verification

- 70 automated tests pass across the workspace; formatting, strict Clippy, and all-target builds
  are clean.
- The guarded one-PC round trip still depends on the monitor accepting DDC/CI commands while its
  other input is visible, so each setup must complete the guided hardware compatibility test.

## v0.2.0-alpha — safer live controls and multi-peer resilience (pre-release)

### Added
- **Capability-aware switching.** Read-only, offline, and non-actuating peers are disabled in the
  live tray and switch requests are rechecked before they enter the mesh.
- **Multi-peer ownership convergence.** Positive ownership facts are replayed during sync so a
  third PC, or a PC returning after an outage, catches up without changing the established DDC
  actuation path.
- **Multi-adapter discovery.** A peer can advertise several LAN/VPN addresses; re-resolution and
  removal now replace stale endpoints instead of accumulating them forever.

### Fixed
- Long peer names are constrained and elided inside the segmented control instead of painting over
  adjacent PCs or outside the flyout.
- Live/read-only startup paths no longer expose simulated switches, fake preset success, or
  developer navigation; incomplete surfaces are clearly marked and inert.
- Malformed configuration and bind/config-directory failures now fail closed without pretending a
  monitor switch succeeded.
- Network reply timing now covers the real actuation ceiling while remaining inside the mesh lease,
  and equal-timestamp ownership conflicts converge deterministically.
- First-run pairing rejects whitespace-only secrets with visible feedback.

### Verification
- 152 automated tests pass across the workspace; formatting and strict Clippy checks are clean.
- The existing two-PC pull-to-self DDC sequence is unchanged. This release still needs broader
  real-hardware coverage beyond the previously verified AOC 27P2DG5 setup.

## v0.1.1-alpha — no more stray console window (pre-release)

### Fixed
- **No more stray console window.** The app is now built for the Windows GUI subsystem, so
  launching it (Start menu, autostart, installer's "launch now") no longer opens a terminal
  window whose closing killed the app. CLI modes (`--monitors`, `--calibrate`) still print when
  run from a terminal — the process re-attaches to the parent console at startup.

## v0.1.0-alpha — first agent build (pre-release)

> ⚠️ **Pre-release / alpha.** The core feature is **verified working on real hardware**: a tray click
> moves a shared monitor between two PCs, both directions, over the LAN mesh (validated on an AOC
> 27P2DG5 across a laptop/HDMI + desktop/DisplayPort). That's **one panel on one setup** so far —
> broader hardware coverage, the in-window onboarding wizard, and the items below are still in
> progress. For testers and contributors; not yet production-hardened.

### Added
- **Live agent** (`screenhop-ui --live`): joins the LAN mesh and routes a tray click into a real
  DDC/CI input switch (pull-to-self), with discovery (mDNS + manual hosts), per-monitor lease
  locking, and a tray driven by live mesh state (in-flight feedback, ownership, degraded).
- **First-run pairing in the window**: on first launch with no mesh secret, the onboarding wizard
  opens; typing a shared passphrase pairs this PC (saved as the `mesh-secret`) and relaunches into
  the live mesh — no hand-created file required. (Wizard Steps 2–4 are still design-only.)
- **Calibration** (`screenhop-ui --calibrate`): learns and persists this PC's input value per panel.
- **Persistence**: per-user config directory with atomic writes — identity, mesh secret, TOFU pins,
  calibration, labels, config.
- **Reconcile sweep**: periodically re-reads each panel's live `0x60` and corrects ownership after an
  external OSD-button change.
- **No-admin Windows installer** (Inno Setup) with opt-in per-user autostart and clean uninstall.
- **Encrypted LAN mesh**: XChaCha20-Poly1305 + Argon2id group key, Ed25519 trust-on-first-use
  pinning, replay/sequence guards. LAN-only.
- **Orchestration**: named presets (best-effort, partial-failure surfaced), blind-point warning,
  stranded + DDC-disabled states, partition guard.
- **Soft-brick guard** with a property test; measurement/soak harness skeleton.
- CI (build / test / clippy / fmt on stable + binaries + installer, all with SHA-256), MIT
  license, and contributor + security docs.

### Known limitations / not yet done
- **Verified on one panel / one 2-PC setup so far** — needs broader hardware coverage.
- Monitors behind a **USB-C hub/dock** that hides EDID need a `monitor_aliases` entry (see
  `--monitors`); a panel whose identified handle is read-only on one PC may need the alias too.
- In-window onboarding wizard is **partial**: Step 1 pairing works (first run → type a shared
  passphrase → paired, no file needed); the rest (monitor probe, calibrate, names) is still
  design-only — use `--calibrate` for calibration for now.
- No active-console-session guard yet — don't rely on it over RDP or a locked screen (D11).
- `WM_DISPLAYCHANGE` hook not wired (the periodic sweep covers external changes within ~4 s).
- Secrets stored in plaintext on disk (OS-keystore / DPAPI wrapping is a follow-up).
- Binaries are **unsigned** (SHA-256 sums are published instead).

See [docs/REMAINING-CHECKLIST.md](docs/REMAINING-CHECKLIST.md) for the full status, and
[installer/README.md](installer/README.md) to install + run.
