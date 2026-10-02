#!/bin/bash
# Individua l'identità di firma da usare e firma un bundle .app.
#
# Perché non basta la firma ad-hoc: il requisito designato di un bundle firmato
# ad-hoc è legato al cdhash del binario, quindi macOS considera ogni nuova build
# come un'applicazione diversa e azzera i permessi TCC già concessi (Documenti,
# Scrivania, Download…). Con un certificato reale il requisito diventa
# "identifier + certificato", che resta identico fra una build e l'altra.

BUNDLE_ID="com.silviobalduzzi.maccleaner"

# Identità: $CODESIGN_IDENTITY se impostata, altrimenti la prima disponibile,
# preferendo Developer ID (distribuibile) ad Apple Development (solo locale).
detect_identity() {
  if [ -n "$CODESIGN_IDENTITY" ]; then
    echo "$CODESIGN_IDENTITY"
    return
  fi
  local identities
  identities=$(security find-identity -v -p codesigning 2>/dev/null)
  local found
  found=$(echo "$identities" | grep -o '"Developer ID Application: [^"]*"' | head -1 | tr -d '"')
  [ -z "$found" ] && found=$(echo "$identities" | grep -o '"Apple Development: [^"]*"' | head -1 | tr -d '"')
  echo "$found"
}

sign_app() {
  local bundle="$1"
  local identity
  identity=$(detect_identity)

  if [ -z "$identity" ]; then
    echo "⚠️   Nessun certificato trovato: firma ad-hoc."
    echo "    I permessi concessi verranno azzerati a ogni ricompilazione."
    codesign --force --deep --sign - --identifier "$BUNDLE_ID" "$bundle"
    return
  fi

  echo "🔏  Firma con: $identity"
  if ! codesign --force --deep --sign "$identity" --identifier "$BUNDLE_ID" "$bundle"; then
    echo "⚠️   Firma fallita, ripiego sulla firma ad-hoc."
    codesign --force --deep --sign - --identifier "$BUNDLE_ID" "$bundle"
  fi
}
