cask "hum" do
  version "2026.3.7.0"
  sha256 "36b4d73c69c3e30d51a4bee6348193dfe61a85d8e477d6cd4d452b211466c7d1"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.7.0/Hum_2026.3.7.0_darwin_universal.dmg"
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
