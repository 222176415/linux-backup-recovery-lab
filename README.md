cat << 'EOF' > ~/projects/linux-rsync-lab/README.md
# Automated Linux Backup & Recovery Lab (`rsync` & `systemd`)

A self-directed Linux systems administration and DevOps home-lab demonstrating automated incremental backups, hard-link snapshot retention, restore integrity verification, and `systemd` timer observability on Ubuntu 22.04 LTS.

## Architecture & Workflow
- **Guest OS:** Ubuntu 22.04 LTS (Hyper-V VM)
- **Core Stack:** Bash, `rsync` (`-a`, `-v`, `--dry-run`, `--exclude-from`, `--link-dest`), `systemd` user timers, `diff -qr`
- **Design Pattern:** Separates active workspace directories (`~/Documents/Repositories`) from immutable timestamped backup snapshots (`~/Documents/Backups`) using a `latest` symlink pointer and a 5-snapshot retention policy.

```text
~/Documents/Repositories/lab-fixture-app/ ──(rsync --link-dest)──▶ ~/Documents/Backups/lab-fixture-app/YYYY-MM-DD_HH-MM-SS/
                                                                         ▲
~/projects/linux-rsync-lab/bin/verify-restore.sh ◀──(diff -qr audit)─────┘ (via 'latest' symlink)
```

## Repository Structure

```text
linux-backup-recovery-lab/
├── bin/
│   ├── backup-sync.sh          # Incremental backup + hard-link snapshot & pruning script
│   └── verify-restore.sh       # Automated restore & diff/permission audit drill
├── config/
│   └── rsync-exclude.txt       # Excludes (.git, node_modules, bin, obj, *.tmp)
├── systemd/
│   ├── rsync-lab.service       # User-level systemd oneshot service
│   └── rsync-lab.timer         # Scheduled systemd timer unit
├── docs/
│   ├── screenshots/            # 6-frame terminal verification walkthrough
│   └── logs/                   # Sanitized execution logs
├── .gitignore
└── README.md
```

## Quick Start

```bash
# 1. Clone and make scripts executable
git clone [https://github.com/](https://github.com/)<your-username>/linux-backup-recovery-lab.git
cd linux-backup-recovery-lab
chmod +x bin/*.sh

# 2. Preview sync behavior safely (dry run)
rsync -avn --exclude-from=config/rsync-exclude.txt \
  ~/Documents/Repositories/lab-fixture-app/ /tmp/slash-test/

# 3. Run an incremental backup snapshot
./bin/backup-sync.sh

# 4. Run the restore & integrity verification drill
./bin/verify-restore.sh
```

## Visual Walkthrough & Evidence

### 1. Path Anchoring & Baseline State
![Path Anchoring](docs/screenshots/01-source-and-paths.png)
*Verifies `~` home-directory path expansion (`$HOME`) and inspects the source repository fixture alongside an empty backup target.*

### 2. Trailing-Slash Semantics (`--dry-run`)
![Trailing Slash Diff](docs/screenshots/02-dry-run-slash-diff.png)
*Demonstrates `rsync -avn` previewing path behavior: `source/` copies directory contents directly into the target, whereas `source` nests the parent directory inside the target.*

### 3. Live Incremental Backup & Exclusion Filtering
![Backup Execution](docs/screenshots/03-backup-execution.png)
*Executes `backup-sync.sh`, filtering out heavy build/VCS artifacts (`.git/`, `node_modules/`, `bin/`, `obj/`) while generating a timestamped snapshot and updating the `latest` symlink.*

### 4. Restore & Integrity Verification
![Restore Verification](docs/screenshots/04-restore-verification.png)
*Restores the `latest` snapshot into `/tmp/restore-check`, audits file modes/ownership, and runs `diff -qr` against the source to confirm zero data mismatch.*

### 5. `systemd` Automation & Structured Logging
![Systemd Automation](docs/screenshots/05-automation-status.png)
*Confirms active `systemd` user timer scheduling (`rsync-lab.timer`) paired with timestamped execution logs.*

### 6. Troubleshooting Note: Basic Session vs. XRDP
![XRDP Status](docs/screenshots/06-xrdp-note-optional.png)
*Documents isolating GUI/XRDP session issues (`xrdp`/`xrdp-sesman`) from headless CLI backup reliability over Hyper-V Basic Session.*

## Key Engineering Takeaways
1. **Path Discipline (`~` vs. `/`):** Anchoring all paths with `${HOME}` prevents accidental writes to root-level directories (`/Documents`) when switching between user and elevated shells.
2. **Trailing-Slash Precision:** Always validate `rsync` destination paths with `-n` (`--dry-run`) before adding `--delete` to avoid nesting or wiping sibling directories.
3. **Decoupling GUI from Core Services:** Bypassing flaky XRDP desktop sessions in favor of native CLI and `systemd` user units ensures scheduled jobs run deterministically regardless of desktop session state.
   EOF
```

### Verification Check
Run `git status` after creating both files to confirm `.gitignore` and `README.md` are ready before your initial commit:
```bash
cd ~/projects/linux-rsync-lab && git status
```

<FollowUp label="Want me to give you the Git commands to initialize, verify, and push this repo to GitHub?" query="Give me the exact Git commands to initialize the repository, verify no sensitive or ignored files are staged, and push it to GitHub under linux-backup-recovery-lab."/>