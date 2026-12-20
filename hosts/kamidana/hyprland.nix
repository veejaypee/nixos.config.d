{
  pkgs,
  config,
  inputs,
  lib,
  hyprland,
  ...
}: {
  wayland.windowManager.hyprland = {
    configType = "lua";
#    extraLuaFiles = {
#     "main.lua" = {
#       content = ./main.lua;
#       autoLoad = true;
#     };
#   };
  };
}
