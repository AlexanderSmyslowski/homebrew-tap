cask "gdrive-backup-tiger" do
  version "2.11.4"
  sha256 "ff549b6c40a72ebde59bc1f24ccd1a10613bdb769d7636315139ecd58b3d0f21"

  url "https://github.com/AlexanderSmyslowski/gdrive-tiger-backup/releases/download/v#{version}/GDrive-Backup-Tiger-#{version}.pkg"
  name "GDrive Backup Tiger"
  desc "Versioned backups of Google Drive to an external disk or NAS"
  homepage "https://github.com/AlexanderSmyslowski/gdrive-tiger-backup"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  pkg "GDrive-Backup-Tiger-#{version}.pkg"

  uninstall launchctl: [
              "com.commcats.gdrivebackup",
              "com.commcats.gdrivebackup.schedule",
            ],
            quit:      "com.commcats.gdrivebackup.tiger",
            pkgutil:   "com.commcats.gdrivebackup"

  zap trash: [
    "~/.config/gdrive-tiger-backup",
    "~/Library/LaunchAgents/com.commcats.gdrivebackup.plist",
    "~/Library/LaunchAgents/com.commcats.gdrivebackup.schedule.plist",
    "~/Library/Logs/gdrive-backup.lock",
    "~/Library/Logs/gdrive-backup.log",
    "~/Library/Logs/gdrive-backup.log.1.gz",
    "~/Library/Preferences/com.commcats.gdrivebackup.tiger.plist",
  ]

  caveats <<~EOS
    Releases are not yet signed with an Apple Developer ID.
    If macOS blocks the package, review it in System Settings › Privacy & Security.
  EOS
end
