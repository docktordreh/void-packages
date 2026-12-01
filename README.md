# docktordreh/void-packages

Unofficial package repository for **Void Linux**. It adds packages that are unavailable or difficult to build on **aarch64**.

Current packages:

* `bitwarden-desktop` for `aarch64` and `x86_64`
* `cloudfoundry-cli`, the Cloud Foundry `cf` CLI for `aarch64` and `x86_64`
* `fluffychat`, a Matrix messaging client for `aarch64` and `x86_64`
* `jlcone` for `x86_64`
* `ladybird` for `aarch64` and `x86_64`
* `openscad-dev` for `aarch64` and `x86_64`
* `pandoc` for `aarch64`
* `zen-browser` for `aarch64` and `x86_64`
* `vagrant` for `aarch64`
* `steam` (Valve's native arm64 client) for `aarch64`
* `xwayland-satellite` with a fix for stale X screen sizes, for `aarch64` and `x86_64`
* `linux-virt`, a kernel for virtual machine guests on `aarch64` and `x86_64`
* `sbx`, Docker Sandboxes CLI for `aarch64` and `x86_64`
* `orcaslicer`, G-code generator for `aarch64` and `x86_64`
* `teams-for-linux`, an unofficial Microsoft Teams client for `aarch64` and `x86_64`
* `hex`, local voice dictation for `aarch64` and `x86_64`

[![Void Linux](https://img.shields.io/badge/Void_Linux-packages-478061?logo=linux)](https://voidlinux.org/)
[![Build](https://img.shields.io/github/actions/workflow/status/docktordreh/void-packages/build.yml?label=build\&logo=githubactions)](https://github.com/docktordreh/void-packages/actions)
[![Release](https://img.shields.io/github/v/release/docktordreh/void-packages?logo=github)](https://github.com/docktordreh/void-packages/releases)

## Repository

Add the repository:

```sh
printf '%s\n' \
  'repository=https://github.com/docktordreh/void-packages/releases/latest/download' \
  | sudo tee /etc/xbps.d/docktordreh.conf
```

Then synchronize XBPS:

```sh
sudo xbps-install -S
```

On first use, verify and accept the repository signing key fingerprint.

## Packages

| Package              | Architectures       | Description                                  |
| -------------------- | ------------------- | -------------------------------------------- |
| `bitwarden-desktop`  | `aarch64`, `x86_64` | Bitwarden password manager desktop client   |
| `cloudfoundry-cli`   | `aarch64`, `x86_64` | Official Cloud Foundry command line client  |
| `fluffychat`         | `aarch64`, `x86_64` | FluffyChat Matrix messaging client          |
| `jlcone`             | `x86_64`            | JLCPCB desktop client                       |
| `ladybird`           | `aarch64`, `x86_64` | Ladybird web browser (alpha)                 |
| `openscad-dev`       | `aarch64`, `x86_64` | Solid 3D CAD modeller                       |
| `pandoc`             | `aarch64`           | Universal converter between markup formats  |
| `zen-browser`        | `aarch64`, `x86_64` | Zen Browser binary package                   |
| `vagrant`            | `aarch64`           | Tool for building development environments   |
| `steam`              | `aarch64`           | Valve's native arm64 Steam client           |
| `xwayland-satellite` | `aarch64`, `x86_64` | Xwayland for niri, with the stale-size fix   |
| `linux-virt`         | `aarch64`, `x86_64` | Linux kernel for virtual machine guests      |
| `linux-virt-headers` | `aarch64`, `x86_64` | Matching kernel headers                      |
| `sbx`                | `aarch64`, `x86_64` | Docker Sandboxes CLI                        |
| `orcaslicer`         | `aarch64`, `x86_64` | G-code generator for 3D printers             |
| `teams-for-linux`    | `aarch64`, `x86_64` | Unofficial Microsoft Teams desktop client    |
| `hex`                | `aarch64`, `x86_64` | Local voice dictation                       |

### FluffyChat

Install with `sudo xbps-install fluffychat`. The package uses the official
[FluffyChat 2.11.3 Linux bundles and source release](https://github.com/krille-chan/fluffychat/releases/tag/v2.11.3).
Newer Linux bundles require a newer glibc than Void currently ships.
For local database encryption, run a Secret Service provider such as
`gnome-keyring` in your desktop session.

### Teams for Linux

Install with `sudo xbps-install teams-for-linux`. This package uses the glibc
builds from the [unofficial Teams for Linux project](https://github.com/IsmaelMartinez/teams-for-linux/releases).
It uses Chromium's sandbox with unprivileged user namespaces. If your
organization requires Microsoft's supported client, use [Teams on the web](https://teams.microsoft.com/).

### Hex

Install Hex with:

```sh
sudo xbps-install hex
```

Hex runs as the logged-in user. To have runit manage it with turnstile, link
the packaged service into the user's service directory and check its status:

```sh
mkdir -p ~/.config/service
ln -s /usr/share/hex/runit/hex ~/.config/service/hex
sv status ~/.config/service/hex
```

The package is built from a pinned commit of the runit-enabled Hex fork for
both supported architectures.

### Zen Browser

Install with:

```sh
sudo xbps-install zen-browser
```

The package uses the upstream Zen Browser binary for each architecture.

### Ladybird

```sh
sudo xbps-install ladybird
```

The package repackages the official Ladybird alpha binaries for glibc-based
Void Linux. The version is pinned and excluded from this repository’s
automatic updater.

## Build Google Chrome locally

`bin/build-google-chrome` clones the current upstream `void-packages` tree into
a temporary directory, enables restricted packages, and builds `google-chrome`.
The resulting `.xbps` file is copied to the directory where you run the command.

Run it from any directory:

```sh
/path/to/void-packages/bin/build-google-chrome
```

Set `OUTPUT_DIR` to choose another destination. The build requires Git and the
normal tools used by `xbps-src`.

### vagrant

Void only ships `vagrant` in its `nonfree` repository for `x86_64`. This
package mirrors Void's template and builds it for `aarch64`; the updater tracks
Void's version, revision and checksum.

Install with:

```sh
sudo xbps-install vagrant
```

### Pandoc

```sh
sudo xbps-install pandoc
```

This package repackages Pandoc's Linux ARM64 release tarball for `aarch64`.
The updater tracks the version and revision in Void's Pandoc template.
Void's separate Pandoc filter packages are not included.

### steam

Void ships `steam` for x86 only. This package installs Valve's launcher files
with Valve's native arm64 client (the one the Steam Frame runs) as the
bootstrap. Valve has not announced this client for desktop Linux. On first
start, `steam` unpacks it to `~/.local/share/Steam`, and the client then
updates itself from Valve's `linuxarm64` channel. The updater follows Valve's
`steam_client_linuxarm64` manifest and the launcher version in Void's
template.

Native arm64 games run directly. x86 games depend on the compatibility tools
(Proton, FEX) the client downloads itself; this package does not add an x86
emulator.

```sh
sudo xbps-install -S steam
```

### xwayland-satellite

Void's `xwayland-satellite` with
[Supreeeme/xwayland-satellite#495](https://github.com/Supreeeme/xwayland-satellite/pull/495).
On niri and other Smithay-based compositors, the X screen lagged one output
mode change behind, so X11 apps kept the previous size after a resize, for
example after resizing a VM window. The updater tracks Void's template and
uses its revision plus one, so this build replaces Void's package of the same
version. Remove the package once a release with the fix reaches Void.

```sh
sudo xbps-install -Su xwayland-satellite
```

### linux-virt

`linux-virt` is a Void kernel flavor for virtual machine guests.

It includes general-purpose guest and VirtIO support while omitting hardware support that virtual machines do not need.

The package tracks Void's current kernel series and patch release. Its
checked-in architecture configs are generated from Void's matching baseline
with the fragments in the active `srcpkgs/linux-virt<series>/files/config/`
directory. When Void moves to a new series, the updater creates a new
`linux-virt<series>` package, updates both kernel and headers meta dependencies,
and retains the five newest series for co-installable upgrades.

Regenerate and validate the active series with:

```sh
REGENERATE_CONFIGS=1 bash srcpkgs/linux-virt6.18/update.sh
```

## Automation

GitHub Actions handles package builds, signing, releases, and automatic updates where supported.
The Build workflow also accepts a comma-separated `package` dispatch input
(for example, `ladybird,pandoc`) to build only those packages and their
dependencies. Other pending changes remain queued for the next full build.

## Disclaimer

This is an unofficial repository and is not affiliated with the Void Linux project.
