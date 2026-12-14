{
  config,
  pkgs,
  inputs,
  lib,
  ...
}: {
  # Enable networking
  networking.networkmanager.enable = true;
  # Enables wireless support via wpa_supplicant.
  # networking.wireless.enable = true;

  # Enable System Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Audio services - Pipewire by default
  services.pulseaudio.enable = false; #this is mutually exclusive w/ pipewire
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;
  };
  services.mpd = {
    enable  = true;
    user = "jlc";
     settings = {
      music_directory = /home/jlc/SSD1/Music;
      playlist_directory = /home/jlc/.mpd/playlists;
      audio_output = [
        {
          type = "pipewire";
          name = "PipeWire Output";
          target = "alsa_output.usb-Universal_Audio_Volt_476P_22292056003096-00.analog-surround-40";
          
        }
      ];
    };
  };

  # enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      rocmPackages.clr.icd
    ];
    extraPackages32 = with pkgs; [
      pkgsi686Linux.freetype
    ];
  };

  # enable Qt Configuuration, including theming
  qt = {
    enable = true;
  };

  # enable portals for spawning extra windows

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config = {
      common = {
        default = [
          "gnome"
        ];
        "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
        "org.freedesktop.impl.portal.OpenURI" = ["gtk"];
      };
      niri = {
        # default = [
        #   "gnome;gtk"
        # ];
        "org.freedesktop.impl.portal.FileChooser" = lib.mkForce ["luciole" "gtk"];
        "org.freedesktop.impl.portal.OpenURI" = ["gtk"];
        "org.freedesktop.impl.portal.ScreenCast" = ["gnome"];
        "org.freedesktop.impl.portal.Screenshot" = ["gnome"];
        "org.freedesktop.impl.portal.Secret" = ["gnome-keyring"];
      };
    };
    extraPortals = [
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.xdg-desktop-portal-gnome
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Fonts
  fonts = {
    packages = with pkgs; [
      nerd-fonts.atkynson-mono
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-emoji-blob-bin
    ];
    fontconfig = {
      defaultFonts = {
        monospace = [
          "AtkynsonMono NFM"
          "Noto Sans Mono CJK JP"
        ];
        sansSerif = [
          "AtkynsonMono NFP"
          "Noto Sans CJK JP"
        ];
        serif = [
          "Noto Serif"
          "Noto Serif CJK JP"
        ];
      };
    };
  };

  # IME for Japanese Input
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
    fcitx5.addons = with pkgs; [
      fcitx5-mozc-ut
      fcitx5-gtk
    ];
  };

  environment.sessionVariables = {
    # Niri-Flake setting for electron apps
    NIXOS_OZONE_WL = "1";
  };

  # Nix CLI Helper tool, including flake paths for commands
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 7d --keep 5";
    # flake = "~/Nix"; find out how tf this string needs to be written
  };

  # Automatic Nix Store Management - Handling Garbage collection w/ nh's functions above
  nix = {
    optimise.automatic = true;
    settings.auto-optimise-store = true;
  };

  # General services
  services = {
    # limit systemd journal size
    # https://wiki.archlinux.org/title/Systemd/Journal#Persistent_Journals
    journald.settings.Journal = {
      SystemMaxUse = "100M";
      RuntimeMaxUse = "50M";
      SystemMaxFileSize = "50M";
    };

    # Video driver
    xserver.videoDrivers = ["amdgpu"];

    # GPU Conig Tool
    lact = {
      enable = true;
    };

    # thunar utils
    gvfs = {
      enable = true; # Mount, trash, and other functionalities
      package = lib.mkForce pkgs.gnome.gvfs; #full GVFS package for SMB browsing
    };

    tumbler.enable = true; # Thumbnail support for images

    samba = {
      enable = true;
      openFirewall = true;
      usershares = {
        enable = true;
        group = "samba";
      };
    };

    # Enable the X11 windowing system.
    xserver.enable = true;

    # Start IME on Wayland
    xserver.desktopManager.runXdgAutostartIfNone = true;

    # Enable Bluetooth control
    blueman.enable = true;

    # Enable CUPS to print documents.
    printing.enable = true;
  };
}
