cask "hum" do
  version "2026.5.2.2"
  sha256 "a96a878f8f06471db2a01bc35362b02f8c28a5a0c51547e93e5629dcdedd281c"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.5.2.2/Hum_2026.5.2.2_darwin_universal.dmg"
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
