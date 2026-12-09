{ pkgs, inputs, ... }:

let
  eww = pkgs.rustPlatform.buildRustPackage {
    pname = "eww-fork";
    version = "git";

    src = pkgs.fetchFromGitHub {
      owner = "Kn4ughty";
      repo = "eww";
      rev = "main";
      hash = "sha256-1OeU2RMC+ZY4UW/ASI/8IPL1WnV9/q6vdqxHP/n+oRs";
    };

    cargoHash = "sha256-Kf99eojqXvdbZ3eRS8GBgyLYNpZKJGIJtsOsvhhSVDk=";

    nativeBuildInputs = [
      pkgs.pkg-config
    ];
    buildInputs = with pkgs; [
      glib
      gtk3
      libdbusmenu-gtk3
      gtk-layer-shell
    ];
  };
  bacon = pkgs.bacon.overrideAttrs (oldAttrs: {
    cargoBuildFlags = (oldAttrs.cargoBuildFlags or [ ]) ++ [
      "--features"
      "sound"
    ];
    buildInputs = (oldAttrs.buildInputs or [ ]) ++ [ pkgs.alsa-lib ];
    nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [ pkgs.pkg-config ];
  });

  # to update: (where <tag> looks like "2026.1005.0-lazer"
  # nix store prefetch-file --json https://github.com/ppy/osu/releases/download/<tag>/osu.AppImage | jq -r .hash
  osu = pkgs.osu-lazer-bin.overrideAttrs (old: rec {
    version = "2026.1117.0";
    src = pkgs.fetchurl {
      url = "https://github.com/ppy/osu/releases/download/${version}-lazer/osu.AppImage";
      hash = "sha256-TrvLW1gcA28WeFUAr1yNE60ebZMZb9Nr6PJFwqDqHS0=";
    };
  });

  # https://github.com/NixOS/nixpkgs/issues/530702
  blender_wrapped = (
    pkgs.symlinkJoin {
      name = "blender_wrapped";
      paths = [
        (pkgs.pkgsRocm.blender.override {
          waylandSupport = true;
        })
      ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/blender \
          --set LD_PRELOAD "${pkgs.rocmPackages.rocm-comgr}/lib/libamd_comgr.so.3"
      '';
    }
  );

  # anki_wrapped = (
  #   pkgs.symlinkJoin {
  #     name = "anki_wrapped";
  #     paths = [ pkgs.anki-bin ];
  #     buildInputs = [ pkgs.makeWrapper ];
  #     postBuild = ''
  #       wrapProgram $out/bin/anki --set QT_IM_MODULE none
  #     '';
  #   }
  # );
in
{
  nixpkgs.overlays = [ inputs.lumin.overlays.default ];
  environment.systemPackages = with pkgs; [
    eww
    # inputs.confetti.packages.${pkgs.system}.default
    bacon
    blender_wrapped
    darktable
    anki
    quickshell
    lumin
    fish
    direnv
    lazygit
    rustup
    nil # nix lsp
    gnumake
    just
    gcc
    cmake
    nodejs_22
    wrangler
    pandoc
    typst
    gettext
    nasm
    qemu
    gdb
    perf
    # jre
    ccls
    # asm-lsp
    pkg-config
    wayland
    libxkbcommon
    rofi
    jq
    unzip
    zip
    p7zip
    bubblewrap
    lsof
    cloc
    usbutils
    ffmpeg
    exiftool
    flac
    yt-dlp
    mpc
    rmpc
    picard
    mpd-mpris
    mpd-discord-rpc
    mpdscribble
    euphonica
    cava
    ripgrep
    bat
    mbuffer
    upower
    (python3.withPackages (
      python-pkgs: with python-pkgs; [
        requests
        watchdog
        colour
        hid
        pillow
        python-mpd2
        python-lsp-server
        mutagen
        pyscreenshot
        raylib
        tkinter
        exrex
        subliminal
      ]
    ))
    uv
    jdk8
    openjdk17
    jdt-language-server
    vim
    tree-sitter
    qbittorrent
    wget
    nmap
    whois
    bluetui
    hyfetch
    meow
    cowsay
    ponysay
    macchina
    btop
    swayfx
    # hyprlandPlugins.hy3
    #hyprlandPlugins.hypr-dynamic-cursors
    swaylock
    hyprlock
    hyprpolkitagent
    hyprpicker
    swayidle
    wayvnc
    slurp
    grim
    wl-clipboard-rs
    wtype
    wev
    wlsunset
    # wayscriber. # its too buggy
    kitty
    ghostty
    brightnessctl
    playerctl
    wiremix
    pulseaudio # for pactl
    pavucontrol
    dua
    fd
    file
    neovide
    firefox
    zathura
    chromium
    hugo
    qmk
    qmk-udev-rules
    screen
    dos2unix
    via
    usbmuxd
    arduino-ide
    arduino-cli
    netcat
    dig
    localsend
    socat
    killall
    git
    github-cli
    git-filter-repo
    stow
    bibata-cursors
    obsidian
    obs-studio
    vesktop
    signal-desktop
    cosmic-files
    yazi
    kdePackages.dolphin
    kdePackages.qtdeclarative
    adwaita-icon-theme
    olympus
    gamemode
    prismlauncher
    # vscode
    # lunarclient
    ckan
    osu
    # osu-lazer-bin
    libreoffice
    mpv
    unrar-free
    feh
    swayimg
    calibre
    krita
    audacity
    miraclecast
    gimp
    inkscape
    aseprite
    gvfs
    sshfs
    cifs-utils
    zfs-prune-snapshots
    distrobox
    bolt
    drm_info
    openrazer-daemon
    polychromatic
    evil-helix
    wireshark
    bottles
    rocmPackages.rocm-smi
    amdgpu_top
    radeontop
    ollama
    android-tools
    android-studio
    scrcpy
    # Uses gtk2, which is now deprecated and banned from being used. :/
    # lutris
    font-manager
    numbat
    openssl
    easyeffects
    icu
    linuxPackages.v4l2loopback
    v4l-utils
    gphoto2
    appimage-run
    tree
    espeak
    pv
    net-tools
    hours
    smartmontools
    exfat
    # testdisk
    # testdisk-qt
    dbeaver-bin
    postgresql
    libnotify
    swaynotificationcenter
    # endpkgs
    nerd-fonts.jetbrains-mono
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    nerd-fonts.jetbrains-mono
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    # maple-mono.NF
    maple-mono.truetype
    nasin-nanpa
    lexend
    helvetica-neue-lt-std
    liberation_ttf
    inter
  ];

  services.udev.packages = with pkgs; [ via ];

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };
  programs.gamemode.enable = true;
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };

  programs.dconf.enable = true;
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/desktop/interface" = {
        gtk-theme = "Adwaita";
        icon-theme = "Flat-Remix-Red-Dark";
        font-name = "Noto Sans Medium 11";
        document-font-name = "Noto Sans Medium 11";
        monospace-font-name = "Noto Sans Mono Medium 11";
      };
    }
  ];

  programs.wireshark.enable = true;

  programs.fish.enable = true;

  #imports = [inputs.hyprland.nixosModules.default];
  #programs.hyprland = {
  #  enable = true;
  #  # plugins = with pkgs.hyprlandPlugins; [
  #  #   hy3
  #  #   hypr-dynamic-cursors
  #  # ];
  #};

  hardware.keyboard.qmk.enable = true;
  hardware.openrazer.enable = true;

  programs.appimage.enable = true;
  programs.appimage.binfmt = true;
  programs.appimage.package = pkgs.appimage-run.override {
    extraPkgs =
      pkgs: with pkgs; [
        webkitgtk_4_1
      ];
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    pipewire
    pipewire.jack
    vulkan-loader
    libX11
    libXcursor
    libxcb
    libXi
    libxkbcommon
    wayland
    libGL
    vulkan-headers
    fontconfig
    fribidi
    freetype
    expat
    harfbuzz
    libgbm
    libdrm
    libpng
    libgpg-error
    e2fsprogs
    glib
    gmp
    mesa
    libglvnd
    openssl
    ghidra-bin
    libxext
    icu
    webkitgtk_4_1
    stdenv.cc.cc.lib
    alsa-lib
    pulseaudio
  ];

  systemd.user.targets.sway-session = {
    description = "sway compositor session";
    bindsTo = [ "graphical-session.target" ];
    wants = [ "graphical-session-pre.target" ];
    after = [ "graphical-session-pre.target" ];
  };

}
