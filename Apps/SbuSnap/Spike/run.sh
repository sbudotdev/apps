#!/bin/zsh
# Builds the spike, wraps the mover in two app bundles (sandboxed and not), opens the spike's own
# window and asks each bundle to move it. Usage: ./run.sh [perms|prompt|move]   (default move)
set -euo pipefail
cd "${0:A:h}"
ACTION=${1:-move}
swift build -c release --scratch-path .build >/dev/null
BIN=.build/release

bundle() { # name, bundle id, entitlements flag
  local app=.build/$1.app
  rm -rf $app && mkdir -p $app/Contents/MacOS
  cp $BIN/SnapSpike $app/Contents/MacOS/$1
  cat > $app/Contents/Info.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>$2</string>
  <key>CFBundleExecutable</key><string>$1</string>
  <key>CFBundleName</key><string>$1</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
</dict></plist>
PLIST
  codesign --force --sign - --options runtime ${=3} $app
}
bundle SnapSpikeSandboxed dev.sbu.snap.spike.sandboxed "--entitlements sandbox.entitlements"
bundle SnapSpikePlain dev.sbu.snap.spike.plain ""

if [[ $ACTION == move ]]; then
  $BIN/SpikeWindow > .build/window.pid &
  WINDOW=$!
  trap "kill $WINDOW" EXIT
  sleep 1
  ARGS=(move $(head -1 .build/window.pid))
else
  ARGS=($ACTION)
fi
for name in SnapSpikeSandboxed SnapSpikePlain; do
  echo "== $name"
  .build/$name.app/Contents/MacOS/$name $ARGS || true
done
