{ ... }:

{
  fileSystems =
    { "/boot/efi" =
        { label = "EFI"; fsType = "vfat"; options = [ "umask=027" ]; };
    };
}
