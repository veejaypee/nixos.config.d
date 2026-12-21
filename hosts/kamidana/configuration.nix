{
  pkgs,
  lib,
  inputs,
  config,
  stylix,
  hyprland,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.common-gpu-amd
    inputs.nixos-hardware.nixosModules.common-cpu-amd-pstate
    inputs.nixos-hardware.nixosModules.common-pc-ssd
    # inputs.home-manager.nixosModules.default
    ../../modules/stylix/config
    ../../modules/hyprland
    ../../modules/fonts
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  # Each generation with linuxPackages_latest adds a kernel+initrd to the ESP.
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "kamidana"; # Define your hostname.

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
  };

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    # Prebuilt Hyprland binaries. Set here (not in the flake's nixConfig) because
    # flake nixConfig is ignored for non-trusted users. cache.nixos.org is kept
    # by the NixOS module's defaults.
    substituters = ["https://hyprland.cachix.org"];
    trusted-substituters = ["https://hyprland.cachix.org"];
    trusted-public-keys = ["hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  # bluetooth
  # hardware.bluetooth.enable = true; # enables support for Bluetooth
  # hardware.bluetooth.powerOnBoot = true; # powers up the default Bluetooth
  # services.blueman.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Vienna";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_AT.UTF-8";
    LC_IDENTIFICATION = "de_AT.UTF-8";
    LC_MEASUREMENT = "de_AT.UTF-8";
    LC_MONETARY = "de_AT.UTF-8";
    LC_NAME = "de_AT.UTF-8";
    LC_NUMERIC = "de_AT.UTF-8";
    LC_PAPER = "de_AT.UTF-8";
    LC_TELEPHONE = "de_AT.UTF-8";
    LC_TIME = "de_AT.UTF-8";
  };

  # Configure keymap in X11 keeping for XWayland
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "altgr-intl";
    };
  };

  # Wayland ENVs for chromium based apps
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  ## Sound
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.vjp = {
    isNormalUser = true;
    description = "Veit Poigner";
    extraGroups = ["networkmanager" "wheel" "audio" "storage" "gamemode" "input"];
    packages = with pkgs; [];
  };

  programs.firefox = {
    enable = true;
    nativeMessagingHosts.packages = with pkgs; [
      tridactyl-native
    ];
  };

  environment.shells = with pkgs; [zsh];
  programs.zsh.enable = true;
  programs.direnv.enable = true;
  users.defaultUserShell = pkgs.zsh;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    ## tools
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    git
    wofi
    # xdg-desktop-portal
    wl-clipboard
    yazi
    eww
    ## Vid stuff
    ffmpeg
    ## Sound Patchbay
    pavucontrol

    discord
    signal-desktop
    # sys utils
    unzip
    ripgrep
    fd
    glib # gsettings
    jq
    ## DEV
    claude-code

    ## AI / LLM
    # opencode

    ## Langs
    # jdk17 removed: collided with jdk (21) on bin/java; jdk won.
    jdk
    #python3
    nodejs
    nodenv

    ##Language Server - LS
    vscode-langservers-extracted
    lua-language-server
    jdt-language-server

    ## Gamedev
    godot
    blender
    # aseprite

    ## Media
    spotify
    ## gaming
    bolt-launcher
    prismlauncher
    heroic
    lutris
    protonup-qt
    winetricks
    protontricks
    piper
    # calibre -- commented out as build is failing
  ];

  ## Login Manager
  services = {
    displayManager.sddm = {
      enable = true;
      autoNumlock = true;
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = {inherit inputs;};
    users.vjp = {
      imports = [
        ./home.nix
      ];
    };
  };
  environment.variables.EDITOR = "nvim";

  ## gaming

  # steam
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };
  services.ratbagd.enable = true;

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
