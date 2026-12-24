![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/ouch-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/ouch-debian)

<img src="ouch-logo.png" alt="ouch" width="152" align="right">

# ouch for Debian and Ubuntu

> Fork of [dariogriffo/ouch-debian](https://github.com/dariogriffo/ouch-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts that produce **unofficial** Debian and
Ubuntu packages (`.deb`) of the latest [ouch](https://github.com/ouch-org/ouch)
release, hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz).

ouch (Obvious Unified Compression Helper) compresses and decompresses files
and directories with one command, picking the format from the file
extension:

```sh
ouch decompress a.zip b.tar.gz c.7z
ouch compress one.txt two.txt archive.zip
ouch list archive.tar.gz --tree
```

Formats: tar, zip, 7z, gz, xz, lzma, lzip, bz/bz2, bz3, lz4, sz (Snappy),
zst, br, and rar (decompress and list only). Every codec is built in.

Supported suites: Debian **bookworm, trixie, forky, sid** and Ubuntu **jammy,
noble, questing, resolute, stonking**. Architectures: **amd64, arm64 and
armhf** (upstream's x86_64, aarch64 and armv7 builds; a Raspberry Pi on a
32-bit OS takes armhf). Other architectures are not built.

## How it is built

- **Upstream's release binaries, repackaged.** One `.deb` per architecture
  for every suite, versioned `<version>-<build>~griffo`, from upstream's
  glibc tarballs (`ouch-<target>.tar.gz`). They need glibc 2.34 and
  libstdc++ from GCC 11 (`GLIBCXX_3.4.29`), so every suite, jammy
  included, can run them: `Depends: libc6 (>= 2.34), libgcc-s1 (>= 4.3),
  libstdc++6 (>= 11)`.
- **Man pages and completions**: `ouch(1)`, `ouch-compress(1)`,
  `ouch-decompress(1)`, `ouch-list(1)`, and completions for bash, fish and
  zsh.
- **Tested before release**: each package is installed on jammy, bookworm,
  resolute and sid (arm64 and armhf under QEMU) and round-trips files
  through tar.gz, zip, 7z, tar.zst, tar.xz and tar.bz3.

## Licence

ouch is MIT. Upstream's builds also include RAR decompression, which
compiles RARLAB's **UnRAR** source into the binary; that part is under the
UnRAR licence (freeware: it may be redistributed inside other software
packages, but not used to re-create RAR compression). Both texts are in
`/usr/share/doc/ouch/copyright`.

## Install / Update

### The Debian way (apt)

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install ouch
```

### Manual installation

1. Download the `.deb` for your architecture from the
   [Releases](https://github.com/gaofengnan/ouch-debian/releases) page.
2. Install it:

```sh
sudo apt install ./ouch_*.deb
```

## Building locally

Requires Docker and `dpkg-dev`:

```sh
./build_debian.sh 0.8.3 1 all   # -> ouch_0.8.3-1~griffo_{amd64,arm64,armhf}.deb
./build_src.sh    0.8.3 1       # -> *.dsc / *.orig.tar.gz / *.debian.tar.xz
```

## How releases work

A scheduled workflow (`check-upstream.yml`) compares the latest ouch release
with the latest release published here and, once upstream's three Linux
tarballs are attached, dispatches `release.yml`. That validates the upstream
licence (MIT), builds the three packages and the source package, smoke-tests
them and publishes a GitHub Release tagged `<version>+<build>`.

## Disclaimer

- This is an unofficial community packaging project, not affiliated with
  the ouch project. For ouch itself, see
  [ouch-org/ouch](https://github.com/ouch-org/ouch).
- This repo is not for ouch bug reports, only for the Debian packaging.
- Inspired by the packaging approach of
  [neovim-debian](https://github.com/dariogriffo/neovim-debian).
