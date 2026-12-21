{...}: {
  wayland.windowManager.hyprland = {
    configType = "lua";
    # UWSM (programs.hyprland.withUWSM) already manages the systemd session.
    systemd.enable = false;
    # Written to ~/.config/hypr/main.lua and require()'d from the generated
    # hyprland.lua, so the Stylix colours are applied after it.
    extraLuaFiles.main = ./main.lua;
  };
}
