# Design : build et exécution sur Linux

Date : 2026-12-26
Branche : feature/linux-build

## Intent

OpenTP compile déjà sur Linux via CMake, mais il n'y a aucun script de build,
aucune instruction README, aucune installation système (icône, .desktop) et la
découverte des polices / du dossier de jeu est incomplète sur Linux. Le but est
de rendre la construction et l'installation aussi simples que sur Mac/Windows,
et de produire des paquets distribuables.

## Goals

- Script `build-linux.sh` : installe les dépendances selon le gestionnaire de paquets
  détecté (apt/dnf/pacman), puis configure et compile via CMake, comme `build-mac.sh`.
- Section README « Build and run (Linux) ».
- Découverte de polices TTF sur Linux (Liberation, DejaVu, Noto, Droid, Cantarell…).
- Autodétection du dossier de jeu sur Linux (Steam, Wine/GOG, dossiers courants).
- Fichier `.desktop` + icône installés par `tools/install-linux.sh`.
- Archive distribuable `dist/OpenTP-linux-x64.tar.gz`.
- Paquet `.deb` (construit à la main via ar+tar+gzip) et `.rpm` (via rpmbuild).

## Non-goals

- Synthèse MIDI système (mode FM fonctionne ; MIDI reste Mac-only).
- AppImage (nécessite linuxdeploy/appimagetool non disponibles partout) : archive +
  install script couvrent le besoin ; AppImage pourra être ajouté plus tard.

## Approaches

- A) Script minimal uniquement : trop peu, laisse l'installation et la découverte
  de polices en l'état (polices bitmap de secours sur beaucoup de distros).
- B) Script + polices + autodétection + .desktop + archive + paquets natifs (retenu) :
  couvre l'expérience complète. Paquets natifs (.deb construit à la main via ar+tar,
  .rpm via rpmbuild) sans dépendre d'outils exotiques.
- C) AppImage : rejeté pour l'instant (outils non disponibles partout).

## Design

- `build-linux.sh` (racine) : détecte le gestionnaire (apt-get/dnf/pacman), installe
  `gcc cmake make sdl2 sdl2_ttf` (noms adaptés), puis `cmake -S . -B build` +
  `cmake --build`. Produit `dist/OpenTP-linux-x64/` (binaire `opentp`, README court),
  `dist/OpenTP-linux-x64.tar.gz`, `dist/opentp_<ver>_amd64.deb` et
  `dist/opentp-<ver>.x86_64.rpm`.
- `tools/install-linux.sh` : copie le binaire dans `~/.local/bin` (ou `/usr/local/bin`
  si root), l'icône dans `~/.local/share/icons/hicolor/256x256/apps/`, le .desktop dans
  `~/.local/share/applications/`, puis `update-desktop-database`.
- `res/opentp.desktop` : fichier .desktop générique.
- `packaging/debian/` : métadonnées .deb (control, postinst, prerm).
- `packaging/opentp.spec` : spec RPM.
- `src/main_sdl.c` : étend `FONT_PATHS` avec des chemins Linux courants.
- `src/setup.c` : étend `setup_autodetect` avec des chemins Linux (Steam, Wine/GOG, ~/Games).
- README : section « Build and run (Linux) » miroir Mac.

## Acceptance

- `./build-linux.sh` sur cette machine produit un binaire qui se lance avec TTF.
- L'archive, le .deb et le .rpm sont créés.
- Le .desktop est installable.
