cask "gdrive-backup-tiger" do
  version "2.12.3"
  sha256 "74bd714d1d089b892140ff28c0d7e416816d256594cf09b41c35738b0a9651ef"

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
end
