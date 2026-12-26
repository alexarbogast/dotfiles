# Dotfiles

[![Install](https://github.com/alexarbogast/dotfiles/actions/workflows/build-and-publish.yml/badge.svg)](https://github.com/alexarbogast/dotfiles/actions/workflows/build-and-publish.yml)
[![Nix Flake](https://img.shields.io/badge/Nix-flake-5277C3?logo=nixos&logoColor=white)](https://nixos.org/)
[![Home Manager](https://img.shields.io/badge/Home_Manager-7EBAE4?logo=nixos&logoColor=white)](https://github.com/nix-community/home-manager)


Personal dotfiles and development environment configurations.

> **Branch note:** `home-manager` is currently the most up-to-date version of this repository.
> It builds upon the original configuration, retaining the core applications and packages while using a declarative management system with Nix and Home Manager.

## Installation

### 1. Clone the repository

Clone the `home-manager` branch into your home directory:

```bash
git clone --branch home-manager git@github.com:alexarbogast/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

### 2. Install Nix

This repository uses [Nix](https://nixos.org/) and [Home Manager](https://github.com/nix-community/home-manager) to declaratively manage user packages and configuration.

I recommend installing [Determinate Nix](https://determinate.systems/products/nix/), which provides a convenient installation process and enables Flakes by default:

```bash
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

Follow the installer's instructions and restart your terminal if necessary.


### 3. Configure your host (optional)

The repository separates shared user configuration from host-specific settings.

- `home.nix` contains shared packages, applications, fonts, shell configuration, and other user preferences.
- `hosts/` contains configuration specific to individual machines, such as desktop environment settings, graphics drivers, and other host-dependent components.

> [!NOTE]
> The additional *overhead* that comes with managing host-specific configurations is an unavoidable consequence of the declarative management system -- a worthy trade-off in my personal opinion.

If a configuration already exists for your machine, you can skip this step.
Otherwise, you can add your own host configuration:

1. Create a new file under `hosts/`, using your hostname. For example:

   ```text
   hosts/
   ├── ubuntu-desktop.nix
   └── my-new-host.nix
   ```

2. Add your host-specific settings to that file. For example:

   ```nix
   { ... }:

   {
     # Host-specific configuration goes here.
   }
   ```

3. Register the configuration in `flake.nix` under `homeConfigurations`, using the naming convention `username@hostname`.

   For example:

   ```nix
   "uname@my-new-host" = mkHome {
     username = "uname";
     extraModules = [ ./hosts/my-new-host.nix ];
   };
   ```

Home Manager automatically selects a configuration matching the current `username@hostname`. If no host-specific configuration exists, it falls back to the configuration matching the username alone.

This allows shared settings to remain consistent across machines while supporting individual host requirements, such as varying graphics drivers.

### 4. Bootstrap Home Manager

From the root of the repository, activate the Home Manager configuration:

```bash
nix run home-manager/master -- switch --flake .
```

If Home Manager reports that existing files would be clobbered, you can automatically back them up before activating the configuration:

```bash
nix run home-manager/master -- switch -b backup --flake .
```

This preserves conflicting files by renaming them with a `.backup` suffix.

### 5. NVIDIA graphics support (optional)

On non-NixOS Linux distributions, applications installed through Nix may not automatically have access to the host's OpenGL and Vulkan drivers.

Home Manager provides GPU integration for these systems through `targets.genericLinux`. For NVIDIA systems, some additional configuration is required.

First, determine the NVIDIA driver version installed on the host:

```bash
nvidia-smi --query-gpu=driver_version --format=csv,noheader
```

Next, retrieve the hash of the corresponding NVIDIA driver installer. Replace `VERSION` with the version reported by `nvidia-smi`:

```bash
nix store prefetch-file \
  https://download.nvidia.com/XFree86/Linux-x86_64/VERSION/NVIDIA-Linux-x86_64-VERSION.run
```

Add the following to your NVIDIA host configuration (`hosts/<hostname>.nix`):

```nix
{ ... }:

{
  targets.genericLinux.enable = true;

  targets.genericLinux.gpu.nvidia = {
    enable = true;
    version = "VERSION";
    sha256 = "HASH";
  };
}
```

Replace `VERSION` and `HASH` with the values obtained above. The driver version must match the version installed on the host system.

After activating Home Manager, it may print a message requesting that you run a setup script with `sudo`. Run the designated command. This configures the host to expose the graphics libraries to Nix applications and ensures they are available after reboot.

For more information, see the [Home Manager GPU documentation](https://nix-community.github.io/home-manager/index.xhtml#sec-usage-gpu-non-nixos).


## Updating the Configuration

The `hm-switch` shell function provides a convenient way to rebuild and activate the Home Manager configuration.

With no arguments, it automatically selects the configuration based on the current user and hostname:

```bash
hm-switch
```

You can also explicitly select a configuration:

```bash
hm-switch alex
hm-switch uname@my-new-host
```

To update package versions and flake dependencies, run:

```bash
dotfiles # cd to dotfiles directory
nix flake update
hm-switch
```

The `nix flake update` command updates the dependencies pinned in `flake.lock`. Running `hm-switch` then builds and activates the updated configuration.


## Installed Applications

Home Manager declaratively manages the user environment, including packages, fonts, and application configurations.

Some of the applications and tools configured in this repository include:

- **Terminal:** Alacritty
- **Shell:** Bash, Starship, Zoxide
- **Terminal multiplexer:** tmux
- **Editor:** Neovim with NvChad
- **Git:** Lazygit
- **System information:** Fastfetch
- **Fonts:** FiraCode Nerd Font

Additional packages and application configurations are maintained in `home.nix` and the associated configuration directories.


## Bash Shortcuts and Local Setup

The `dotfiles` alias provides a convenient way to navigate to the repository:

```bash
dotfiles
```

Additional shell aliases are defined in `home.nix`, while reusable Bash functions are maintained in `bash/functions.sh`.

Custom aliases can be added to `~/.config/bash/local_aliases.sh` by using the `local_aliases` alias. This file is sourced automatically when it exists and is not managed by Git, allowing local customizations without modifying the repository.

Custom executables and scripts can be added to the user's `~/bin` directory, which is included in `PATH`.

## Neovim

The Neovim configuration is built on [NvChad](https://nvchad.com/) and uses [`nix4nvchad`](https://github.com/nix-community/nix4nvchad) for declarative and reproducible installation and configuration.
LSP servers, formatters, and other development tools are installed through Home Manager using `programs.nvchad.extraPackages`, while [Lazy](https://github.com/folke/lazy.nvim) manages Neovim plugins.

To update Neovim plugins, run `:Lazy sync` within Neovim.
Then, copy the updated lock file into the dotfiles repository and commit the change.

```bash
cp ~/.config/nvim/lazy-lock.json ~/.dotfiles/nvim/lazy-lock.json
```

## Docker 

See the [README.md](./docker/README.md) in the `docker` directory for info on building and testing the dotfiles in an isolated container.

The pre-built docker image can be pulled from github with:

```bash
docker pull ghcr.io/alexarbogast/dotfiles:latest
docker run -it --rm dotfiles:latest
```
