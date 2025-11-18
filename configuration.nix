
# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.system};
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader = {
    efi.canTouchEfiVariables = true;
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true;

      minegrub-world-sel = {
        enable = true;
        customIcons = [ ];  # Kosong aja biar nggak error
      };
    };
  };

  swapDevices = [ 
    { 
      device = "/swapfile";
      size = 8192; # dalam MB, jadi ini 8GB
    } 
  ];

  # Bootloader.
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  fileSystems."/mnt/fedoradata" = {
    device = "/dev/disk/by-uuid/70c46e10-fdcf-4fca-be95-47b1531e8041";
    fsType = "ext4";
    options = [ "defaults" "noatime" "relatime" ];  # Optional buat performance, bisa dihapus kalo gak mau
  };

  networking.hostName = "iydheko-nix"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # PipeWire + JACK buat audio low latency
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
  };
  
  # Realtime audio privilege
  security.pam.loginLimits = [
    { domain = "@audio"; item = "rtprio"; type = "-"; value = "95"; }
    { domain = "@audio"; item = "memlock"; type = "-"; value = "unlimited"; }
  ];

  programs.zsh.enable = true;

  # Enable networking
  networking.networkmanager.enable = true;

  networking.firewall = {
    allowedTCPPortRanges = [ { from = 1714; to = 1764; } ];
    allowedUDPPortRanges = [ { from = 1714; to = 1764; } ];
  };

  # Set your time zone.
  time.timeZone = "Asia/Jakarta";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.iydheko = {
    isNormalUser = true;
    description = "iydheko";
    extraGroups = [ "networkmanager" "wheel" "video" "audio"];
    packages = with pkgs; [];
  };
  
  fonts = {
    packages = with pkgs; [
      nerd-fonts.caskaydia-mono
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget

services.keyd = {
  enable = true;
  # Hapus konfigurasi keyboard default, kita akan menggunakan file terpisah
};

environment.etc."keyd/custom.conf".text = ''
  [ids]
  *

  [main]
  leftshift = layer(shift_custom)
  rightshift = layer(shift_custom)

  [shift_custom:S]
  left = up
'';

  
  
  environment.shells = [ pkgs.zsh ];

  programs.zsh.autosuggestions.enable = true;
  programs.zsh.syntaxHighlighting.enable = true;

  users.users.iydheko.shell = pkgs.zsh;

  programs.kdeconnect.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.devmon.enable = true; 
  security.polkit.enable = true;

  programs.gnome-disks.enable = true;

  services.flatpak.enable = true;
  
  environment.systemPackages = with pkgs; [
     wget
     waybar
     hyprpaper
     micro
     rofi
     fastfetch
     alacritty
     windsurf
     kdePackages.dolphin
     kdePackages.ark
     input-remapper
     firefox
     wl-clipboard
     wtype
     greetd.tuigreet
     vesktop
     scrcpy
     ffmpeg
     nodejs
     unzip
     ntfs3g
     exfatprogs
     grimblast
     kdePackages.breeze
     kdePackages.breeze-icons
     kdePackages.plasma-workspace
     kdePackages.plasma-integration
     kdePackages.kio 
     kdePackages.kio-extras
     kdePackages.kio-fuse
     qt6.qtwayland
     loupe
     celluloid
     krita
     obsidian
     libreoffice
     mako
     libnotify
     obs-studio
     git
     cloudflared
     brightnessctl
     chromium
     cliphist
     papirus-icon-theme
     spotify
     adwaita-icon-theme
     reaper
     ardour
     xdg-utils
     xdg-desktop-portal
     xdg-desktop-portal-gtk
     xdg-desktop-portal-hyprland
     shared-mime-info  # ini buat MIME type detection
     desktop-file-utils
     pipewire
     wireplumber
     hostapd
     dnsmasq
     iptables
     iproute2
     iw
     haveged
     (python3.withPackages (ps: with ps; [ tkinter ]))
     mission-center
     swayosd
  ];

  environment.sessionVariables = {
    QT_QPA_PLATFORMTHEME = "kde";
    NIXOS_OZONE_WL = "1";
    QT_QPA_PLATFORM = "wayland";
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.policykit.exec" &&
          subject.user == "iydheko") {
        return polkit.Result.YES;
      }
    });
  '';

  environment.pathsToLink = [ 
    "/share/icons"
    "/share/applications"
  ];

  services.dbus.enable = true;

  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = with pkgs; [ 
      xdg-desktop-portal-gtk
      xdg-desktop-portal-hyprland
      kdePackages.xdg-desktop-portal-kde
    ];
    config = {
      common = {
        default = [ "hyprland" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
      };
      hyprland = {
        default = [ "hyprland" "gtk" ];
      };
    };
  };
  
  programs.dconf.enable = true;
  
  services.desktopManager.plasma6.enable = false;

  xdg.mime = {
    enable = true;
    defaultApplications = {
      "image/png" = "org.gnome.Loupe.desktop";
      "image/jpeg" = "org.gnome.Loupe.desktop";
      "image/jpg" = "org.gnome.Loupe.desktop";
      "image/gif" = "org.gnome.Loupe.desktop";
      "image/webp" = "org.gnome.Loupe.desktop";
      "image/svg+xml" = "org.gnome.Loupe.desktop";
    };
  };
    
 programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    openssl
    # TAMBAHIN INI BUAT ELECTRON:
    glib
    gtk3
    libGL
    xorg.libX11
    xorg.libXcomposite
    xorg.libXdamage
    xorg.libXext
    xorg.libXfixes
    xorg.libXrandr
    xorg.libxcb
    alsa-lib
    cups
    dbus
    expat
    libdrm
    libxkbcommon
    mesa
    nspr
    nss
    pango
    systemd
    cairo
    at-spi2-atk
    at-spi2-core
  ];
  programs.spicetify = {
    enable = true;

    enabledExtensions = with spicePkgs.extensions; [
      adblock      # Blokir iklan
      beautifulLyrics
    ];

    enabledCustomApps = [
      {
        name = "lyrics-plus";
        src = pkgs.fetchFromGitHub {
          owner = "spicetify";
          repo = "cli";
          rev = "main";
          sha256 = "sha256-ZwQUAEP5NcZ52OclMFJOCprYeitgf3IXdtW7MXOefK4="; # ini bakal error dulu, nanti gw jelasin
        } + "/CustomApps/lyrics-plus";
      }
    ];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;

  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;

  services.gnome.gnome-keyring.enable = true;
  
  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.hyprlock.enableGnomeKeyring = true;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/backlight/%k/brightness"
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/backlight/%k/brightness"
  '';

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.greetd.tuigreet}/bin/tuigreet --cmd Hyprland --time --asterisks --remember";
        user = "iydheko";
      };
    };
  };

  services.xserver.displayManager.session = [
    {
      manage = "desktop";
      name = "hyprland";
      start = ''exec Hyprland'';
    }
  ];

  environment.etc."greetd/environments".text = ''
    Hyprland
  '';
  
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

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
