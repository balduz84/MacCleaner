#!/bin/bash
# Crea un DMG distribuibile per MacCleaner
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

APP_NAME="MacCleaner"
VERSION="1.2.0"
APP_BUNDLE="$SCRIPT_DIR/$APP_NAME.app"
DMG_NAME="${APP_NAME}-${VERSION}.dmg"
DMG_TMP="$SCRIPT_DIR/dmg_tmp"
DMG_OUT="$SCRIPT_DIR/$DMG_NAME"
ICNS="$SCRIPT_DIR/Support/AppIcon.icns"
VOL_NAME="$APP_NAME $VERSION"

# ── 1. Build release ──────────────────────────────────────────────────────────
echo "🔨  Compilazione release…"

# Genera icona se mancante
if [ ! -f "$ICNS" ]; then
  echo "🎨  Generazione icona…"
  swift "$SCRIPT_DIR/make_icon.swift"
fi

swift build -c release

BINARY=".build/release/$APP_NAME"
[ -f "$BINARY" ] || { echo "❌ Binario non trovato."; exit 1; }

# ── 2. Assembla .app bundle ───────────────────────────────────────────────────
echo "📦  Assemblaggio .app…"
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BINARY" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
cp "$SCRIPT_DIR/Support/Info.plist" "$APP_BUNDLE/Contents/Info.plist"
[ -f "$ICNS" ] && cp "$ICNS" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"

# Firma il bundle (certificato reale se disponibile, altrimenti ad-hoc)
source "$SCRIPT_DIR/Support/signing.sh"
sign_app "$APP_BUNDLE"
echo "✅  Bundle firmato: $APP_BUNDLE"

# ── 3. Prepara cartella staging DMG ──────────────────────────────────────────
echo "🗂   Preparazione staging DMG…"
rm -rf "$DMG_TMP"
mkdir -p "$DMG_TMP"

# Copia il bundle
cp -R "$APP_BUNDLE" "$DMG_TMP/"

# Symlink ad Applications (consente drag-install)
ln -s /Applications "$DMG_TMP/Applications"

# ── 4. Crea DMG temporaneo read-write ─────────────────────────────────────────
DMG_RW="$SCRIPT_DIR/${APP_NAME}_rw.dmg"
rm -f "$DMG_RW"

echo "💿  Creazione DMG…"
hdiutil create \
  -volname "$VOL_NAME" \
  -srcfolder "$DMG_TMP" \
  -fs HFS+ \
  -format UDRW \
  -size 200m \
  "$DMG_RW"

# ── 5. Applica layout finestra (posizioni icone) ───────────────────────────────
MOUNT_DIR="/Volumes/$VOL_NAME"

# Monta
hdiutil attach "$DMG_RW" -readwrite -mountpoint "$MOUNT_DIR" -quiet

# AppleScript per posizionare icone e sfondo (Finder)
osascript <<APPLESCRIPT
tell application "Finder"
  tell disk "$VOL_NAME"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set bounds of container window to {400, 100, 920, 420}
    set viewOptions to the icon view options of container window
    set arrangement of viewOptions to not arranged
    set icon size of viewOptions to 128
    set position of item "$APP_NAME.app" to {140, 160}
    set position of item "Applications" to {380, 160}
    close
    open
    update without registering applications
    delay 2
  end tell
end tell
APPLESCRIPT

# Smonta
hdiutil detach "$MOUNT_DIR" -quiet

# ── 6. Converti in DMG compresso (read-only) ──────────────────────────────────
echo "🗜   Compressione DMG finale…"
rm -f "$DMG_OUT"
hdiutil convert "$DMG_RW" -format UDZO -o "$DMG_OUT"
rm -f "$DMG_RW"

# ── 7. Pulizia staging ────────────────────────────────────────────────────────
rm -rf "$DMG_TMP"

# ── Risultato ─────────────────────────────────────────────────────────────────
SIZE=$(du -sh "$DMG_OUT" | cut -f1)
echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║  ✅  DMG pronto per la distribuzione!            ║"
echo "║                                                  ║"
echo "║  📁 $DMG_NAME"
echo "║  📏 Dimensione: $SIZE"
echo "╚══════════════════════════════════════════════════╝"
echo ""
echo "📂  Apertura Finder…"
open -R "$DMG_OUT"
