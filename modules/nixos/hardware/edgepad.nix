{
  flake.modules.nixos.edgepad = {
    services.edgepad = {
      enable = true;
      users.xjle.settings = {
        sliders = [
          {
            zone = "left";
            up.key = "KEY_VOLUMEDOWN";
            down.key = "KEY_VOLUMEUP";
          }
          {
            zone = "right";
            up.key = "KEY_BRIGHTNESSDOWN";
            down.key = "KEY_BRIGHTNESSUP";
          }
        ];
        gestures = [
          {
            zone = "left";
            direction = "tap";
            action.key = "KEY_MUTE";
          }
          {
            zone = "top";
            direction = "tap";
            action = [
              "playerctl"
              "play-pause"
            ];
          }
          {
            zone = "top";
            direction = "right";
            action = [
              "playerctl"
              "next"
            ];
          }
          {
            zone = "top";
            direction = "left";
            action = [
              "playerctl"
              "previous"
            ];
          }
        ];
      };
    };
  };
}
