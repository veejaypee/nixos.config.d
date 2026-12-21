# Open improvements

Remaining findings from the repo review (2026-12-21). Not yet applied.

## Correctness

- **Hyprland package defined twice.** Both `modules/hyprland/default.nix` (NixOS) and
  `modules/home-manager/hyprland.nix` (Home Manager) set `package` / `portalPackage`.
  When the NixOS module + UWSM is used, set both to `null` in the HM module so it
  only writes config. `configType = "lua"` is also set in two places
  (`modules/home-manager/hyprland.nix` and `hosts/kamidana/hyprland.nix`) — merge them.
- **Duplicate system packages vs. Home Manager services.** `mako`, `hypridle`,
  `hyprpolkitagent`, `networkmanagerapplet`, `fzf` are in `environment.systemPackages`
  *and* enabled as HM programs/services. Drop the system-package entries.
- **`WLR_NO_HARDWARE_CURSORS=1`** (`hosts/kamidana/configuration.nix`) is an Nvidia
  workaround; on AMD it only forces software cursors. Remove.
- **Cursor size mismatch.** `main.lua` sets `XCURSOR_SIZE` / `HYPRCURSOR_SIZE` to 24,
  Stylix sets the cursor size to 16. Pick one (preferably let Stylix drive it).
- **Keybinds call tools that aren't installed:** `brightnessctl`, `playerctl`,
  `hyprshutdown`. Install them or drop the binds. The `epic-mouse-v1` device block in
  `main.lua` is leftover example config.
- **Waybar is still the upstream sample.** Modules that don't apply to this desktop:
  `mpd`, `battery`, `battery#bat2`, `backlight`, `sway/language`, `sway/mode`,
  `sway/scratchpad`, `power-profiles-daemon` (service not enabled), `custom/media`
  (not listed), `custom/power` (references a non-existent `power_menu.xml`),
  `TelegramDesktop` tray icon. Trim to what exists.
- **`jdk` and `jdk17`** are both in `systemPackages` and collide on `bin/java`.
- **`services.xserver.enable = true`** is not needed for Hyprland/SDDM-Wayland. The
  `xkb` options work without it; consider `services.displayManager.sddm.wayland.enable = true`.
- **Unused/undefined module arguments.** `stylix` and `hyprland` are declared as module
  args in `configuration.nix`, `modules/hyprland/default.nix`,
  `modules/home-manager/{hyprland,waybar}.nix`, `modules/stylix/config/default.nix`
  but are never passed via `specialArgs` — it only works because they're never used.
  Also `let system = ...` in `flake.nix` and most destructured flake inputs are unused.
- **Leftover Stylix warning:** `wayland.windowManager.river.settings` renamed to
  `river-classic.settings` — comes from Stylix itself, goes away with a Stylix update.

## Optimizations

- **Store / boot hygiene.** Nothing configured yet:
  - `nix.gc.automatic = true;` (or `programs.nh.enable` + `programs.nh.clean.enable`)
  - `nix.optimise.automatic = true;`
  - `boot.loader.systemd-boot.configurationLimit = 10;` — with `linuxPackages_latest`
    every generation adds a kernel+initrd to the ESP.
- **Fonts.** ~68 nerd fonts is multiple GB and slows `fc-cache` / font pickers.
  Stylix uses plain `fira-code` named `FiraCode`; switch to `nerd-fonts.fira-code` /
  `"FiraCode Nerd Font"` so starship/waybar glyphs render, then cut the list down.
  `source-code-pro` and `meslo-lgs-nf` duplicate nerd-font variants.
- **Dev toolchains via direnv.** `programs.direnv` is already on — move `jdk*`,
  `nodejs`, language servers, `godot` into per-project `devShells`. `nodenv` is
  pointless on NixOS.
- **Lockfile slimming.** `nixos-hardware` pulls its own nixpkgs; add
  `inputs.nixpkgs.follows = "nixpkgs"` to it.
- **Flake outputs.** Add `formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;`
  (code style already matches) and optionally `checks`.
- **Layout.** Flatten `modules/<x>/config/default.nix` → `modules/<x>.nix` (or split into
  `modules/nixos/` and `modules/home/`). Strip template boilerplate comments from
  `home.nix`, `configuration.nix`, `main.lua`.
- **mako `default-timeout = 0`** means notifications never auto-dismiss — confirm that's intended.
