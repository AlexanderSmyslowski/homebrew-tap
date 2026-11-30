#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <version> (e.g. 2.12.0)" >&2
  exit 64
fi

VERSION="${1#v}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CASK_FILE="$ROOT/Casks/gdrive-backup-tiger.rb"
PKG_NAME="GDrive-Backup-Tiger-${VERSION}.pkg"
SUMS_URL="https://github.com/AlexanderSmyslowski/gdrive-tiger-backup/releases/download/v${VERSION}/SHA256SUMS.txt"

echo "Fetching SHA256SUMS.txt for v${VERSION}..."
SHA256="$(curl -fsSL "$SUMS_URL" | awk -v pkg="$PKG_NAME" '$2 == pkg { print $1 }')"

if [[ ! "$SHA256" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Failed to find valid SHA-256 for ${PKG_NAME} in ${SUMS_URL}" >&2
  exit 1
fi

python3 - "$CASK_FILE" "$VERSION" "$SHA256" <<'PY'
import re, sys
from pathlib import Path

cask_path = Path(sys.argv[1])
version, sha = sys.argv[2], sys.argv[3]
text = cask_path.read_text(encoding="utf-8")
text, n1 = re.subn(r'(^\s*version\s+)"[^"]+"', rf'\1"{version}"', text, count=1, flags=re.M)
text, n2 = re.subn(r'(^\s*sha256\s+)"[0-9a-f]{64}"', rf'\1"{sha}"', text, count=1, flags=re.M)
if n1 != 1 or n2 != 1:
    raise SystemExit("Could not update version/sha256 in cask file.")
cask_path.write_text(text, encoding="utf-8")
PY

echo "Updated ${CASK_FILE} to v${VERSION} (sha256: ${SHA256})."
