{ system, nixpkgs }:

let
  kernel = nixpkgs.legacyPackages.${system}.pkgs.linuxPackages_6_9;
in
  { boot.kernelPackages = nixpkgs.lib.mkForce kernel; }
