{ self, inputs, ... }:
{
  perSystem =
    { system, self', ... }:
    {
      packages = {
        # Use the VM configuration as default
        default =
          (import ../lib/vms/nixos-vm.nix {
            inherit inputs;
            nixosConfiguration = self.nixosConfigurations.default;
          }).config.system.build.vm;

        # Helper to manage hyde updates
        hyde-update = import ../lib/hyde-update { inherit inputs; };

        # HyDE binaries, for building
        hyq = inputs.hyq.packages.${system}.default;
        hydectl = inputs.hydectl.packages.${system}.default;
        hyde-config = inputs.hyde-config.packages.${system}.default;
      };

      checks = {
        inherit (self'.packages) hyq hydectl hyde-config;
      };
    };
}
