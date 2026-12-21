cask "hum" do
  version "2026.5.0.0"
  sha256 "da65e112864da25f2739e1f721cc68f74ec5863b11d544bb84a49f16367b8952"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.5.0.0/Hum_2026.5.0.0_darwin_universal.dmg"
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
