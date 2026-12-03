cask "hum" do
  version "2026.3.3.1"
  sha256 "e5b12ab17e5e38c06a212ff9382a3d7355065660889d5760159719faa6860b8b"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.3.1/Hum_2026.3.3.1_darwin_universal.dmg"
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
