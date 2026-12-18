cask "hum" do
  version "2026.4.0.0"
  sha256 "4b41dd2756c0dbdbecdd0c2054dd75034792235adbde74e1cafa0ad78ab55f89"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.4.0.0/Hum_2026.4.0.0_darwin_universal.dmg"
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
