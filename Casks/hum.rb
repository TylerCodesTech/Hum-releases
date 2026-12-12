cask "hum" do
  version "2026.3.9.0"
  sha256 "17c629ddc4b885db50672a8428ff5d83a4542e57c9f8ea65bd0891b9baa29bed"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.9.0/Hum_2026.3.9.0_darwin_universal.dmg"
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
