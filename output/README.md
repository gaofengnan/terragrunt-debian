<div align="center">

# Terragrunt

> Fork of [dariogriffo/terragrunt-debian](https://github.com/dariogriffo/terragrunt-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**A flexible orchestration tool for Infrastructure as Code written in OpenTofu or Terraform.**

![GitHub Release](https://img.shields.io/github/v/release/gruntwork-io/terragrunt?display_name=tag)
![GitHub License](https://img.shields.io/github/license/gruntwork-io/terragrunt)

</div>

## About

Terragrunt wraps OpenTofu and Terraform so the same modules can be deployed
to many environments without copy-pasting backend and provider settings. A
`terragrunt.hcl` per unit (or a `terragrunt.stack.hcl` for a whole stack)
keeps remote state and inputs DRY, `terragrunt run --all plan` runs every
unit in dependency order, and `dependency` blocks pass one unit's outputs to
another. It also adds hooks, retries, a module catalog and scaffolding.

## OpenTofu or Terraform is needed

Terragrunt runs the `tofu` (OpenTofu) or `terraform` binary; this package
installs neither, and neither Debian nor Ubuntu ships one. Install OpenTofu
(or Terraform) from its upstream first. Terragrunt uses `tofu` when it is on
the `PATH` and falls back to `terraform`; set `TG_TF_PATH` (or `--tf-path`)
to choose a binary explicitly.

`git` is recommended: Terragrunt runs it to fetch `git::` module sources.

## Shell completion

Bash completion is installed system-wide; the binary answers completion
requests itself, so there is no need to run `terragrunt --install-autocomplete`.

## Updates

Terragrunt has no self-updater. Updates come through apt.

**[Read the documentation](https://docs.terragrunt.com/)**
