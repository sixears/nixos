# https://github.com/NixOS/nixpkgs/tags
{
  inputs = {
    master-2026-09-16.url = github:NixOS/nixpkgs/a5fbff87;

    nixpkgs-nixos-26-05-2026-06-26.url = github:NixOS/nixpkgs/667d5cf1;
    nixpkgs-nixos-25-05-2025-08-15.url = github:NixOS/nixpkgs/3385ca0c;
    nixpkgs-nixos-24-05-2024-06-20.url = github:NixOS/nixpkgs/938aa157;
    nixpkgs-nixos-24-11-2024-12-11.url = github:NixOS/nixpkgs/d9d87c51;
    nixpkgs-nixos-24-11-2025-03-24.url = github:NixOS/nixpkgs/f0946fa5;
    nixpkgs-nixos-24-11-2025-05-11.url = github:NixOS/nixpkgs/34a65cfa;

    # MJP: THIS SHOULD BE VERSIONED PER-HOST, TOO
    hpkgs1.url  = github:sixears/hpkgs1/r0.0.62.0;

# swap this for the above to force use of the local copy: for testing only
#    hpkgs1.url  = path:/home/martyn/src/hpkgs1;
    bashHeader-2024-06-20  = {
      url    = github:sixears/bash-header/c68d4608;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-24-05-2024-06-20"; };
    };
    bashHeader-2024-12-11  = {
      url    = github:sixears/bash-header/469a6da0;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-24-11-2024-12-11"; };
    };
    bashHeader-2025-08-15  = {
      url    = github:sixears/bash-header/f36372af;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-25-05-2025-08-15"; };
    };
    bashHeader-2025-10-21  = {
      url    = github:sixears/bash-header/r0.0.7.0;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-25-05-2025-08-15"; };
    };

    myPkgs-2024-06-20      = {
      url    = github:sixears/nix-pkgs/r0.0.9.0;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-24-05-2024-06-20"; };
    };
    myPkgs-2024-12-11      = {
      url    = github:sixears/nix-pkgs/r0.0.11.0;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-24-11-2024-12-11"; };
    };
    myPkgs-2025-08-15      = {
      url    = github:sixears/nix-pkgs/r0.0.15.0;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-25-05-2025-08-15"; };
    };
    myPkgs-2026-08-04      = {
      url    = github:sixears/nix-pkgs/r0.0.19.0;
      inputs = { nixpkgs.follows = "nixpkgs-nixos-26-05-2026-06-26"; };
    };
  };

  outputs = inputs @ { self, hpkgs1
            , master-2026-09-16
            , bashHeader-2025-10-21
            , nixpkgs-nixos-26-05-2026-06-26, myPkgs-2026-08-04
            , nixpkgs-nixos-25-05-2025-08-15, bashHeader-2025-08-15, myPkgs-2025-08-15
            , nixpkgs-nixos-24-11-2025-05-11
            , nixpkgs-nixos-24-11-2025-03-24
            , nixpkgs-nixos-24-11-2024-12-11, bashHeader-2024-12-11, myPkgs-2024-12-11
            , nixpkgs-nixos-24-05-2024-06-20, bashHeader-2024-06-20, myPkgs-2024-06-20
            , ... }:
    let
      nixos-system = { nixpkgs, bashHeader, myPkgs, modules
                     , system ? "x86_64-linux" }:
        let
          hpkgs = hpkgs1.packages.${system};
          hlib  = hpkgs1.lib.${system};
          bash-header = bashHeader.packages.${system}.bash-header;
          my-pkgs     = myPkgs.packages.${system};
        in
          nixpkgs.lib.nixosSystem { inherit system;
                                    modules =
                                      modules { inherit system bash-header
                                                        hlib my-pkgs hpkgs; };
                                    # pass system through to modules & imports
                                    specialArgs =
                                      { inherit system bash-header hlib;
                                        inherit (hpkgs) htinydns; };
                                  };

      # --------------------------------

    in {
      nixosConfigurations =
        let
          # import each hosts/<name>.nix as <name>
          lib = import ./lib.nix { plib = nixpkgs-nixos-24-11-2024-12-11.lib; };
          by-name =
            lib.importNixesByName ./hosts {
              inherit
                nixos-system

                master-2026-09-16

                bashHeader-2025-10-21

                nixpkgs-nixos-26-05-2026-06-26
                myPkgs-2026-08-04

                nixpkgs-nixos-25-05-2025-08-15
                bashHeader-2025-08-15
                myPkgs-2025-08-15

                nixpkgs-nixos-24-11-2025-05-11
                nixpkgs-nixos-24-11-2025-03-24

                nixpkgs-nixos-24-11-2024-12-11
                bashHeader-2024-12-11
                myPkgs-2024-12-11

                nixpkgs-nixos-24-05-2024-06-20
                bashHeader-2024-06-20
                myPkgs-2024-06-20
              ;
            };
        in
          by-name;
    };
}
