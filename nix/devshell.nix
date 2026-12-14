{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      _module.args.pkgs = import inputs.nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };

      devShells.default = import ../lib/dev-shell.nix { inherit pkgs; };
      formatter = pkgs.nixfmt-tree;
    };
}
