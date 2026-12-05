# Homebrew Tap for GDrive Backup Tiger

Official Homebrew tap for [GDrive Backup Tiger](https://github.com/AlexanderSmyslowski/gdrive-tiger-backup) — versioned backups of Google Drive to an external disk or NAS.

## Install

```bash
brew tap alexandersmyslowski/tap
brew install --cask gdrive-backup-tiger
```

Or in a single command:

```bash
brew install --cask alexandersmyslowski/tap/gdrive-backup-tiger
```

> If macOS blocks the unsigned package, review it in System Settings › Privacy & Security.

## Upgrade & Uninstall

```bash
brew upgrade --cask gdrive-backup-tiger
brew uninstall --cask gdrive-backup-tiger
```

To also remove local configuration, launchd agents, logs, and preferences (your backup files on disk/NAS are untouched):

```bash
brew uninstall --cask --zap gdrive-backup-tiger
```

## Updating the Cask for a New Release

```bash
./scripts/update-cask.sh 2.12.0
```
