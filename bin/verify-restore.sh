cat << 'EOF' > ~/projects/linux-rsync-lab/bin/verify-restore.sh
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${HOME}/projects/linux-rsync-lab"
SOURCE_DIR="${HOME}/Documents/Repositories/lab-fixture-app"
LATEST_BACKUP="${HOME}/Documents/Backups/lab-fixture-app/latest"
RESTORE_DIR="/tmp/restore-check"
EXCLUDE_FILE="${REPO_ROOT}/config/rsync-exclude.txt"

if [[ ! -d "${LATEST_BACKUP}" ]]; then
  echo "[ERROR] Missing latest backup at ${LATEST_BACKUP}. Run backup-sync.sh first." >&2
  exit 1
fi

rm -rf "${RESTORE_DIR}"
mkdir -p "${RESTORE_DIR}"

echo "[1/3] Restoring from ${LATEST_BACKUP}/ to ${RESTORE_DIR}/ ..."
rsync -a "${LATEST_BACKUP}/" "${RESTORE_DIR}/"

echo "[2/3] Checking ownership and file modes..."
find "${RESTORE_DIR}" -printf "%M %u:%g %p\n"

echo "[3/3] Running diff -qr against source (excluding build artifacts)..."
if diff -qr -X "${EXCLUDE_FILE}" "${SOURCE_DIR}" "${RESTORE_DIR}"; then
  echo "[PASS] Zero differences detected. Restore integrity verified."
else
  echo "[FAIL] Mismatch detected!" >&2
  exit 1
fi
EOF