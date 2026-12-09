{
  description = "Xjle NixOS";

  outputs =
    args@{ self, ... }:
    let
      pins = (import ./.tack) { overrides = args.tackOverrides or { }; };
    in
      pins.flake-parts.lib.mkFlake { inputs = args // pins; } (pins.import-tree ./modules);
}
