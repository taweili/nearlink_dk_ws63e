#!/usr/bin/env bash
#===============================================================================
# Install the examples/ directories into an FBB WS63 SDK checkout.
#
#   ./install.sh [SDK_SRC]
#
# SDK_SRC defaults to ~/Work/nearlink_dk_ws63e/sdk/src. Each example directory
# must contain a ".symbol" file with the Kconfig gate symbol that enables it.
# The script copies the directory into
#   <SDK_SRC>/application/samples/peripheral/<example>/
# and registers it in the peripheral CMakeLists.txt and Kconfig if needed.
# Re-running is safe (registration blocks are not duplicated).
# SPDX-License-Identifier: GPL-3.0-only
#===============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SDK_SRC="${1:-$HOME/Work/nearlink_dk_ws63e/sdk/src}"
PERIPH="$SDK_SRC/application/samples/peripheral"
CMAKE_FILE="$PERIPH/CMakeLists.txt"
KCONFIG_FILE="$PERIPH/Kconfig"

if [ ! -f "$SDK_SRC/build.py" ]; then
    echo "error: '$SDK_SRC' does not look like an FBB SDK src directory" >&2
    exit 1
fi
if [ ! -f "$CMAKE_FILE" ] || [ ! -f "$KCONFIG_FILE" ]; then
    echo "error: peripheral CMakeLists.txt/Kconfig not found under '$PERIPH'" >&2
    exit 1
fi

installed=0
for ex_dir in "$SCRIPT_DIR"/*/; do
    [ -d "$ex_dir" ] || continue
    # Repo layout uses "NN_name" ordering; the SDK sample directory drops the
    # numeric prefix (01_hello_world -> hello_world).
    name="$(basename "$ex_dir")"
    sample_name="$(printf '%s' "$name" | sed -E 's/^[0-9]+_//')"
    label="$(printf '%s' "$sample_name" | tr '_' ' ')"
    symbol_file="$ex_dir/.symbol"
    if [ ! -f "$symbol_file" ]; then
        echo "[skip] $name (no .symbol file)"
        continue
    fi
    symbol="$(tr -d '[:space:]' < "$symbol_file")"
    if [ -z "$symbol" ]; then
        echo "[skip] $name (empty .symbol)" >&2
        continue
    fi

    dest="$PERIPH/$sample_name"
    rm -rf "$dest"
    cp -r "$ex_dir" "$dest"
    rm -f "$dest/.symbol"
    echo "[copy] $name -> $dest"

    # --- CMakeLists.txt registration -------------------------------------
    # Must go BEFORE the final set(SOURCES ... PARENT_SCOPE): blocks appended
    # after that line are parsed, but their source file never reaches the
    # samples library.
    if ! grep -q "add_subdirectory_if_exist($sample_name)" "$CMAKE_FILE"; then
        SYMBOL="$symbol" SAMPLE_NAME="$sample_name" python3 - "$CMAKE_FILE" <<'PY'
import os
import sys
from pathlib import Path

path = Path(sys.argv[1])
symbol = os.environ["SYMBOL"]
name = os.environ["SAMPLE_NAME"]
text = path.read_text()
block = (
    f"\nif(DEFINED CONFIG_{symbol})\n"
    f"    add_subdirectory_if_exist({name})\n"
    f"endif()\n"
)
marker = 'set(SOURCES "${SOURCES}" PARENT_SCOPE)\n'
if marker in text:
    text = text.replace(marker, block + "\n" + marker, 1)
else:
    text += "\n" + block
path.write_text(text)
PY
        echo "[cmake] registered $sample_name"
    else
        echo "[cmake] already registered $sample_name"
    fi

    # --- Kconfig registration --------------------------------------------
    if ! grep -q "^config $symbol\$" "$KCONFIG_FILE"; then
        cat >> "$KCONFIG_FILE" <<EOF

config $symbol
    bool
    prompt "Support $label Example."
    default n
    depends on ENABLE_PERIPHERAL_SAMPLE
    help
        Run examples/$name on the NearLink_DK_WS63E console.

if $symbol
menu "$label Sample Configuration"
    osource "application/samples/peripheral/$sample_name/Kconfig"
endmenu
endif
EOF
        echo "[kconfig] registered $symbol"
    else
        echo "[kconfig] already registered $symbol"
    fi

    installed=$((installed + 1))
done

echo
echo "Installed $installed example(s)."
echo "Next:"
echo "  fbb config --target ws63-liteos-app set CONFIG_SAMPLE_ENABLE=y"
echo "  fbb config --target ws63-liteos-app set CONFIG_ENABLE_PERIPHERAL_SAMPLE=y"
echo "  fbb config --target ws63-liteos-app set CONFIG_<SYMBOL>=y"
echo "  cd $SDK_SRC && fbb build --clean ws63-liteos-app"
