{
  nixpkgs-nixos-26-05-2026-06-26,
  bashHeader-2025-10-21,
  myPkgs-2026-08-04,
  nixos-system,
  ...
}:

let
  nixpkgs     = nixpkgs-nixos-26-05-2026-06-26;
  bashHeader  = bashHeader-2025-10-21;
  myPkgs      = myPkgs-2026-08-04;
in
  nixos-system
    {
      inherit nixpkgs bashHeader myPkgs;
      modules = { system, bash-header, my-pkgs, hpkgs, hlib }:
        [
          { nixpkgs.overlays =
              # to import each overlay individually
              # [ (import ../overlays/shntool.nix) ];

              # import everything from ../overlays/
              let
                lib = import ../lib.nix { plib = nixpkgs.lib; };
              in
                lib.importNixesNoArgs ../overlays;
          }
        ] ++
MJP XXX Er Sholudn't this be framework?  Check the settings
        (import ../hardware/lenovo-carbon-x1-g12.nix {
          inherit system bash-header hlib;
          hostname     = "allelujah";
          domainname   = "sixears.co.uk";
          etherMac     = "c4:c6:e6:1c:cf:f7";
          wifiMac      = "e0:d5:d4:4d:d4:15";
          ip4addr      = "192.168.0.14";
          stateVersion = "26.05";

          systemPackages = pkgs: [
            (import ../pkgs/mkopenvpnconfs { inherit pkgs bash-header; })

            pkgs.shntool # see overlays/shntool.nix;
                         # picks up overlay for 24-bit WAV patch

            (import ../wifi-conns/bowery-secure-init.nix {inherit pkgs;})

            (hpkgs.acct)
          ];
          filesystems = [
            ../filesystems/std.nix
            ../filesystems/efi.nix
            ../filesystems/mobile-music.nix
            ../filesystems/local.nix
            ../filesystems/usb-sda.nix
          ];
          imports = pkgs: [
            ../components/kernel-acpi-debug.nix

            ../components/greetd-sway.nix
            ../components/wayland.nix

            ../components/laptop.nix
            ../components/suspend.nix
            ../components/printing.nix
            ../components/deluge-killer.nix
            # this doesn't easily co-exist with home-backup.nix
            ../components/local-home-backup.nix

            (import ../components/desktop.nix { inherit pkgs my-pkgs; })
            ../components/scanning.nix
            (import ../pkgs/openvpn.nix { inherit pkgs system; })
            ../components/nix-serve.nix
            ../dns-server/cloudflare.nix

            # ../components/fprint.nix
            ../components/fido.nix

            # iphone mount
            ../components/usbmuxd.nix

            (import ../components/acpi-wakeup-manager.nix { inherit pkgs; })

            (import ../components/hibernate.nix { idle-suspend-time = "30m"; })

            ../users/people/martyn.nix
            ../users/people/syncthing-martyn.nix
            ../users/people/xander.nix
            ../users/people/syncthing-xander.nix
            ../components/wifi-eduroam-xander.nix
          ];
        });
    }
