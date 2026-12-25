# Linux build support Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Make OpenTP build, install and distribute on Linux as easily as on Mac/Windows, with native .deb/.rpm packages.

**Architecture:** Add a `build-linux.sh` orchestrating dependency install, CMake build, tarball, .deb and .rpm; add `tools/install-linux.sh` for per-user install; extend runtime font and game-data discovery for Linux; ship a .desktop file and packaging metadata.

**Tech Stack:** C99, CMake, SDL2, SDL2_ttf, shell, rpmbuild, ar+tar+gzip for .deb.

**Spec:** docs/superpowers/specs/2026-12-26-linux-build-design.md

## Global Constraints

- Version string: 0.1 (matches Info.plist / app).
- Binary name: opentp.
- Install prefix per-user: ~/.local (root: /usr/local).
- No new runtime dependencies beyond SDL2/SDL2_ttf and libc.
- FM music only; MIDI remains Mac-only.

## Review Focus

- Font discovery must not crash if none of the listed paths exist (falls back to bitmap).
- Build script must not fail hard when a package manager is absent (print instructions).
- .deb ar archive must be valid (debian-binary, control.tar.gz, data.tar.gz order).
- Game autodetect must not traverse huge trees; only fixed candidate paths.

---

### Task 1: Extend Linux font paths

**Files:**
- Modify: src/main_sdl.c (FONT_PATHS array)

**Interfaces:**
- Produces: additional candidate paths tried in order before falling back to bitmap.

- [ ] **Step 1: Add Linux font paths to FONT_PATHS**

Edit the `FONT_PATHS[2][8]` array to include Liberation, DejaVu, Noto, Droid, Cantarell, Adwaita paths for both regular (index 0) and bold (index 1). Keep existing entries.

Regular additions:
- /usr/share/fonts/liberation-sans-fonts/LiberationSans-Regular.ttf
- /usr/share/fonts/liberation/LiberationSans-Regular.ttf
- /usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf
- /usr/share/fonts/dejavu-sans-fonts/DejaVuSans.ttf
- /usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
- /usr/share/fonts/google-noto/NotoSans-Regular.ttf
- /usr/share/fonts/noto/NotoSans-Regular.ttf
- /usr/share/fonts/google-droid-sans-fonts/DroidSans.ttf
- /usr/share/fonts/adwaita-sans-fonts/AdwaitaSans-Regular.ttf
- /usr/share/fonts/cantarell/Cantarell-Regular.otf

Bold additions analogous.

- [ ] **Step 2: Build to verify**

Run: `cmake --build build 2>&1 | tail -5` (after configuring build dir). Expect success.

- [ ] **Step 3: Commit**

```bash
git add src/main_sdl.c
git commit -m "feat(linux): add common Linux font paths"
```

---

### Task 2: Extend game data autodetect for Linux

**Files:**
- Modify: src/setup.c (setup_autodetect)

**Interfaces:**
- Consumes: setup_find_data, getenv, snprintf.
- Produces: additional candidate roots checked on all platforms (guarded by !WIN32 or unconditional).

- [ ] **Step 1: Add Linux candidate paths**

In `setup_autodetect`, after the Windows block, add (guarded by `#ifndef _WIN32` or just always guarded by existence) candidate roots:
- $HOME/.steam/steam/steamapps/common/Theme Park
- $HOME/.local/share/Steam/steamapps/common/Theme Park
- $HOME/.wine/drive_c/GOG Games/Theme Park
- $HOME/.wine/drive_c/Program Files/GOG Galaxy/Games/Theme Park
- $HOME/Games/theme-park/drive_c/GOG Games/Theme Park
- $HOME/Games/Theme Park
- /opt/Theme Park
- /opt/theme-park

Use getenv("HOME"). Check each with setup_find_data.

- [ ] **Step 2: Build & commit**

---

### Task 3: .desktop file

**Files:**
- Create: res/opentp.desktop

Content:
```
[Desktop Entry]
Type=Application
Name=OpenTP
Comment=Open reimplementation of Theme Park (Bullfrog, 1994)
Exec=opentp
Icon=opentp
Terminal=false
Categories=Game;
```

- [ ] Commit.

---

### Task 4: install-linux.sh

**Files:**
- Create: tools/install-linux.sh

Behavior: detect prefix (root -> /usr/local else ~/.local), copy binary, icon (convert res/icone.png? just copy png to hicolor/256x256), desktop file, update-desktop-database if available. Make executable.

- [ ] Commit.

---

### Task 5: build-linux.sh

**Files:**
- Create: build-linux.sh (root, executable)

Behavior:
1. cd to script dir.
2. Detect package manager and install deps (gcc, cmake, make, SDL2, SDL2_ttf dev) if missing. Print instructions if none.
3. cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
4. cmake --build build -j
5. Stage dist/OpenTP-linux-x64/: binary, LISEZMOI/README, icon, desktop.
6. Create tarball dist/OpenTP-linux-x64.tar.gz.
7. Build .deb via ar+tar+gzip (packaging/debian).
8. Build .rpm via rpmbuild using spec.

- [ ] Commit.

---

### Task 6: Packaging metadata

**Files:**
- Create: packaging/debian/control
- Create: packaging/debian/postinst
- Create: packaging/debian/prerm
- Create: packaging/opentp.spec

- [ ] Commit.

---

### Task 7: README Linux section

**Files:**
- Modify: README.md

Add "Build and run (Linux)" section after Windows section (or before). Mirror Mac style.

- [ ] Commit.

---

### Task 8: Verify build

Run build-linux.sh, check outputs, test binary launches with TTF, validate deb/rpm.

- [ ] Commit any fixes.
