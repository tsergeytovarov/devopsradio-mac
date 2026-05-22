cask "devopsradio" do
  version "0.3.0"
  sha256 "2f7153f8a5e4fcb5bac066a7ff03b63217c4bd2e1b6a6926ab02a99bd543487d"

  url "https://github.com/tsergeytovarov/devopsradio-mac/releases/download/v#{version}/DevOpsRadio-v#{version}.dmg",
      verified: "github.com/tsergeytovarov/devopsradio-mac/"
  name "DevOpsRadio"
  desc "Menu-bar client for devopsradio.ru — brutalist CLI-style radio player with widget"
  homepage "https://github.com/tsergeytovarov/devopsradio-mac"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: ">= :sonoma"

  app "DevOpsRadio.app"

  postflight do
    # The DMG is ad-hoc signed (no Apple Developer ID + no notarization).
    # Gatekeeper marks it as quarantined on download; clear the flag so the
    # app launches without the "damaged / can't be opened" dialog.
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/DevOpsRadio.app"],
                   sudo: false
  end

  zap trash: [
    "~/Library/Containers/dev.devopsradio.menubar",
    "~/Library/Containers/dev.devopsradio.menubar.Widget",
    "~/Library/Preferences/dev.devopsradio.menubar.plist",
    "~/Library/Caches/dev.devopsradio.menubar",
  ]
end
