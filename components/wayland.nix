{ pkgs, bash-header, my-pkgs, dvorak ? false, ... }:

let
  display-scale = import ../pkgs/display-scale.nix { inherit pkgs; };
in
  {
    programs.sway.enable = true;

    environment.systemPackages = [ display-scale ];
  }
