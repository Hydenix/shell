# QEMU VM for trying hydenix (or your own hydenix config) without installing it.
#
#   hydenix.lib.vmConfig {
#     inherit inputs;                      # accepted for compatibility, not needed
#     nixosConfiguration = myConfig;
#
#     # everything below is optional, these are the defaults
#     user = "hydenix";                    # used for autoLogin
#     memorySize = 8192;                   # MiB
#     cores = 4;
#     diskSize = 32768;                    # MiB, the qcow2 image is sparse
#     resolution = { x = 1920; y = 1080; };
#     sshPort = 2222;                      # ssh -p 2222 <user>@localhost
#     autoLogin = false;                   # skip the SDDM login screen
#     extraModules = [ ];                  # extra VM-only NixOS modules
#   }
#
# Every VM setting here is a `lib.mkDefault`, so `extraModules` (or your own
# `virtualisation.vmVariant`) can override any of it with a plain assignment.
{
  nixosConfiguration,
  user ? "hydenix",
  memorySize ? 8192,
  cores ? 4,
  diskSize ? 32768,
  resolution ? {
    x = 1920;
    y = 1080;
  },
  sshPort ? 2222,
  autoLogin ? false,
  extraModules ? [ ],
  ...
}:
nixosConfiguration.extendModules {
  modules = [
    (
      { lib, pkgs, ... }:
      {
        # Everything lives in vmVariant so the extended configuration stays
        # identical to the real system everywhere except the VM build.
        virtualisation.vmVariant = {
          imports = extraModules;

          virtualisation = {
            memorySize = lib.mkDefault memorySize;
            cores = lib.mkDefault cores;
            diskSize = lib.mkDefault diskSize;

            # Keep nix store writes (rebuilds, installs) on the disk image
            # instead of in RAM, so the VM doesn't run out of memory.
            writableStoreUseTmpfs = lib.mkDefault false;

            # Bound to localhost only. The VM ships with a well-known default
            # password, so it must not be reachable from the host's network.
            forwardPorts = lib.mkDefault [
              {
                from = "host";
                host.address = "127.0.0.1";
                host.port = sshPort;
                guest.port = 22;
              }
            ];

            qemu.options = [
              # virtio-vga-gl is the only display adapter. Without `-vga none`
              # the guest also sees a second, non-accelerated VGA device.
              "-vga none"
              "-device virtio-vga-gl,xres=${toString resolution.x},yres=${toString resolution.y}"
              "-display gtk,gl=on,grab-on-hover=on"
              "-usb -device usb-tablet"
              "-cpu host"
              "-machine q35,accel=kvm"
            ];
          };

          # virtio-gpu is driven by the KMS modesetting driver (this only
          # matters for X11 sessions such as the SDDM greeter).
          services.xserver.videoDrivers = lib.mkDefault [ "modesetting" ];
          hardware.graphics.enable = lib.mkDefault true;
          services.qemuGuest.enable = lib.mkDefault true;

          services.openssh = {
            enable = lib.mkDefault true;
            settings = {
              PermitRootLogin = lib.mkDefault "no";
              PasswordAuthentication = lib.mkDefault true;
            };
          };

          services.displayManager.autoLogin = lib.mkIf autoLogin {
            enable = true;
            inherit user;
          };

          environment.systemPackages = [ pkgs.git ];
        };
      }
    )
  ];
}
