![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/terragrunt-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/terragrunt-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/terragrunt-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/terragrunt-debian)

<h1>
   <p align="center">
     <a href="https://terragrunt.com/"><img src="https://github.com/dariogriffo/terragrunt-debian/blob/main/terragrunt-logo.svg" alt="Terragrunt Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/terragrunt-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>Terragrunt for Debian
   </p>
</h1>
<p align="center">
 Terragrunt is a flexible orchestration tool that allows Infrastructure as Code written in OpenTofu/Terraform to scale.
</p>

# Terragrunt for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [Terragrunt](https://github.com/gruntwork-io/terragrunt/) hosted at [deb.griffo.io](https://deb.griffo.io)

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- i386 (32-bit x86) - Debian only (Ubuntu has no i386 release)

Upstream publishes no armhf, ppc64el, riscv64 or s390x Linux binaries, so those
architectures are not available.

Terragrunt is a statically linked Go binary. Its only dependency is
`ca-certificates`; `git` is recommended, for `git::` module sources.

### OpenTofu or Terraform is not included

Terragrunt runs the `tofu` (OpenTofu) or `terraform` binary, and this package
installs neither: neither Debian nor Ubuntu ships one, and Terraform's licence
(BUSL) is not open source. Install [OpenTofu](https://opentofu.org/docs/intro/install/deb/)
(or Terraform) from its upstream. Terragrunt uses `tofu` when it is on the
`PATH` and falls back to `terraform`; set `TG_TF_PATH` to choose a binary.

### Updates come through apt

Terragrunt has no self-updater. Bash completion is installed system-wide, so
`terragrunt --install-autocomplete` (which edits `~/.bashrc`) isn't needed.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the Terragrunt source code, see
[Terragrunt](https://github.com/gruntwork-io/terragrunt/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-terragrunt-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-terragrunt-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/terragrunt-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y terragrunt
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/terragrunt-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <terragrunt_version> <build_version> <architecture>
# Example: ./build.sh 1.2.4 1 arm64
```

### Build for all architectures
```sh
./build.sh <terragrunt_version> <build_version> all
# Example: ./build.sh 1.2.4 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, i386)

## Disclaimer

- This repo is not open for issues related to Terragrunt. This repo is only for _unofficial_ Debian packaging.
