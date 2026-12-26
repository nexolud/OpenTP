#!/bin/sh
# Compile OpenTP sur Linux (64 bits), installe les dépendances si possible,
# puis produit dist/OpenTP-linux-x64/ + archive + paquets .deb et .rpm.
set -e
cd "$(dirname "$0")"
REPO="$PWD"

# --- dépendances ---------------------------------------------------------
install_deps() {
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y build-essential cmake libsdl2-dev libsdl2-ttf-dev
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y gcc cmake make SDL2-devel SDL2_ttf-devel
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm base-devel cmake sdl2 sdl2_ttf
    elif command -v zypper >/dev/null 2>&1; then
        sudo zypper install -y gcc cmake make libSDL2-devel libSDL2_ttf-devel
    else
        echo "Gestionnaire de paquets inconnu. Installe à la main : gcc, cmake, make, SDL2-dev, SDL2_ttf-dev."
    fi
}
if [ "${SKIP_DEPS:-0}" != "1" ]; then
    install_deps
fi

# --- build ---------------------------------------------------------------
rm -f build/CMakeCache.txt
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j

# --- staging -------------------------------------------------------------
VER=0.1
OUT="dist/OpenTP-linux-x64"
rm -rf "$OUT" && mkdir -p "$OUT"
cp build/opentp "$OUT/opentp"
chmod 755 "$OUT/opentp"
[ -f res/icone.png ] && cp res/icone.png "$OUT/opentp.png"
cp res/opentp.desktop "$OUT/opentp.desktop"
cat > "$OUT/LISEZMOI.txt" <<'TXT'
OpenTP - remake libre de Theme Park (Bullfrog, 1994)

Aucun fichier du jeu d'origine n'est fourni. Il vous faut votre copie de Theme Park
(par exemple la version GOG). Lancez opentp : au premier lancement, montrez
le dossier du jeu (celui qui contient MAIN.EXE et DATA), ou glissez-le sur la fenêtre.

Sauvegardes et réglages : dossier préférence SDL, en général ~/.local/share/OpenTP/OpenTP/.

No original game files are included. You need your own copy of Theme Park (e.g. GOG).
On first launch, show the game folder (the one containing MAIN.EXE and DATA).
TXT

# --- archive -------------------------------------------------------------
mkdir -p dist
(cd dist && rm -f OpenTP-linux-x64.tar.gz && tar czf OpenTP-linux-x64.tar.gz OpenTP-linux-x64)
echo "Archive : dist/OpenTP-linux-x64.tar.gz"

# --- .deb (manuel) -------------------------------------------------------
DEB="dist/opentp_${VER}_amd64.deb"
rm -f "$DEB"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/deb/DEBIAN" "$WORK/deb/usr/bin" "$WORK/deb/usr/share/applications" "$WORK/deb/usr/share/icons/hicolor/256x256/apps"
cp build/opentp "$WORK/deb/usr/bin/opentp"
chmod 755 "$WORK/deb/usr/bin/opentp"
cp res/opentp.desktop "$WORK/deb/usr/share/applications/opentp.desktop"
[ -f res/icone.png ] && cp res/icone.png "$WORK/deb/usr/share/icons/hicolor/256x256/apps/opentp.png"
# control avec version
sed "s/^Version: .*/Version: $VER/" packaging/debian/control > "$WORK/deb/DEBIAN/control"
cp packaging/debian/postinst "$WORK/deb/DEBIAN/postinst"
cp packaging/debian/prerm "$WORK/deb/DEBIAN/prerm"
chmod 755 "$WORK/deb/DEBIAN/postinst" "$WORK/deb/DEBIAN/prerm"
# build control.tar.gz and data.tar.gz with proper member names
(cd "$WORK" && printf '2.0\n' > debian-binary && tar czf control.tar.gz -C deb/DEBIAN . && tar czf data.tar.gz -C deb ./usr)
# assemble .deb with ar (member names matter)
rm -f "$REPO/$DEB"
(cd "$WORK" && ar rcs "$REPO/$DEB" debian-binary control.tar.gz data.tar.gz)
echo "Paquet : $DEB"

# --- .rpm ---------------------------------------------------------------
if command -v rpmbuild >/dev/null 2>&1; then
    RPMTOP="$(mktemp -d)"
    mkdir -p "$RPMTOP"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
    mkdir -p "$RPMTOP/srcdir/opentp-$VER"
    tar -C . -cf - \
        --exclude='./build' --exclude='./dist' --exclude='./.git' \
        --exclude='./build-linux' --exclude='./out' . \
        | (cd "$RPMTOP/srcdir/opentp-$VER" && tar -xf -)
    (cd "$RPMTOP/srcdir" && tar czf "$RPMTOP/SOURCES/opentp-$VER.tar.gz" "opentp-$VER")
    sed "s|^Source0:.*|Source0: opentp-$VER.tar.gz|" packaging/opentp.spec > "$RPMTOP/SPECS/opentp.spec"
    rpmbuild --define "_topdir $RPMTOP" -ba "$RPMTOP/SPECS/opentp.spec" 2>&1 | tail -12 || echo "RPM build échoué (voir ci-dessus)"
    find "$RPMTOP/RPMS" -name '*.rpm' -exec cp {} dist/ \; 2>/dev/null || true
    rm -rf "$RPMTOP"
    echo "RPM : $(ls dist/*.rpm 2>/dev/null)"
else
    echo "rpmbuild absent : .rpm non généré."
fi

echo "Terminé. Sorties dans dist/"
