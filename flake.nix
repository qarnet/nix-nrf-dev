{
  description = "Nix shell for Nordic NCS development and OpenOCD flashing";

  inputs = {
    # nixos-unstable: Nixpkgs packages nRF Util core (see
    # pkgs/by-name/nr/nrfutil); flake.lock pins the exact revision.
    # nix/backends/nrfutil/package.nix pins sdk-manager 1.17.0 separately to
    # a versioned Nordic archive, so a consumer's follows input cannot silently
    # change the SDK/toolchain manager contract.
    # Consumers can replace this revision via
    # `inputs.nix-nrf-dev.inputs.nixpkgs.follows = "nixpkgs"`, which selects
    # the Nixpkgs core and normal optional extension versions.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    # Post-1.53.0 revision with the MCP SDK fix. Version 1.54 removed
    # `task complete`, which keeps finished work separate from dropped tasks.
    # Keep the CLI's own Nixpkgs separate from consumer inputs.
    backlog-md.url = "github:MrLesk/Backlog.md/90aff8a4468d889a3d19583c20754b092a165e4f";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    treefmt-nix,
    git-hooks,
    backlog-md,
    ...
  }: let
    # Emit all supported hosts purely; Nix's CLI selects the current system.
    supportedSystems = builtins.attrNames (import ./nix/platforms.nix);
  in
    flake-utils.lib.eachSystem supportedSystems (
      system:
        import ./nix/flake/per-system.nix {
          inherit
            self
            system
            nixpkgs
            treefmt-nix
            git-hooks
            backlog-md
            ;
        }
    )
    // {
      # Minimal NixOS module: activate the packaged upstream OpenOCD
      # udev rules (60-openocd.rules) for the current system, so CMSIS-DAP
      # and J-Link nodes get MODE="660", GROUP="plugdev", TAG+="uaccess"
      # without hand-written rules. The module exposes no options and sets
      # only `services.udev.packages`; it does NOT create the `plugdev`
      # group or modify users. Group creation and user membership are
      # explicit host policy the consumer must configure:
      #
      #   users.groups.plugdev = {};
      #   users.users.<username>.extraGroups = [ "plugdev" ];
      #
      # Direct `services.udev.packages` configuration (docs/hardware.md) is
      # the primary least-intrusive path; this named module is a convenience
      # equivalent that contributes no host policy beyond the package list.
      #
      # Consumer:
      #   imports = [ nix-nrf-dev.nixosModules.udevRules ];
      nixosModules.udevRules = {pkgs, ...}: {
        services.udev.packages = [
          self.packages.${pkgs.stdenv.hostPlatform.system}.udev-rules
        ];
      };
    };
}
