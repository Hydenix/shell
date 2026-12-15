{
  description = "Nix & home-manager configuration for HyDE, an Arch Linux based Hyprland desktop";

  # Inputs are pinned by tack (.tack/pins.toml), so there is no flake.lock.
  # Every file under ./nix and ./hydenix/modules is a flake-parts module,
  # imported by import-tree.
  outputs =
    { self, ... }@args:
    let
      inputs = (import ./.tack) { overrides = args.tackOverrides or { }; } // {
        inherit self;
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      inputs.import-tree [
        ./nix
        ./hydenix/modules
      ]
    );
}
