{
  description = "template for hydenix";

  inputs = {
    hydenix.url = "github:ClementBobin/hydenix";
    # nixpkgs, home-manager and nixos-hardware come with hydenix. To use your own,
    # add it here under the same name, for example:
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # if you know what you're doing
  };

  outputs =
    { hydenix, ... }@args:
    let
      # hydenix's inputs, overridden by anything declared above
      inputs = hydenix.lib.inputs // args;

      hydenixConfig = inputs.nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./configuration.nix
        ];
      };
      vmConfig = hydenix.lib.vmConfig {
        inherit inputs;
        nixosConfiguration = hydenixConfig;
      };
    in
    {
      nixosConfigurations.hydenix = hydenixConfig;
      nixosConfigurations.default = hydenixConfig;
      packages."x86_64-linux".vm = vmConfig.config.system.build.vm;
    };
}
