cat << 'EOF' > ~/projects/linux-rsync-lab/README.md
# Automated Linux Backup & Recovery Lab (`rsync` & `systemd`)

An enterprise-focused Linux systems administration project demonstrating automated incremental backups, hard-link snapshot retention, disaster-recovery verification, and headless `systemd` scheduling on Ubuntu 22.04 LTS.

## Overview & Architecture
- **Environment:** Dedicated Ubuntu 22.04 LTS server provisioned from scratch and administered over SSH
- **Core Stack:** Bash, `rsync` (`--link-dest`, `--dry-run`, `--exclude-from`), `systemd` user services/timers, POSIX permissions, `diff -qr`
- **Design Pattern:** Enforces strict directory separation between active project repositories/database exports (`~/Documents/Repositories`) and immutable backup vaults (`~/Documents/Backups`), using a `latest` symlink pointer and an automated 5-snapshot retention policy.

```text
~/Documents/Repositories/lab-fixture-app/ ──(rsync --link-dest)──▶ ~/Documents/Backups/lab-fixture-app/YYYY-MM-DD_HH-MM-SS/
  (source code + database exports)                                       ▲
                                                                         │
~/projects/linux-rsync-lab/bin/verify-restore.sh ◀──(diff -qr audit)─────┘ (via 'latest' symlink)
```

## Repository Structure

```text
linux-backup-recovery-lab/
├── bin/
│   ├── backup-sync.sh          # Incremental snapshot, exclusion filtering, and retention pruning
│   └── verify-restore.sh       # Automated disaster-recovery restore and integrity verification drill
├── config/
│   └── rsync-exclude.txt       # Excludes disposable build/VCS artifacts (.git, node_modules, bin, obj)
├── systemd/
│   ├── rsync-lab.service       # User-level systemd oneshot service unit
│   └── rsync-lab.timer         # Persistent daily systemd schedule
├── docs/
│   ├── screenshots/            # 6-frame operational verification walkthrough
│   └── logs/                   # Timestamped execution and audit logs
├── .gitignore
└── README.md
```

## Quick Start

```bash
# 1. Clone the repository and grant execute permissions
git clone [https://github.com/222176415/linux-backup-recovery-lab.git](https://github.com/222176415/linux-backup-recovery-lab.git)
cd linux-backup-recovery-lab
chmod +x bin/*.sh

# 2. Preview sync behavior safely in dry-run mode
rsync -avn --exclude-from=config/rsync-exclude.txt \
  ~/Documents/Repositories/lab-fixture-app/ /tmp/slash-test/

# 3. Execute an incremental backup snapshot
./bin/backup-sync.sh

# 4. Run the disaster-recovery restore and integrity drill
./bin/verify-restore.sh
```

## Visual Walkthrough & Verification

### 1. Server Directory Layout & Access Boundaries
![Server Directory Layout](docs/screenshots/01-source-and-paths.png)
*Establishes clean filesystem separation and user permissions between active project repositories, database exports, and isolated backup storage.*

### 2. Pre-Flight Dry-Run Safety Checks
![Pre-Flight Dry-Run](docs/screenshots/02-dry-run-slash-diff.png)
*Validates sync behavior in simulation mode (`rsync -avn`) before writing to disk, eliminating the risk of accidental directory nesting or misrouted paths.*

### 3. Incremental Snapshots & Storage Optimization
![Incremental Backup Execution](docs/screenshots/03-backup-execution.png)
*Captures timestamped backups of source code and database exports using hard-linked snapshots (`--link-dest`), filtering out disposable build artifacts and pruning expired archives.*

### 4. Automated Disaster-Recovery Drill
![Restore Verification](docs/screenshots/04-restore-verification.png)
*Restores the latest backup snapshot into an isolated staging environment (`/tmp/restore-check`) and verifies POSIX file permissions and byte-level integrity (`diff -qr`) against the source.*

### 5. Unattended Scheduling & Audit Logs
![Systemd Automation](docs/screenshots/05-automation-status.png)
*Confirms active `systemd` timer scheduling (`rsync-lab.timer`) paired with timestamped execution logs for rapid operational monitoring.*

### 6. Headless Server & SSH Resilience
![Headless Server Audit](docs/screenshots/06-xrdp-note-optional.png)
*Verifies that backup services run deterministically over SSH and background daemons without relying on an active desktop GUI/XRDP session.*

## Key Operational Takeaways
1. **Path Discipline & Ownership Boundaries:** Anchoring paths explicitly with `${HOME}` and enforcing least-privilege user units prevents accidental writes to root-level directories (`/Documents`) across administrative contexts.
2. **Pre-Flight Validation Before Destructive Operations:** Always auditing trailing-slash semantics with `--dry-run` (`-n`) prevents unintended directory nesting or data loss before running automated syncs.
3. **Headless Service Reliability:** Decoupling critical infrastructure routines from desktop GUI sessions (XRDP) in favor of SSH administration and `systemd` timers ensures deterministic, unattended execution.
EOF
