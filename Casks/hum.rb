cask "hum" do
  version "2026.4.3.0"
  sha256 "4d8ff6f032a45d149aa38558666718c822cd73d0134d38ca1296f86f7c6ece71"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.4.3.0/Hum_2026.4.3.0_darwin_universal.dmg"
  name "Hum"
  desc "Editor for Symitar PowerOn with AI chat and spec task lists"
  homepage "https://github.com/TylerCodesTech/Hum-releases"

  auto_updates true

  app "Hum.app"

  postflight do
    system_command "/usr/bin/xattr",
                   args: ["-dr", "com.apple.quarantine", "#{appdir}/Hum.app"]
  end

  zap trash: [
    "~/Library/Application Support/tech.tylercodes.hum",
    "~/Library/Caches/tech.tylercodes.hum",
    "~/Library/WebKit/tech.tylercodes.hum",
  ]
end
