{ ... }:

{
  flake.modules.nixos.settings = { pkgs, ... }: {
    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };

    powerManagement = {
      enable = true;
      cpuFreqGovernor = "schedutil";
    };
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 50;
    };

    services.tlp = {
      enable = true;

      settings = {
        START_CHARGE_THRESH_BAT0 = 75;
        STOP_CHARGE_THRESH_BAT0 = 80;
        PLATFORM_PROFILE_ON_AC = "balanced";
        PLATFORM_PROFILE_ON_BAT = "low-power";
        CPU_BOOST_ON_AC = 0;
        CPU_BOOST_ON_BAT = 0;
        CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      };
    };

    networking.firewall = {
      enable = true;
      allowedTCPPorts = [ 53317 ];
      allowedUDPPorts = [ 53317 ];
    };
    systemd.services.NetworkManager-wait-online.enable = false;

    # SSH keys use Home Manager's ssh-agent (home/services/services.nix); GnuPG agent here
    # is for GPG only — enableSSHSupport would compete for SSH_AUTH_SOCK.
    programs.gnupg.agent.enable = true;

    time.timeZone = "Asia/Jakarta";

    security.polkit.enable = true;
    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id.indexOf("org.freedesktop.NetworkManager.") == 0 && subject.isInGroup("wheel")) {
          return polkit.Result.YES;
        }
      });
    '';

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    time.hardwareClockInLocalTime = true;
    i18n.supportedLocales = [
      "en_US.UTF-8/UTF-8"
      "ja_JP.UTF-8/UTF-8"
      "id_ID.UTF-8/UTF-8"
    ];

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      extraPackages = with pkgs; [
        kdePackages.qtmultimedia
        kdePackages.qtsvg
        kdePackages.qt5compat
      ];
    };

    programs.qylock = {
      enable = true;
      theme = "nier-automata";
      sddm.enable = true;
    };

    programs.nix-index-database.comma.enable = true;

    services.journald.settings.Journal.SystemMaxUse = "2G";

    # shortcut: vmVariant inherits hardware aspects, may not boot in a VM; trim when using build-vm for real tests
    virtualisation.vmVariant.virtualisation = {
      memorySize = 2048;
      cores = 2;
    };

    system.stateVersion = "26.11";
  };
}
