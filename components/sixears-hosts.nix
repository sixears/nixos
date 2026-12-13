{ config, lib, pkgs, ... }:

{
  networking.extraHosts = ''
                            # networking
                            192.168.0.1    barry.sixears.co.uk        barry
                            192.168.0.1    blackbox.sixears.co.uk     blackbox
                            192.168.0.198  v.sixears.co.uk            v
                            192.168.0.199  to.sixears.co.uk           to

                            # servers
                            192.168.0.7    dog.sixears.co.uk          dog
                            192.168.0.24   night.sixears.co.uk        night
                            192.168.0.23   apparatus.sixears.co.uk    apparatus

                            # laptops
                            192.168.0.10   cargo.sixears.co.uk        cargo
                            192.168.0.8    incubus.sixears.co.uk      incubus
                            192.168.0.14   allelujah.sixears.co.uk    allelujah
                            192.168.0.28   dissolve.sixears.co.uk     dissolve
                            192.168.0.3    drifting.sixears.co.uk     drifting

                            # phones
                            192.168.0.15   electro.sixears.co.uk      electro
                            192.168.0.2    theory.sixears.co.uk       theory
                            192.168.0.52   healed.sixears.co.uk       healed
                            192.168.0.51   church.sixears.co.uk       church
                            192.168.0.54   bukka.sixears.co.uk        bukka
                            192.168.0.53   noisy.sixears.co.uk        noisy
                          '';
}
