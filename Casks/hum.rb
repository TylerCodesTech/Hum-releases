cask "hum" do
  version "2026.3.9.1"
  sha256 "83d5c31d48f95afd201ca855c1eed58b4202736d50bba00edd0398b650980c51"

  url "https://github.com/TylerCodesTech/Hum-releases/releases/download/hum-v2026.3.9.1/Hum_2026.3.9.1_darwin_universal.dmg"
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
