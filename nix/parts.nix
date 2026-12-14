{ inputs, ... }:
{
  # Provides `flake.modules.<class>.<name>`, which every file under
  # hydenix/modules adds to.
  imports = [ inputs.flake-parts.flakeModules.modules ];

  systems = [ "x86_64-linux" ];
}
