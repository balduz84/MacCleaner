#!/bin/bash
# Compila, assembla il bundle .app e avvia Mac Cleaner
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

APP_NAME="MacCleaner"
APP_BUNDLE="$SCRIPT_DIR/$APP_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RES_DIR="$CONTENTS/Resources"
ICNS="$SCRIPT_DIR/Support/AppIcon.icns"

# Genera l'icona se non esiste ancora
if [ ! -f "$ICNS" ]; then
  echo "🎨  Generazione icona app…"
  swift "$SCRIPT_DIR/make_icon.swift"
fi

echo "🔨  Compilazione in corso…"
swift build -c release

BINARY=".build/release/$APP_NAME"
if [ ! -f "$BINARY" ]; then
  echo "❌  Binario non trovato."
  exit 1
fi

echo "📦  Assemblaggio bundle .app…"
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR"
mkdir -p "$RES_DIR"
cp "$BINARY" "$MACOS_DIR/$APP_NAME"
cp "$SCRIPT_DIR/Support/Info.plist" "$CONTENTS/Info.plist"

# Copia icona
if [ -f "$ICNS" ]; then
  cp "$ICNS" "$RES_DIR/AppIcon.icns"
fi

# Firma il bundle (certificato reale se disponibile, altrimenti ad-hoc)
source "$SCRIPT_DIR/Support/signing.sh"
sign_app "$APP_BUNDLE"

echo "✅  Bundle pronto: $APP_BUNDLE"
echo "🚀  Avvio Mac Cleaner…"
open "$APP_BUNDLE"
