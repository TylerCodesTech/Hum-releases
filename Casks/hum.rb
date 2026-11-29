cask "hum" do
  version "2026.3.3.0"
  sha256 "b32601eafa907477d166b829e7138ed8b2698812666f66eb27d50b71d4413f14"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.3.0/Hum_2026.3.3.0_darwin_universal.dmg"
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
