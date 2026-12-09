cask "hum" do
  version "2026.3.6.0"
  sha256 "b03bf8e900f008ae9f694c123b0a7574e1e884999888aa76ad0ee06709ef3ec5"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.6.0/Hum_2026.3.6.0_darwin_universal.dmg"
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
