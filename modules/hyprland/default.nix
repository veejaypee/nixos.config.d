{
  pkgs,
  config,
  inputs,
  lib,
  hyprland,
  ...
}: let
  # Hyprland's own pinned nixpkgs (it no longer follows ours, to hit the cachix cache).
  pkgs-hyprland = inputs.hyprland.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  # Use the same Mesa Hyprland was built against to avoid driver version mismatches.
  hardware.graphics = {
    package = pkgs-hyprland.mesa;
    package32 = pkgs-hyprland.pkgsi686Linux.mesa;
  };

  programs.hyprland = {
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
  };
  environment.systemPackages = with pkgs; [
    hyprpicker
    hypridle
    # hyprsysteminfo
    hyprpolkitagent
    hyprsunset
    hyprshot
    # hyprpaper
    # xdg-desktop-portal-hyprland
  ];
}
