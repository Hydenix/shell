{ flake.modules.homeManager.hydenix =

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.hydenix.hm.qt;
in
{
  options.hydenix.hm.qt = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable qt module";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      kdePackages.qt6ct
      kdePackages.qtbase
      kdePackages.qtwayland
      kdePackages.qtstyleplugin-kvantum
      kdePackages.breeze-icons
      kdePackages.qtimageformats
      kdePackages.qtsvg
      kdePackages.qtwayland
    ];

    home.file = {
      ".config/qt5ct/qt5ct.conf" = {
        source = "${pkgs.hyde}/Configs/.config/qt5ct/qt5ct.conf";
        force = true;
      };
      ".config/qt6ct/qt6ct.conf" = {
        source = "${pkgs.hyde}/Configs/.config/qt6ct/qt6ct.conf";
        force = true;
      };
      ".config/menus/applications.menu" = {
        source = "${pkgs.hyde}/Configs/.config/menus/applications.menu";
      };
      ".config/Kvantum/" = {
        source = "${pkgs.hyde}/Configs/.config/Kvantum/";
        recursive = true;
        force = true;
        mutable = true;
      };
      # stateful files
      ".config/kdeglobals" = {
        source = "${pkgs.hyde}/Configs/.config/kdeglobals";
        force = true;
        mutable = true;
      };
      ".config/qt5ct/colors/wallbash.conf" = {
        source = "${pkgs.hyde}/Configs/.config/qt5ct/colors/wallbash.conf";
        force = true;
        mutable = true;
      };
      ".config/qt6ct/colors/wallbash.conf" = {
        source = "${pkgs.hyde}/Configs/.config/qt6ct/colors/wallbash.conf";
        force = true;
        mutable = true;
      };
    };
  };
}
;}
