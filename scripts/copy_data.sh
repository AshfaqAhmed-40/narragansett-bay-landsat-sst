#!/usr/bin/env bash
# Copy the archived .mat files into data/.
# Usage: scripts/copy_data.sh /path/to/archive/Data            (small files only)
#        scripts/copy_data.sh /path/to/archive/Data --all      (include large files)
set -euo pipefail
SRC="${1:?Give the path to the archive Data folder}"
DEST="$(cd "$(dirname "$0")/.." && pwd)/data"
LARGE="TEMPv3.mat BayTEMPmean_v3.mat Desdet_Month_Bay_v3.mat"
for f in "$SRC"/*.mat; do
    name="$(basename "$f")"
    case "$name" in slanCM_Data.mat) continue ;; esac
    if [[ " $LARGE " == *" $name "* && "${2:-}" != "--all" ]]; then
        echo "skip (large): $name"; continue
    fi
    cp "$f" "$DEST/" && echo "copied: $name"
done
