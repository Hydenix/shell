# The packages in hydenix/sources: as an overlay, and as flake outputs built
# with that same overlay, so `nix build` gives what a hydenix system would use.
{ self, inputs, ... }:
{
  flake.overlays.default = import ../hydenix/sources/overlay.nix { inherit inputs; };

  perSystem =
    { system, ... }:
    let
      hydenixPkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ self.overlays.default ];
      };
    in
    {
      # hyde-gallery is left out: its source hash is empty, so it cannot build.
      packages = {
        inherit (hydenixPkgs)
          Bibata-Modern-Ice
          Tela-circle-dracula
          hyde
          pokego
          python-pyamdgpuinfo
          ;
      };

      # Sets of packages do not fit in `packages`. `callPackage` adds the
      # `override` helpers to them, which are not themes.
      legacyPackages =
        let
          onlyPackages = set: removeAttrs set [
            "override"
            "overrideDerivation"
          ];
        in
        {
          themes = onlyPackages hydenixPkgs.hydenix-themes;
          sddm-themes = onlyPackages hydenixPkgs.hydenix-sddm-theme;
        };
    };
}
