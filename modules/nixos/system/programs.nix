{ inputs, ... }:

{
  flake.modules.nixos.programs = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      inputs.iets.packages.${pkgs.stdenv.hostPlatform.system}.default
      wget
      kdePackages.kdeconnect-kde
      speedtest-cli
      xwayland-satellite
      acpi
      plymouth
      bibata-cursors
      glib
      sshfs
      showmethekey
      tmux
      brightnessctl
      btop
      fastfetch
      libnotify
      python3
      bluez-tools
      playerctl
      cava
      cmatrix
      ffmpeg
      unzip
      unrar
      p7zip
      typst
      texliveFull
      ddgr
      ripgrep
      fzf
      fd
      zoxide
      bat
      eza
      rmpc
      mpd
      mpc
      grim
      slurp
      fetch
      nil
      nixd
      yt-dlp
      jq
      eslint
      age
      sops
      gh
      nix-search-tv
      wl-mirror
    ];

    programs.niri =
      let
        niriBase = pkgs.niri;
      in
      {
        enable = true;
        package = pkgs.symlinkJoin {
          pname = "${niriBase.pname}-wrapped";
          inherit (niriBase) version;

          paths = [ niriBase ];

          # Keep the display-manager session metadata the NixOS niri module reads.
          passthru = (niriBase.passthru or { }) // {
            unwrapped = niriBase;
          };

          postBuild = ''
            rm "$out/bin/niri-session"
            cp -p ${niriBase}/bin/niri-session "$out/bin/niri-session"
            substituteInPlace "$out/bin/niri-session" \
              --replace-fail 'systemctl --user import-environment' \
              'systemctl --user import-environment $(printenv | cut -d"=" -f1 | tr "\n" " ")'
          '';
        };
      };
    programs.hyprland.enable = false;
    programs.fish.enable = true;
    programs.mtr.enable = true;
    programs.kdeconnect.enable = true;
    programs.dconf.enable = true;
    programs.bash.enable = true;
    programs.mango.enable = false;
    programs.nix-ld.enable = true;
    programs.umbriel.enable = true;
    programs.tack.enable = true;
  };
}
