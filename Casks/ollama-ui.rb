# brew tap hugo291/ollama-ui https://github.com/Hugo291/ollama-ui
# brew install --cask hugo291/ollama-ui/ollama-ui
#
# The build workflow rewrites version and sha256 when a release is published.
cask "ollama-ui" do
  version "3.2.0"
  sha256 "0b5e426985c46009e38b0eb487bb7dcf95a0f108fd72ac65826b13e58f35ddd0"

  url "https://github.com/Hugo291/ollama-ui/releases/download/v#{version}/OllamaUI-macOS.zip"
  name "Ollama UI"
  desc "Native model manager for Ollama"
  homepage "https://hugo291.github.io/ollama-ui/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :sonoma

  app "Ollama UI.app"

  uninstall quit: "com.hfc.ollamagui"

  zap trash: [
    "~/Library/Caches/com.hfc.ollamagui",
    "~/Library/HTTPStorages/com.hfc.ollamagui",
    "~/Library/HTTPStorages/com.hfc.ollamagui.binarycookies",
    "~/Library/Preferences/com.hfc.ollamagui.plist",
  ]

  caveats <<~EOS
    Ollama UI is not notarized by Apple, so macOS blocks its first launch. To allow it:
      xattr -dr com.apple.quarantine "#{appdir}/Ollama UI.app"
    or open it once, then System Settings > Privacy & Security > Open Anyway.

    Ollama itself is not included: https://ollama.com/download
  EOS
end
