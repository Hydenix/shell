{ self, inputs, ... }:
{
  flake = {
    homeModules.default = self.modules.homeManager.hydenix;
    nixosModules.default = self.modules.nixos.hydenix;

    lib = {
      vmConfig = import ../lib/vms/nixos-vm.nix;

      # hydenix's own inputs, for configs that use them
      # (`inputs.hydenix.lib.inputs.home-manager`). Without flake inputs,
      # `inputs.hydenix.inputs` is empty.
      inputs = removeAttrs inputs [
        "self"
        "__functor"
      ];
    };

    templates.default = {
      path = ../template;
      description = "Template for hydenix configuration";
    };

    nixosConfigurations.default = import ../lib/config { inherit inputs; };
  };
}
