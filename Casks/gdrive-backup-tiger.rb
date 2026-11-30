cask "gdrive-backup-tiger" do
  version "2.11.1"
  sha256 "c459586f8393f6fae2f9619989e6c87d746cf3c71a1ff717970a27f6478d3d32"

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
    "~/Library/Logs/gdrive-backup*.log",
    "~/Library/Logs/gdrive-backup.lock",
    "~/Library/Preferences/com.commcats.gdrivebackup.tiger.plist",
  ]

  caveats <<~EOS
    Releases are not yet signed with an Apple Developer ID.
    Until notarized builds ship, install with:
      brew install --cask --no-quarantine alexandersmyslowski/tap/gdrive-backup-tiger
    or allow the package under System Settings › Privacy & Security.
  EOS
end
