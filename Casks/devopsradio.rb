cask "devopsradio" do
  version "0.3.1"
  sha256 "a99739c81c1e04762c35c67331a246bea9dd89d70ed29562e5b0b8e0a084c325"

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
