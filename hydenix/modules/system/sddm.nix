{ flake.modules.nixos.hydenix =

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.hydenix.sddm;

  # Helper function to find a theme package by name, returns null if not found
  findThemeByName = themeName: pkgs.gallery-sddm.${themeName} or null;

  activeThemePkg = findThemeByName cfg.theme;

  # The active theme plus any extra ones to install.
  requested = lib.unique ([ cfg.theme ] ++ cfg.themes);

  # Names the gallery doesn't have. They are skipped with a warning, never an error.
  missingThemes = lib.filter (name: findThemeByName name == null) requested;
  extraPackages = lib.filter (p: p != null) (map findThemeByName (lib.remove cfg.theme requested));
in
{
  options.hydenix.sddm = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable sddm module";
    };

    theme = lib.mkOption {
      type = lib.types.str;
      default = "sddm-astronaut-theme";
      description = "Active SDDM theme name";
    };

    themes = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra SDDM themes to install, by gallery name. Names the gallery doesn't have are skipped with a warning.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Printed by nixos-rebuild when the configuration is built.
    warnings = map (
      name:
      "hydenix.sddm: theme \"${name}\" was not found in the gallery, so it was skipped."
      + lib.optionalString (name == cfg.theme) " It is still set as the active theme by name; SDDM falls back to its default unless another package provides it."
    ) missingThemes;

    environment.systemPackages = with pkgs; [
      hyde
      sddm-astronaut
    ] ++ lib.optional (activeThemePkg != null) activeThemePkg ++ extraPackages;

    # Add this section to ensure cursor theme is properly loaded
    environment.sessionVariables = {
      XCURSOR_THEME = "Bibata-Modern-Ice";
      XCURSOR_SIZE = "24";
    };

    services.displayManager.sddm = {
      enable = true;
      theme = if activeThemePkg != null
        then "${activeThemePkg}/share/sddm/themes/${cfg.theme}"
        else cfg.theme;
      wayland.enable = true;
      extraPackages = with pkgs.kdePackages; [
        qtsvg
        qtmultimedia
        qtvirtualkeyboard
      ];
      settings = {
        Theme = {
          CursorTheme = "Bibata-Modern-Ice";
          CursorSize = "24";
        };
        General = {
          # Set default session globally
          DefaultSession = "hyprland-uwsm.desktop";
        };
        Wayland = {
          EnableHiDPI = true;
        };
      };
    };
  };
}
;}