# tide

tide (TIDE, meTapackage-based Integrated Development Environment) packages a
personal Fedora development environment as an RPM.
It is a meta package: the environment is assembled from the required packages
and the configuration files in `skel/`.  It used to be built as a custom image
with image-builder; the RPM is installed on top of Fedora Workstation, so the
desktop environment comes from the base system and is not a dependency.

## Package contents

The package installs the user configuration into `/etc/skel` and the helper
script into `/usr/bin`:

| Source | Installed as |
| --- | --- |
| `skel/.vim/vimrc` | `/etc/skel/.vim/vimrc` |
| `skel/.config/tmux/tmux.conf` | `/etc/skel/.config/tmux/tmux.conf` |
| `skel/.pylintrc` | `/etc/skel/.pylintrc` |
| `skel/.infokey` | `/etc/skel/.infokey` |
| `skel/.local/share/applications/top.desktop` | `/etc/skel/.local/share/applications/top.desktop` |
| `skel/.local/share/applications/screenfetch.desktop` | `/etc/skel/.local/share/applications/screenfetch.desktop` |
| `bin/tide-init.sh` | `/usr/bin/tide-init.sh` |

`screenfetch.desktop` runs screenfetch and then waits for a key press, so the
terminal does not close immediately.

The package requires the tools from the former blueprint: evolution, Nushell,
vifm, ack, vim-enhanced, screenfetch, tmux, cmake, make, global, ctags, gdb,
astyle, rpmlint, python3-pip, pylint, python3-autopep8, octave,
octave-communications, octave-signal, and info.

## Build

The package is built from the checkout on a Fedora system.  The RPM is built in
place from the current working tree, so uncommitted changes are included.

### 1. Install the prerequisites

`rpm-build` provides `rpmbuild`, the only tool needed to build the package:

```bash
sudo dnf install -y rpm-build
```

Install `git` as well if the sources have not been downloaded yet
(`sudo dnf install -y git`).  The runtime packages in the spec are resolved
from the repositories when the RPM is installed, so they do not need to be
installed to build it.

### 2. Get the sources

```bash
git clone https://github.com/OctHe/tide.git
cd tide
```

If the repository is already available, work from that checkout instead.

### 3. Build the RPM

```bash
# --build-in-place builds from the current working tree, so uncommitted
# changes are included in the package.
rpmbuild -bb --build-in-place tide.spec
```

This uses the default `~/rpmbuild` tree for the current user; `rpmbuild`
creates the directories it needs.  The build runs `%check` to verify that
every packaged file is present.  The binary RPM is written to
`~/rpmbuild/RPMS/noarch/`; the path is also printed as the last line of the
`rpmbuild` output.

## Install

```bash
sudo dnf install ~/rpmbuild/RPMS/noarch/tide-*.rpm
```

## Deploy

The RPM does not write into existing users' home directories.  `useradd`
copies `/etc/skel` when it creates a new user, so users that already exist when
the RPM is installed, including the account that runs `dnf install`, are not
changed.

Existing users can copy the package's configuration into their own home
directory with:

```bash
tide-init.sh
```

The installed script reads the files owned by the `tide` RPM from
`/etc/skel`, so the distribution's own skel files (`.bashrc`, `.zshrc`,
`.emacs`, and so on) are not copied over the user's files.  Matching files in
`$HOME` are reported and left untouched; remove them first to replace them.

To change the login shell to Nushell, run:

```bash
sudo chsh -s /usr/bin/nu "$USER"
```

Before uninstalling the `tide` package, change the login shell back to bash.
Removing `tide` can also remove Nushell, which would leave `/usr/bin/nu` as a
missing login shell:

```bash
sudo chsh -s /bin/bash "$USER"
```

## Development

`skel/` is the repository copy of the configuration.  `collect.sh` gathers the
current user's versions back into the repository:

```bash
./collect.sh            # $HOME -> skel/
./collect.sh --dry-run  # show what would be copied
```

Missing files in `$HOME` are skipped.  `collect.sh` is a development helper and
is not installed by the RPM.

To apply the configuration in `/etc/skel` to the current user's home directory,
run the init script:

```bash
tide-init.sh
```

To test changes to the `/etc/skel` configuration, rebuild and reinstall the RPM.


## Docker test environment

The `Dockerfile` prepares a Fedora container with `rpm-build` and a `dev` user
with passwordless sudo.  It does not build the package; the checkout is
bind-mounted into the container so it can be built and installed inside:

```bash
sudo docker build -t fedora-tide .
sudo docker run --rm -it -v "$PWD":/home/dev/tide:z fedora-tide
```

The `:z` volume option relabels the bind mount for SELinux; without it the
container may be denied access to the checkout on Fedora.

Inside the container, build and install the package with the commands from the
`Build` and `Install` sections.  The package is written to `~/rpmbuild` inside
the container.

## TODO

- A browser that supports chromeless mode without address tab.
