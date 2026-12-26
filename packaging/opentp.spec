%define debug_package %{nil}

Name:           opentp
Version:        0.1
Release:        1%{?dist}
Summary:        Open reimplementation of Theme Park (Bullfrog, 1994)

License:        MIT
URL:            https://github.com/nexolud/OpenTP
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  gcc, cmake, make, SDL2-devel, SDL2_ttf-devel
Requires:       SDL2, SDL2_ttf

%description
OpenTP is a full, hand-written reimplementation of the Theme Park engine
in C99 + SDL2. No game data is included; the player provides their own
copy of Theme Park.

%prep
%setup -q

%build
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j

%install
install -Dm755 build/opentp %{buildroot}%{_bindir}/opentp
install -Dm644 res/icone.png %{buildroot}%{_datadir}/icons/hicolor/256x256/apps/opentp.png
install -Dm644 res/opentp.desktop %{buildroot}%{_datadir}/applications/opentp.desktop

%files
%{_bindir}/opentp
%{_datadir}/icons/hicolor/256x256/apps/opentp.png
%{_datadir}/applications/opentp.desktop

%changelog
* Sat Dec 26 2026 OpenTP contributors - 0.1-1
- Initial Linux package
