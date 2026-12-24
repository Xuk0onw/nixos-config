{ ... }:

{
  flake.modules.nixos.nvidia = { config, ... }: {
    services.xserver.videoDrivers = [ "nvidia" ];
    # nixpkgs nvidia.nix mkDefaults acpid on; logind handles power events.
    services.acpid.enable = false;
    hardware.nvidia = {
      modesetting.enable = true;
      open = true;
      powerManagement.enable = true;
      package = config.boot.kernelPackages.nvidiaPackages.latest;

      prime = {
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };

        # NixOS PRIME ids are decimal; sysfs slots 65:00.0/63:00.0 are hex.
        amdgpuBusId = "PCI:101:0:0";
        nvidiaBusId = "PCI:99:0:0";
      };
    };
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
  };
}
