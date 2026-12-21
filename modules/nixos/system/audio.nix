{ ... }:

{
  flake.modules.nixos.audio = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      pulseaudio
    ];

    hardware.alsa.enablePersistence = true;

    services.pipewire.alsa.support32Bit = true;
  };
}
