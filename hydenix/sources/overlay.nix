{ inputs }:

final: prev:
let
  # Helper function to import a package
  callPackage = prev.lib.callPackageWith (prev // packages // inputs);

  # Define all packages
  packages = {
    # Additional packages
    pokego = callPackage ./pokego.nix { };
    python-pyamdgpuinfo = callPackage ./python-pyamdgpuinfo.nix { };
    Tela-circle-dracula = callPackage ./Tela-circle-dracula.nix { };
    Bibata-Modern-Ice = callPackage ./Bibata-Modern-Ice.nix { };
    hyde = callPackage ./hyde.nix { inherit inputs; };
    hydenix-sddm-theme = import "${inputs.hydenix-themes}/sddm" { pkgs = prev; };
    # The community themes (hyde-gallery) and the SDDM themes live in their own repo.
    hydenix-themes = import "${inputs.hydenix-themes}/themes" { pkgs = prev; };
    hyq = inputs.hyq.packages.${prev.stdenv.hostPlatform.system}.default;
    hydectl = inputs.hydectl.packages.${prev.stdenv.hostPlatform.system}.default;
    hyde-config = inputs.hyde-config.packages.${prev.stdenv.hostPlatform.system}.default;
    zen-browser = inputs.zen-browser.packages.${prev.stdenv.hostPlatform.system}.default;
  };
in
packages
