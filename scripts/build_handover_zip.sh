#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RELEASE_DIR="${ROOT_DIR}/release"
STAMP="${1:-$(date +%Y%m%d-%H%M%S)}"
ZIP_NAME="dom-vom-handover-${STAMP}.zip"
ZIP_PATH="${RELEASE_DIR}/${ZIP_NAME}"

mkdir -p "${RELEASE_DIR}"
rm -f "${ZIP_PATH}"

cd "${ROOT_DIR}"

zip -r "${ZIP_PATH}" . \
  -x "./.git/*" \
     "./.DS_Store" \
     "./release/*" \
     "./prototype/ruby/log/*" \
     "./prototype/ruby/tmp/*" \
     "./prototype/ruby/storage/*" \
     "./prototype/ruby/vendor/bundle/*" \
     "./prototype/ruby/server.log" \
     "./prototype/ruby/db/development.sqlite3" \
     "./prototype/ruby/config/master.key" \
     "./prototype/ruby/config/credentials.yml.enc" \
     "./prototype/ruby/config/credentials.yml.enc.backup"

echo "Created: ${ZIP_PATH}"
echo "Tip: run ./scripts/validate_handover_package.sh before sharing."
