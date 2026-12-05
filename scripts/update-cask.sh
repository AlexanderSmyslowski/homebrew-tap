#!/usr/bin/env bash
set -euo pipefail

check_only=false
if [[ ${1:-} == --check ]]; then
  check_only=true
  shift
fi
if [[ $# -ne 1 ]]; then
  echo "Usage: $0 [--check] <version> (e.g. 2.12.0)" >&2
  exit 64
fi

VERSION="${1#v}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CASK_FILE="$ROOT/Casks/gdrive-backup-tiger.rb"
# Both the read-only workflow job and the writer compare against their own checkout.
needs_update="$(python3 - "$CASK_FILE" "$VERSION" <<'PYTHON'
import re
import sys
from pathlib import Path

cask, target = sys.argv[1:]
match = re.search(r'^  version "([^"]+)"$', Path(cask).read_text(), re.M)

def parts(version):
    if not re.fullmatch(r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}", version):
        raise SystemExit("Expected a numeric major.minor.patch version")
    return tuple(map(int, version.split(".")))

if not match:
    raise SystemExit("Missing cask version")
print("true" if parts(target) > parts(match[1]) else "false")
PYTHON
)"
if [[ "$check_only" == true ]]; then
  printf '%s\n' "$needs_update"
  exit 0
fi
if [[ "$needs_update" == false ]]; then
  echo "Keeping the current cask; v${VERSION} is not newer."
  exit 0
fi

PKG_NAME="GDrive-Backup-Tiger-${VERSION}.pkg"
RELEASE_URL="https://github.com/AlexanderSmyslowski/gdrive-tiger-backup/releases/download/v${VERSION}"
SUMS_URL="$RELEASE_URL/SHA256SUMS.txt"

echo "Fetching SHA256SUMS.txt for v${VERSION}..."
SHA256="$(curl --proto '=https' --proto-redir '=https' -fsSL "$SUMS_URL" | awk -v pkg="$PKG_NAME" '$2 == pkg { print $1 }')"

if [[ ! "$SHA256" =~ ^[0-9a-f]{64}$ ]]; then
  echo "Failed to find valid SHA-256 for ${PKG_NAME} in ${SUMS_URL}" >&2
  exit 1
fi

# Stream the package without installing it. pipefail also rejects a partial download.
actual="$(curl --proto '=https' --proto-redir '=https' -fsSL "$RELEASE_URL/$PKG_NAME" | shasum -a 256 | awk '{print $1}')"
if [[ "$actual" != "$SHA256" ]]; then
  echo "Package SHA-256 does not match SHA256SUMS.txt for $PKG_NAME" >&2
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
