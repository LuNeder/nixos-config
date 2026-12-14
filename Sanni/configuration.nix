# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, inputs, outputs, config, home-manager, lib, plasma-manager, fetchFromGitHub, ... }:

{
  imports =
    [ 
      ../common/desktops.nix
      inputs.home-manager.nixosModules.home-manager # Home Manager
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
      # inputs.lanzaboote.nixosModules.lanzaboote # Using limine
      #./sync.nix TODO!!!
    ];

  # Install firefox.
  # programs.firefox.enable = true; Using zen instead

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = [
  inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  pkgs.krita
  pkgs.appimage-run
  pkgs.vscodium
  pkgs.font-manager
  pkgs.lshw
  ((pkgs.wrapOBS { # OBS
      plugins = [
      pkgs.obs-studio-plugins.wlrobs
      pkgs.pkgsNoCu.obs-studio-plugins.obs-backgroundremoval
      pkgs.obs-studio-plugins.obs-pipewire-audio-capture
  ];}))
  pkgs.menulibre
  pkgs.papirus-icon-theme
  pkgs.bibata-cursors
  pkgs.pkgs.bitwarden-desktop
  pkgs.engrampa
  pkgs.baobab
  pkgs.github-desktop
  pkgs.godot_4
  pkgs.gparted
  pkgs.prismlauncher 
  pkgs.discord
  pkgs.transmission_4-qt
  pkgs.distrobox
  pkgs.idevicerestore
  pkgs.gnome-network-displays
  pkgs.xdg-desktop-portal
  pkgs.mcpelauncher-ui-qt
  pkgs.libreoffice
  pkgs.vlc
  pkgs.kdePackages.qtwebsockets # for KDE Home Assistant applet
  pkgs.kdePackages.kamera
  pkgs.pmbootstrap
  pkgs.rnote
  ];

  # Steam
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
  };

  # Flatpaks (enabled in common.nix)
  services.flatpak.update.onActivation = true;
  services.flatpak.remotes = [
    { name = "flathub"; location = "https://dl.flathub.org/repo/flathub.flatpakrepo"; }
  ];
  services.flatpak.packages = [
   "com.valvesoftware.SteamLink"
   "com.adilhanney.saber"
  ];

  # Latest kernel, needed for audio
  boot.kernelPackages = pkgs.pkgsGnu.linuxPackages_latest;

  # Kernel Modules
  boot.extraModulePackages = with config.boot.kernelPackages; [
    v4l2loopback
  ];
  security.polkit.enable = true;

  # Bootloader.
  boot.loader = {
    efi = { canTouchEfiVariables = true; };

    systemd-boot.enable = lib.mkForce false;

    limine = { enable = true;
      efiSupport = true;
      biosDevice = "nodev";
      #extraEntries = ''
      #  menuentry "UEFI Firmware Settings" {
      #    fwsetup
      #  }
      #'';
      secureBoot.enable = true;
      style = {
        wallpapers = [ # Randomizes on boot if more than 1
          "${pkgs.fetchFromGitHub{
            owner = "Patato777";
            repo = "dotfiles";
            rev = "cc363921707807d7ad3e36b462f0df793a0fe18a";
            hash = "sha256-fpXGFNrzbV6K9hoZRX4tGieTLzhpPeGm6wn8CF4OGow=";
          }}/grub/themes/virtuaverse/background.png"
        ];
        graphicalTerminal.background = "FF000000";

      };
    };
  };
  #boot.lanzaboote = {
  #  enable = true;
  #  pkiBundle = "/var/lib/sbctl";
  #};

  # Plymouth
  boot.plymouth.enable = lib.mkForce false; # Conflicts with unl0kr

  networking.hostName = "Sanni"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Sao_Paulo";

  # Select internationalisation properties.
  i18n.defaultLocale = "pt_BR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  #home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ];
  #home-manager.users.luana.programs.plasma = import ./kde.nix;

  home-manager.backupFileExtension = "hm.bkp";
  home-manager.users.luana = {
    home.stateVersion = "26.05";

    home.file = {
      ".local/share/applications/Steam.desktop" = { 
        force = true;
        source = ../Luana-X670E/extra-files/steam.desktop;
      };
    };

    xdg.configFile = {

      # Autostart Steam with -silent
      "autostart/steam.desktop" = { 
        force = true;
        source = ../Luana-X670E/extra-files/steam.desktop;  };
    };
  };


  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  # Configure console keymap
  console.keyMap = "us-acentos";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.luana = {
    isNormalUser = true;
    description = "Luana";
    uid = 1000;
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  services.avahi.enable = true;

  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
   services.openssh.enable = true;

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 7860 1701 9001 4000 5353 9757 9943 9944];
  networking.firewall.allowedUDPPorts = [ 7860 1701 9001 4000 5353 9757 9943 9944];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Run normal binaries
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = (with pkgs; [
    libva
    ocamlPackages.alsa
    alsa-lib
    libxfce4windowing
    xfwm4
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    curl
    dbus
    expat
    fontconfig
    freetype
    fuse3
    gdk-pixbuf
    glib
    gtk3
    icu
    libGL
    libappindicator-gtk3
    libdrm
    libglvnd
    libnotify
    libpulseaudio
    libunwind
    libusb1
    libuuid
    libxkbcommon
    libxml2
    mesa
    nspr
    nss
    openssl
    pango
    pipewire
    systemd
    vulkan-loader
    libX11
    libXScrnSaver
    libXcomposite
    libXcursor
    libXdamage
    libXext
    libXfixes
    libXi
    libXrandr
    libXrender
    libXtst
    libxcb
    libxkbfile
    libxshmfence
    zlib
  ]);

  # Run arm64 binaries
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  # VirtualBox
  virtualisation.virtualbox.host.enable = true;
  users.extraGroups.vboxusers.members = [ "luana" ];
  virtualisation.virtualbox.host.enableExtensionPack = true;
  virtualisation.virtualbox.host.enableKvm = true; ##
  virtualisation.virtualbox.host.enableHardening = false;
  virtualisation.virtualbox.host.addNetworkInterface = false;

  # Docker
  virtualisation.docker.enable = true;

  # Needed to connect iPhone
  services.usbmuxd = {
    enable = true;
    package = pkgs.usbmuxd2;
  };


  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
