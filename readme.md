#  NixOS Flake Configuration

My declarative, reproducible system configuration for NixOS managed via [Nix Flakes](https://wiki.nixos.org/wiki/Flakes).

##  Repository Structure

```text
.
├── flake.nix                  # Entrypoint defining inputs and system outputs
├── flake.lock                 # Pinned dependency versions
├── configuration.nix          # System level configuration
├── home.nix                   # User level configuration and imports user level modules
├── hardware-configuration.nix # Auto-generated hardware and filesystem setup
├── modules/                   # User-level dotfiles and packages
│   └── .base.nix              # Nix configuration file template
│   └── desktop-environment/   # Packages for desktop configuration 
│       ├── multi-monitor/     # Configuration for multiple monitor setup
│       └── shell/             # Packages and configuration for shell
│       └── utils/             # Used packages that require configuration 
├── configmodules/             # System-level modules (encrypted dns, flatpak)
│   ├── uwrt/                  # Modules for underwater robotics development
.
```

## Custom Commands 
*Requires the repository to be located at ~/nixos-config*
* **Apply system changes and commit changes:**
  ```bash
  nix-switch
  ```
* **Apply system changes and commit changes as stable:**
  ```bash
  nix-switch stable
  ```
* **Roll back system configuration files to last stable commit**
  ```bash
  nix-rollback
  ```
* **Clean up old generations and garbage collect:**
  ```bash
  nix-cleanup
  ```
  

## Key Inputs & Stack

* **Nixpkgs:** `nixos-unstable`
* **User Environment:** [Home Manager](https://github.com) (integrated as a NixOS module)
