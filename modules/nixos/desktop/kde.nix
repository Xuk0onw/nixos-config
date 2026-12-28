{ inputs, ... }:

{
  flake.modules.nixos.kde = { lib, pkgs, ... }: {
    services.desktopManager.plasma6.enable = true;
    services.displayManager.defaultSession = lib.mkForce "plasma";

    programs.kde-pim.enable = false;
    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      kate
      konsole
      elisa
      okular
      khelpcenter
    ];

    programs.kdeconnect.enable = true;
    environment.systemPackages = [ pkgs.kdePackages.kdeconnect-kde ];

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      extraPackages = with pkgs.kdePackages; [
        qtmultimedia
        qtsvg
        qt5compat
      ];
    };

    programs.qylock = {
      enable = true;
      theme = "nier-automata";
      sddm.enable = true;
    };

    environment.etc."sddm.conf.d/cursor.conf".text = ''
      [Theme]
      CursorTheme=Bibata-Modern-Classic
      CursorSize=22
    '';
  };

  flake.modules.nixos.wallpaperengine-kde = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.kdePackages.wallpaper-engine-plugin ];
  };

  flake.modules.homeManager.kde = { pkgs, ... }: {
    home.packages = with pkgs; [
      kdePackages.breeze-gtk
      kdePackages.breeze-icons
      inputs.skwd-wall.packages.${pkgs.stdenv.hostPlatform.system}.plasma
      # Remove when skwd-walld recognizes unversioned qdbus (liixini/skwd-wall#185).
      (linkFarm "qdbus6" {
        "bin/qdbus6" = "${qt6.qttools}/bin/qdbus";
      })
    ];
  };
}
