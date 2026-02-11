{ pkgs, config, nix-colors, ... }: {

  # Importar arquivos .nix
  imports = [
    ./starship.nix
    ./gtk.nix
    ./discord.nix
    ./fish.nix
    ./nvim.nix
    ./neofetch.nix
    #./i3.nix
    ./sway.nix
    ./swaylock.nix
    ./swayidle.nix
    ./waybar.nix
    ./mako.nix
    #./polybar.nix
    ./alacritty.nix
    #./dunst.nix
  ];

  # Color scheme
  colorscheme = nix-colors.colorSchemes.${import ./current-scheme.nix};

  # bin scripts
  home.file.bin.source = ./scripts;
  home.sessionPath = [ "${config.home.homeDirectory}/bin" ];

  # Persist directories without declarative options
  home.persistence = {
    "/data/home/rakki" = {
      # Allow root to access (needed for some operations)
      allowOther = true;
      # Directories to persist
      directories = [
        # Basic directories
        "Documents"
        "Downloads"
        "Games"
        "Music"
        "Pictures"
        "Videos"
        ".scripts"

        # SSH keys and known_hosts (important!)
        ".ssh"

        # Steam directories
        #".steam"
        #".local/share/Steam"

        # Lutris data
        ".config/lutris"
        ".local/share/lutris"

        # MultiMC data
        ".local/share/multimc"

        # Discord data
        #".config/discord"

        # Spotify data
        ".config/spotify"

        # GPG keys
        ".gnupg"

        # KDE Connect data
        ".config/kdeconnect"

        # osu! data
        ".local/share/osu"

        # pass (password store) data
        ".local/share/password-store"

        # Chrome data
        ".config/google-chrome"

        # nix-index cache
        ".cache/nix-index"

        # Fish shell history
        ".local/share/fish"
      ];

      # Persist individual files
      files = [
        ".bash_history"
      ];
    };
  };

  home.sessionVariables = {
    TERMINAL = "alacritty";
    GTK_IM_MODULE = "cedilla";
    QT_IM_MODULE = "cedilla";
  };

  # Programs without dedicated nix modules
  home.packages = with pkgs; [
    # Terminal programs
    eza # Replacement for exa (deprecated)
    ranger
    dragon-drop
    bpytop
    bottom
    bat
    rsync
    gamemode
    udiskie
    escrotum
    octave
    libnotify
    killall
    xorg.xkill
    cava
    ncdu
    imv
    jq
    jp2a
    xorg.xhost # xlibs is deprecated, use xorg
    fzf
    ripgrep
    fd

    # GUI programs
    google-chrome
    discord
    spotify
    lutris
    #steam
    multimc
    osu-lazer
    opentabletdriver
    mpv
    rofi
    flameshot
    pavucontrol
    easyeffects # Replacement for pulseeffects-legacy
    nur.repos.misterio.comma
    kdeconnect

    # Fonts
    fira
    fira-code
    fira-code-symbols
    nerd-fonts.fira-code # Updated nerdfonts syntax
    siji
    unifont
  ];
  # Registrar fontes instaladas
  fonts.fontconfig.enable = true;

  # Habilitar pass, com suporte a OTP
  programs.password-store = {
    enable = true;
    package = pkgs.pass.withExtensions (exts: [ exts.pass-otp ]);
  };

  # Habilitar e configurar git
  programs.git = {
    enable = true;
    userName = "Fernando Marques";
    userEmail = "fernandomarques1505@gmail.com";
    signing = {
      signByDefault = true;
      key = "96FEAECF00C9EA0390CA35BF2A810BD6F5997B29";
    };
    extraConfig.init.defaultBranch = "main";
  };

  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
    sshKeys = [ "DEAD5F7E7AA0BF26A2F59707D84E100417E1F3B2" ];
    pinentryFlavor = "gnome3";
  };

  # Usar tema do GTK no QT
  qt = {
    enable = true;
    platformTheme = "gtk";
  };
  programs.nix-index = {
    enable = true;
  };
}
