{ inputs, ... }:

{
  flake.modules.nixos.boot = { pkgs, ... }: {
    boot = {
      loader = {
        limine = {
          enable = true;
          maxGenerations = 10;

          # Keep the generations folder name used by the old limine installer.
          extraInstallCommands = ''
            conf=/boot/limine/limine.conf
            ${pkgs.gnused}/bin/sed -i \
              -e 's|^/+NixOS default profile$|/+NixOS generations|' \
              "$conf"
          '';

          style = {
            wallpapers = [ ];

            interface = {
              resolution = "2560x1600";
              brandingColor = "FFFFFF";
              helpColor = "FFFFFF";
              helpColorBright = "FFFFFF";
            };
            graphicalTerminal = {
              background = "FF000000";
              foreground = "FFFFFF";
              brightBackground = "FF000000";
              brightForeground = "FFFFFF";
            };
          };

        };
        efi.canTouchEfiVariables = true;
      };

      consoleLogLevel = 3;

      initrd = {
        kernelModules = [
          "amdgpu"
        ];
      };

      plymouth = {
        enable = true;
        theme = "mac-style";
        themePackages = [
          inputs.mac-style-plymouth.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };

      kernelParams = [
        "quiet"
        "splash"
        "rd.systemd.show_status=false"
        "rd.udev.log_level=3"
        "udev.log_priority=3"
        "vt.global_cursor_default=0"
        "fbcon=nodefer"
      ];
    };

    # Re-add the Windows entry after the bootloader rewrites limine.conf on each
    # switch. uuid() keeps it working if the Windows EFI lands on another disk.
    system.activationScripts.limine-windows.text = ''
      partuuid=$(${pkgs.systemd}/bin/bootctl status 2>/dev/null |
        ${pkgs.gnugrep}/bin/grep -B1 'EFI/Microsoft/Boot/bootmgfw.efi' |
        ${pkgs.gnugrep}/bin/grep Partition |
        ${pkgs.gawk}/bin/awk -F/ '{print $NF}')

      if [ -n "$partuuid" ] &&
         ! ${pkgs.gnugrep}/bin/grep -q '^/Windows 11$' /boot/limine/limine.conf; then
        cat >> /boot/limine/limine.conf <<EOF

      /Windows 11
      comment: Windows Boot Manager
      protocol: efi
      path: uuid($partuuid):/EFI/Microsoft/Boot/bootmgfw.efi
      EOF
      fi
    '';

    environment.systemPackages = with pkgs; [
      plymouth
      sbctl
    ];
  };
}
