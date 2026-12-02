Name:           cf20-touch-mode
Version:        0.1
Release:        1%{?dist}
Summary:        Touchscreen and pen mode management for Panasonic Toughbook CF-20
License:        MIT
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
Requires:       python3, polkit

%description
Set and Reset eGalax EXC3104 Touch/Pen Controller Modes (0eef:c066)
on Panasonic Toughbook CF-20 Mk2 (pen-touch, pen, touch, glove, water), including
udev/systemd rules, polkit and widgets for KDE Plasma 6.

%prep
%setup -q

%install
install -Dm0755 cf20-touch-mode %{buildroot}%{_bindir}/cf20-touch-mode
install -Dm0644 99-cf20-touch-mode.rules %{buildroot}%{_udevrulesdir}/99-cf20-touch-mode.rules
install -Dm0644 cf20-touch-mode-resume.service %{buildroot}%{_unitdir}/cf20-touch-mode-resume.service
install -Dm0644 50-cf20-touch-mode.rules %{buildroot}%{_datadir}/polkit-1/rules.d/50-cf20-touch-mode.rules
install -dm0755 %{buildroot}%{_sharedstatedir}/cf20-touch-mode

install -Dm0644 plasmoid/metadata.json %{buildroot}%{_datadir}/plasma/plasmoids/org.kde.plasma.cf20touchmode/metadata.json
install -Dm0644 plasmoid/contents/ui/main.qml %{buildroot}%{_datadir}/plasma/plasmoids/org.kde.plasma.cf20touchmode/contents/ui/main.qml

%post
%systemd_post cf20-touch-mode-resume.service
systemctl enable cf20-touch-mode-resume.service >/dev/null 2>&1 || :
udevadm control --reload-rules >/dev/null 2>&1 || :
udevadm trigger --subsystem-match=hidraw --attr-match=idVendor=0eef --attr-match=idProduct=c066 >/dev/null 2>&1 || :

%preun
%systemd_preun cf20-touch-mode-resume.service

%postun
%systemd_postun cf20-touch-mode-resume.service
udevadm control --reload-rules >/dev/null 2>&1 || :

%files
%{_bindir}/cf20-touch-mode
%{_udevrulesdir}/99-cf20-touch-mode.rules
%{_unitdir}/cf20-touch-mode-resume.service
%{_datadir}/polkit-1/rules.d/50-cf20-touch-mode.rules
%{_datadir}/plasma/plasmoids/org.kde.plasma.cf20touchmode/
%dir %{_sharedstatedir}/cf20-touch-mode
