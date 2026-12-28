cat << 'EOF' > ~/projects/linux-rsync-lab/bin/backup-sync.sh
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="${HOME}/projects/linux-rsync-lab"
SOURCE_DIR="${HOME}/Documents/Repositories/lab-fixture-app/"
BACKUP_ROOT="${HOME}/Documents/Backups/lab-fixture-app"
EXCLUDE_FILE="${REPO_ROOT}/config/rsync-exclude.txt"
LOG_DIR="${REPO_ROOT}/docs/logs"

TIMESTAMP="$(date '+%Y-%m-%d_%H-%M-%S')"
TARGET_DIR="${BACKUP_ROOT}/${TIMESTAMP}"
LATEST_LINK="${BACKUP_ROOT}/latest"
LOG_FILE="${LOG_DIR}/backup-${TIMESTAMP}.log"
RETENTION_COUNT=5

mkdir -p "${BACKUP_ROOT}" "${LOG_DIR}"

{
  echo "=========================================="
  echo "[START] Backup Job: ${TIMESTAMP}"
  echo "[SRC]   ${SOURCE_DIR}"
  echo "[DEST]  ${TARGET_DIR}"
  echo "=========================================="

  RSYNC_ARGS=(
    -av
    --stats
    --exclude-from="${EXCLUDE_FILE}"
  )

  if [[ -L "${LATEST_LINK}" && -d "${LATEST_LINK}" ]]; then
    RSYNC_ARGS+=(--link-dest="${LATEST_LINK}")
    echo "[INFO]  Incremental hard-link base: $(readlink -f "${LATEST_LINK}")"
  fi

  rsync "${RSYNC_ARGS[@]}" "${SOURCE_DIR}" "${TARGET_DIR}"
  ln -sfn "${TARGET_DIR}" "${LATEST_LINK}"

  mapfile -t SNAPSHOTS < <(find "${BACKUP_ROOT}" -maxdepth 1 -mindepth 1 -type d -name "20*" | sort -r)
  if (( ${#SNAPSHOTS[@]} > RETENTION_COUNT )); then
    for OLD_SNAP in "${SNAPSHOTS[@]:${RETENTION_COUNT}}"; do
      echo "[PRUNE] Removing expired snapshot: ${OLD_SNAP}"
      rm -rf "${OLD_SNAP}"
    done
  fi

  echo "[SUCCESS] Backup completed at $(date '+%Y-%m-%d %H:%M:%S')"
} 2>&1 | tee -a "${LOG_FILE}"
EOF