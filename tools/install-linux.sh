#!/bin/sh
# Installation utilisateur de OpenTP sur Linux (binaire, icône, .desktop).
set -e
cd "$(dirname "$0")/.."

if [ "$(id -u)" = "0" ]; then
    PREFIX=/usr/local
    APPDIR=/usr/share/applications
    ICONDIR=/usr/share/icons/hicolor/256x256/apps
else
    PREFIX="$HOME/.local"
    APPDIR="$HOME/.local/share/applications"
    ICONDIR="$HOME/.local/share/icons/hicolor/256x256/apps"
fi

mkdir -p "$PREFIX/bin" "$APPDIR" "$ICONDIR"
cp build/opentp "$PREFIX/bin/opentp"
chmod 755 "$PREFIX/bin/opentp"

# icône : on copie le PNG tel quel (256x256 attendu dans res/)
if [ -f res/icone.png ]; then
    cp res/icone.png "$ICONDIR/opentp.png"
fi

# .desktop avec le chemin d'exécution correct
sed "s|^Exec=.*|Exec=$PREFIX/bin/opentp|" res/opentp.desktop > "$APPDIR/opentp.desktop"
chmod 644 "$APPDIR/opentp.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APPDIR" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$(dirname "$ICONDIR")" >/dev/null 2>&1 || true
fi

echo "OpenTP installé dans $PREFIX/bin/opentp"
echo "Lanceur : $APPDIR/opentp.desktop"
