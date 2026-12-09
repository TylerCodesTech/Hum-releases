cask "hum" do
  version "2026.3.8.0"
  sha256 "347c96ea2a1fb600c3ff08d90af4d7282bad2f3f68c21a6424bb79380024a653"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.8.0/Hum_2026.3.8.0_darwin_universal.dmg"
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
