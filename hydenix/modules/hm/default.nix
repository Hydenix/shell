{ flake.modules.homeManager.hydenix =

{
  lib,
  ...
}:
{
  options.hydenix.hm = {
    enable = lib.mkEnableOption "Enable Hydenix home-manager modules globally";
  };

  config = {
    hydenix.hm.enable = lib.mkDefault false;

    # let home-manager control itself
    programs.home-manager.enable = true;

    home.stateVersion = "26.05";
  };

}
;}
