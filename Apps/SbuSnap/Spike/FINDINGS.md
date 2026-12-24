# Sbu Snap sandbox spike: findings

Question: can a sandboxed build with the Accessibility permission move another app's window?

**Answer on 24/12/2026: no.** Sbu Snap ships with the sandbox off, hardened runtime on, Developer ID only (ADR-0022).

## What the spike is

`Apps/SbuSnap/Spike/` is a SwiftPM package outside the SbuSnap XcodeGen target. Throwaway.

- `SpikeWindow`: opens one titled window, "Sbu Snap spike window", and prints its pid. It is the only window the spike moves.
- `SnapSpike perms | prompt | move <pid>`: prints whether it runs in a sandbox container and `AXIsProcessTrusted()`; `move` reads the first window of `<pid>`, shifts it by 40 pt, sizes it 600×400 and reads the frame back.
- `./run.sh [perms|prompt|move]`: builds, wraps the same `SnapSpike` binary in two ad hoc signed bundles, `SnapSpikeSandboxed.app` (`com.apple.security.app-sandbox`, hardened runtime) and `SnapSpikePlain.app` (hardened runtime only), opens `SpikeWindow` and runs both.

Only documented API: `AXIsProcessTrusted`, `AXUIElementCreateApplication`, `AXUIElementCopyAttributeValue`, `AXUIElementSetAttributeValue` with `kAXWindowsAttribute`, `kAXPositionAttribute`, `kAXSizeAttribute`.

## What ran

macOS 27.2.1 (26B131), Xcode 27.2, two 1920×1080 displays. No Mac with macOS 15 was available: the deployment target stays 15, the answer was measured on 27.

```
== SnapSpikeSandboxed
sandbox container: dev.sbu.snap.spike.sandboxed
home: /Users/…/Library/Containers/dev.sbu.snap.spike.sandboxed/Data
AXIsProcessTrusted: true
read windows: AXError -25204
RESULT: cannot read the other app's windows
== SnapSpikePlain
sandbox container: none (not sandboxed)
AXIsProcessTrusted: true
read windows: AXError 0
set position: AXError 0  set size: AXError 0
before (200.0, 432.0) after (240.0, 472.0) (600.0, 400.0)
RESULT: moved and resized
```

Same binary, same permission, same target window: with the sandbox the first Accessibility read of the other app fails with `kAXErrorCannotComplete` (-25204); without it the window moves and resizes.

## Limit of the measurement

Both bundles were started from a terminal that already has Accessibility, so they inherit its permission (`AXIsProcessTrusted: true` in both). Nobody was at the Mac to add the sandboxed bundle itself to the Accessibility list. To close this by hand:

1. `./run.sh prompt`, then switch on `SnapSpikeSandboxed` in System Settings → Privacy & Security → Accessibility.
2. `.build/release/SpikeWindow &` and note the pid it prints.
3. `open .build/SnapSpikeSandboxed.app --stdout /tmp/spike.txt --args move <pid>`; read `/tmp/spike.txt`.

If step 3 says "moved and resized", the sandbox works when the permission belongs to the bundle, and the Mac App Store route reopens (ADR-0024): switch `com.apple.security.app-sandbox` on in `project.yml`, nothing else changes.

## Why three paid window managers are on the Mac App Store

Not verified, and not needed for the decision: their listings date from 2011, before the sandbox became mandatory for new Mac App Store apps (June 2012); apps already on the Store could keep shipping updates without it.
