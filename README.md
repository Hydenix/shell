<p align="center">
  <img alt="header" src="https://shieldcn.dev/header/glow.svg?title=hydenix&amp;subtitle=nix+shell+for+HyDE&amp;logo=https%3A%2F%2Fraw.githubusercontent.com%2FHydenix%2F.github%2Fmain%2Fimg%2Fhydenix-icon-snowflake-hex-dark.svg&amp;mode=dark" />
</p>

<p align="center">
  <a href="https://github.com/Hydenix/shell"><img alt="GitHub stars" src="https://shieldcn.dev/github/Hydenix/shell/stars.svg" /></a>
  <a href="https://github.com/Hydenix/shell/releases"><img alt="Release" src="https://shieldcn.dev/github/Hydenix/shell/release.svg" /></a>
  <a href="https://github.com/Hydenix/shell/commits"><img alt="Last commit" src="https://shieldcn.dev/github/Hydenix/shell/last-commit.svg" /></a>
  <a href="https://github.com/Hydenix/shell/blob/HEAD/LICENSE"><img alt="License" src="https://shieldcn.dev/github/Hydenix/shell/license.svg" /></a>
  <a href="https://github.com/Hydenix/shell/actions/workflows/flake-check.yml"><img alt="CI status" src="https://github.com/Hydenix/shell/actions/workflows/flake-check.yml/badge.svg" /></a>
  <a href="https://discord.gg/AYbJ9MJez7"><img alt="Discord members" src="https://shieldcn.dev/discord/members/AYbJ9MJez7.svg" /></a>
</p>

<div align="center"> 

<video alt="Demo" src="https://github.com/user-attachments/assets/7f8fadc8-e293-4482-a851-e9c6464f5265"></video>

</div>

## Overview

A NixOS and Home Manager configuration for [HyDE](https://github.com/HyDE-Project/HyDE).

- ❄️ Declarative `hydenix` and `hydenix.hm` options
- 🧩 Extend, disable or override any module
- 🖥️ Close feature parity with HyDE
- 🎨 Every community theme, packaged in [gallery](https://github.com/Hydenix/gallery)
- ↩️ Reproducible environments with easy rollbacks
- 📜 Version control for your entire desktop

## requirements

- a minimal install of NixOS — follow instructions on [nixos.org](https://nixos.org/download/#nixos-iso)

> [!IMPORTANT]
> some functional programming experience is recommended.\
> new to nix? see [nix resources](./template/docs/faq.md#how-do-i-learn-more-about-nix) or ask in [discussions](https://github.com/Hydenix/shell/discussions) / [discord](https://discord.gg/AYbJ9MJez7).

## quick start

```bash
# create a directory and initialise the template
mkdir hydenix && cd hydenix
nix flake init -t github:Hydenix/shell

# generate your hardware configuration
sudo nixos-generate-config --show-hardware-config > hardware-configuration.nix

# track with git (required for flakes)
git init && git add .

# build and switch
sudo nixos-rebuild switch --flake .#hydenix
```

`flake.lock` pins your version, so you don't need tack. To move to a newer one:

```sh
nix flake update hydenix
sudo nixos-rebuild switch --flake .#hydenix
```

See the full [installation guide](./template/docs/installation.md) for details.

## documentation

| | |
|---|---|
| [installation](./template/docs/installation.md) | step-by-step setup guide |
| [module options](./template/docs/options.md) | all `hydenix.*` and `hydenix.hm.*` options with examples |
| [upgrading](./template/docs/upgrading.md) | how to upgrade, downgrade, or pin a version |
| [faq](./template/docs/faq.md) | common questions and customisation tips |
| [troubleshooting](./template/docs/troubleshooting.md) | diagnosing nix errors and system issues |
| [contributing](./template/docs/contributing.md) | commit conventions and pull request process |
| [community configs](./template/docs/community.md) | real-world configurations from the community |

## working on hydenix

`nix develop` (or `direnv allow`) opens the dev shell. Inputs are pinned in
`.tack/pins.toml`; run `tack update` to move them.

Every file under `nix/` and `hydenix/modules/` is a flake-parts module. A new
file under `hydenix/modules/` is picked up without an import, and adds to the
NixOS or Home Manager module like this:

```nix
{ flake.modules.homeManager.hydenix = { config, lib, ... }: { }; }
```

The packages under `hydenix/sources` can be built on their own:

```bash
nix build .#pokego
nix build .#themes.BlueSky
nix build .#themes.'"Tokyo Night"'   # quote names that contain spaces
nix build .#sddm-themes.Agency
```

To depend on hydenix from your own flake, use `inputs.hydenix.lib.inputs` to
reach its inputs.

## hydenix vm

if your system supports virtualisation, the NixOS VM is a great way to try hydenix without installing it.

```bash
# run directly from the flake (no install required)
nix run github:Hydenix/shell
```

the VM gets 8 GiB of RAM, 4 cores and a sparse 32 GiB disk by default, and needs KVM on the host. log in as `hydenix` (password `hydenix`), or over ssh, which is forwarded to `localhost:2222` and is only reachable from your own machine.

to run your own configuration in the VM, use the template's `vm` output (`nix run .#vm`). it can be tuned from `flake.nix`:

```nix
hydenix.lib.vmConfig {
  inherit inputs;
  nixosConfiguration = hydenixConfig;
  memorySize = 16384;                  # MiB
  cores = 8;
  resolution = { x = 2560; y = 1440; };
  autoLogin = true;                    # skip the login screen
}
```

> [!NOTE]
> any configuration changes require the VM to be rebuilt. run `rm hydenix.qcow2` to discard the old image.

if you run into issues, see the [VM guide](./template/docs/faq.md#how-do-i-run-hyprland-in-a-vm).

<p align="center">
  <img alt="star history" src="https://shieldcn.dev/chart/github/stars/Hydenix/shell.svg?logo=false" />
</p>

<p align="center">
  <img alt="issues over time" src="https://shieldcn.dev/chart/github/issues/Hydenix/shell.svg" />
</p>

<p align="center">
  <a href="https://github.com/Hydenix/shell/graphs/contributors"><img alt="contributors" src="https://shieldcn.dev/contributors/Hydenix/shell.svg?mode=dark" /></a>
</p>
