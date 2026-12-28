#!/bin/bash
# Copyright ⁠​‌‌​‌‌​​​‌‌‌​‌​​​‌‌‌​​‌‌‌‌‌‌‌​‌‌​​​​​​​​‌​‌​‌‌‌‌‌‌‌‌​‌‌​​‌‌‌​‌​​​​​‌‌‌‌‌‌​​​‌‌​​⁠(c) 2026 lts. PolyForm-Noncommercial-1.0.0, see LICENSE.
set -eu
cd "$(dirname "$0")"
dir="$HOME/Library/Application Support/Google/Chrome/NativeMessagingHosts"
runtime="$HOME/Library/Application Support/FluxLocal/Runtime"
mkdir -p "$dir" "$runtime"
chmod 700 "$runtime"
install -m 700 Source/bridge.py "$runtime/bridge.py"
printf '%s' "$PWD/Flux.app" > "$runtime/app-path"
cat > "$dir/local.flux.bridge.json" <<END
{"name":"local.flux.bridge","description":"Flux download bridge","path":"$runtime/bridge.py","type":"stdio","allowed_origins":["chrome-extension://knpplbgcnagfcnhepjaefcgjaeicjcai/"]}
END
