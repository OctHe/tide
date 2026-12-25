Name:           tide
# The date is the version; Release is only the field rpmbuild requires.
Version:        20261223
Release:        1
Summary:        Development environment based on a meta package

License:        MIT
URL:            https://github.com/OctHe/tide

BuildArch:      noarch

# The package is installed on top of Fedora Workstation; the desktop is
# provided by the base system.

# GNOME mail client
Requires:       evolution
# Terminal mail client
Requires:       mutt

# Shell
Requires:       nushell

# Terminal file namager
Requires:       vifm

# Search tool
Requires:       ack

# Editor
Requires:       vim-enhanced

# Terminal
Requires:       screenfetch
Requires:       tmux

# Development suite
Requires:       cmake
Requires:       make
Requires:       git
Requires:       global
Requires:       ctags
# Archived: C function caller search.
# Requires:       cscope
Requires:       gdb
# Perl package manager
Requires:       perl-App-cpanminus
# Graph visualization
Requires:       graphviz

# C/C++ formatter and linter
Requires:       astyle
# RPM spec linter used by the vim configuration.
Requires:       rpmlint

# Python suite
Requires:       python3-pip
Requires:       pylint
Requires:       python3-autopep8

# Node.js
Requires:       nodejs
Requires:       pnpm

# Numerical computation
# octave requires openh264, which is not in Fedora's main mirrors but in Cisco's
# fedora-cisco-openh264 repo. The Cisco's repo is unstable on some networks.
Requires:       octave
Requires:       octave-communications
Requires:       octave-signal

# Highlight info
Requires:       info

%description
tide (TIDE, meTapackage-based Integrated Development Environment) packages a
personal Fedora development environment as an RPM. It installs the default user
environment into /etc/skel and provides tide-init.sh to copy that configuration
into an existing user's home directory.

%prep
# Nothing to unpack; the RPM is built from the working tree.

%build

%check
# There is no test suite; make sure every packaged file is present.
for f in \
    skel/.vim/vimrc \
    skel/.config/tmux/tmux.conf \
    skel/.pylintrc \
    skel/.infokey \
    skel/.local/share/applications/top.desktop \
    skel/.local/share/applications/screenfetch.desktop \
    bin/tide-init.sh; do
    test -s "$f"
done
# tide-init.sh is installed as an executable, so make sure the source file
# keeps its executable bit; test -s above only checks that it is non-empty.
test -x bin/tide-init.sh

%install
# %{buildroot} is the staging tree for the build: files are installed under it
# (not into the running system's root) and rpmbuild packages only those files.
# They are copied to the real root when the RPM is installed.
# %{_sysconfdir} expands to /etc, and %{_bindir} to /usr/bin, on Fedora.
install -d %{buildroot}%{_sysconfdir}/skel
cp -a skel/. %{buildroot}%{_sysconfdir}/skel/
install -D -m 0755 bin/tide-init.sh %{buildroot}%{_bindir}/tide-init.sh

# Files from %{buildroot} that belong to the package; paths are relative to the
# target system root.
%files
%license LICENSE
%doc README.md

%{_bindir}/tide-init.sh

%dir %{_sysconfdir}/skel/.vim
%config(noreplace) %{_sysconfdir}/skel/.vim/vimrc

%dir %{_sysconfdir}/skel/.config
%dir %{_sysconfdir}/skel/.config/tmux
%config(noreplace) %{_sysconfdir}/skel/.config/tmux/tmux.conf

%config(noreplace) %{_sysconfdir}/skel/.pylintrc
%config(noreplace) %{_sysconfdir}/skel/.infokey

%dir %{_sysconfdir}/skel/.local
%dir %{_sysconfdir}/skel/.local/share
%dir %{_sysconfdir}/skel/.local/share/applications
%config(noreplace) %{_sysconfdir}/skel/.local/share/applications/top.desktop
%config(noreplace) %{_sysconfdir}/skel/.local/share/applications/screenfetch.desktop
