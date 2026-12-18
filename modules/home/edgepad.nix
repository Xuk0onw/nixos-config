{ inputs, ... }:

{
  flake.modules.homeManager.edgepad = {
    imports = [ inputs.edgepad.homeManagerModules.default ];

    services.edgepad = {
      enable = true;
      sliders = [
        {
          zone = "left";
          up.key = "KEY_VOLUMEUP";
          down.key = "KEY_VOLUMEDOWN";
        }
        {
          zone = "right";
          up.key = "KEY_BRIGHTNESSUP";
          down.key = "KEY_BRIGHTNESSDOWN";
        }
      ];
      gestures = [
        {
          zone = "left";
          direction = "tap";
          action.key = "KEY_MUTE";
        }
      ];
    };
  };
}
