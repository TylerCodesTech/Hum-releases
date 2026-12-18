cask "hum" do
  version "2026.4.0.1"
  sha256 "ab7a81cbf8c14a4b14bd0aea5bcc12577e49c54a0fa760a3c2808e824eed7fcf"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.4.0.1/Hum_2026.4.0.1_darwin_universal.dmg"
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
