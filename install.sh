#!/bin/sh
# Installs the latest release of Ollama UI, or updates it, then opens it.
#
#   curl -fsSL https://raw.githubusercontent.com/Hugo291/ollama-ui/main/install.sh | sh
#
# OLLAMA_GUI_DIR=~/Applications chooses another folder than /Applications.
set -eu

# In a function, so that a download cut short runs nothing.
main() {
    [ "$(uname -s)" = Darwin ] || { echo "Ollama UI is a macOS app." >&2; exit 1; }

    dest="${OLLAMA_GUI_DIR:-}"
    if [ -z "$dest" ]; then
        dest=/Applications
        # Standard accounts cannot write there.
        [ -w "$dest" ] || dest="$HOME/Applications"
    fi
    mkdir -p "$dest"
    app="$dest/Ollama UI.app"

    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT

    echo "Downloading Ollama UI…"
    curl -fL --progress-bar -o "$tmp/app.zip" \
        https://github.com/Hugo291/ollama-ui/releases/latest/download/OllamaUI-macOS.zip
    ditto -x -k "$tmp/app.zip" "$tmp"

    # Only the copy being replaced is closed.
    # Before version 3.2 the app was named Ollama GUI: that copy is replaced too.
    for old in "$app" "$dest/Ollama GUI.app"; do
        if [ -d "$old" ]; then
            pkill -f "$old/Contents/MacOS/OllamaGUI" || true
            rm -rf "$old"
        fi
    done
    mv "$tmp/Ollama UI.app" "$app"

    echo "Ollama UI $(defaults read "$app/Contents/Info" CFBundleShortVersionString) is installed in $dest."
    open "$app"
}

main
