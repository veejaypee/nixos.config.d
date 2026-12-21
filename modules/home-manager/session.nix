{...}: {
  # Session daemons, started as systemd user services via graphical-session.target
  # (activated by UWSM).
  services = {
    hyprpolkitagent.enable = true;
    network-manager-applet.enable = true;
    hypridle = {
      enable = true;
      settings = {
        general = {
          after_sleep_cmd = "hyprctl dispatch dpms on";
        };
        listener = [
          {
            timeout = 900;
            on-timeout = "hyprctl dispatch dpms off";
            on-resume = "hyprctl dispatch dpms on";
          }
        ];
      };
    };
  };
}
