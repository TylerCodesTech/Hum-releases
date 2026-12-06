cask "hum" do
  version "2026.3.3.2"
  sha256 "e606c0584a28e265b48e50fbbefd4e14c2102ce481b35b7610ed8dfb21fa65b5"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.3.2/Hum_2026.3.3.2_darwin_universal.dmg"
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
