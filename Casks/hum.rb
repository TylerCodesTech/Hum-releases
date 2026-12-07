cask "hum" do
  version "2026.3.3.5"
  sha256 "86fb74d496da740457ae6211031bd669d4828064bdb0d8f2726ed553f7306697"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.3.5/Hum_2026.3.3.5_darwin_universal.dmg"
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
