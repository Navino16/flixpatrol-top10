#!/usr/bin/env bash
# Patch the ncc bundle so pkg can detect impit's native bindings
set -euo pipefail

BUNDLE="build/tmp/index.js"

# Rewrite impit native-binding requires so pkg can statically detect them.
# ncc emits `require(__nccwpck_require__.ab + "impit-node.X.node")` which pkg's
# static analyzer cannot resolve, so the .node files are never extracted at runtime.
# Replacing the dynamic concat with a string literal lets pkg detect the native module
# and trigger its automatic extract-to-tmpdir flow.
sed -i -E 's|require\(__nccwpck_require__\.ab \+ "(impit-node\.[a-zA-Z0-9_.-]+\.node)"\)|require("./\1")|g' "$BUNDLE"
