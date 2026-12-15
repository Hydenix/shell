{
  description = "template for hydenix";

  inputs = {
    hydenix.url = "github:Hydenix/shell";
    # nixpkgs, home-manager and nixos-hardware come with hydenix. To use your own,
    # add it here under the same name, for example:
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable"; # if you know what you're doing
  };

  outputs =
    { hydenix, ... }@args:
    let
      system = "x86_64-linux";

      # hydenix's inputs, overridden by anything declared above
      inputs = hydenix.lib.inputs // args;

      hydenixConfig = inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./configuration.nix
        ];
      };

      # Try your configuration in a VM first, without touching your disk:
      #   nix run .#vm
      # Log in as the user from configuration.nix (default password: hydenix),
      # or `ssh -p 2222 hydenix@localhost`. Changes to your configuration need
      # `rm hydenix.qcow2` to discard the old disk image before the next run.
      vmConfig = hydenix.lib.vmConfig {
        inherit inputs;
        nixosConfiguration = hydenixConfig;

        # Everything below is optional. The values shown are the defaults.
        # user = "hydenix";                      # must match users.users in configuration.nix
        # memorySize = 8192;                     # MiB
        # cores = 4;
        # diskSize = 32768;                      # MiB (sparse, only used as it fills)
        # resolution = { x = 1920; y = 1080; };
        # sshPort = 2222;                        # only reachable from this machine
        # autoLogin = false;                     # true skips the login screen
        # extraModules = [ ];                    # extra NixOS modules applied to the VM only
      };
    in
    {
      nixosConfigurations.hydenix = hydenixConfig;
      nixosConfigurations.default = hydenixConfig;
      packages.${system}.vm = vmConfig.config.system.build.vm;
    };
}
