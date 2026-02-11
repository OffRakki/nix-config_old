{ config, pkgs, nixpkgs, hardware, impermanence, nix-colors, nur, ... }: {
  imports = [
    # Importar configuração gerada para os discos
    ./hardware-configuration.nix

    # Importar config para cpu da intel
    hardware.nixosModules.common-cpu-intel

    # Importar config para gpu da nvidia
    hardware.nixosModules.common-gpu-nvidia

    # Importar impermanence (programinha que monta as pastas persistidas)
    impermanence.nixosModules.impermanence
  ];

fileSystems."/data".neededForBoot = true;

nixpkgs.overlays = [ nur.overlay ];

  # Persist important system directories
  # Required for systemd timers and logs to work correctly across reboots
  environment.persistence."/data" = {
    hideMounts = true;
    directories = [
      # System logs
      "/var/log"
      # Systemd state (timers, etc.)
      "/var/lib/systemd"
      # NetworkManager connections (WiFi passwords, etc.)
      "/var/lib/NetworkManager"
      # Bluetooth pairings
      "/var/lib/bluetooth"
      # nixpkgs config
      "/var/lib/nixos"
    ];
    files = [
      # Machine ID - important for systemd and dbus
      "/etc/machine-id"
      # SSH host keys (important for server identity)
      { file = "/etc/ssh/ssh_host_ed25519_key"; parentDirectory = { mode = "0755"; }; }
      { file = "/etc/ssh/ssh_host_ed25519_key.pub"; parentDirectory = { mode = "0755"; }; }
      { file = "/etc/ssh/ssh_host_rsa_key"; parentDirectory = { mode = "0755"; }; }
      { file = "/etc/ssh/ssh_host_rsa_key.pub"; parentDirectory = { mode = "0755"; }; }
    ];
  };

  # Versão 21.11 do NixOS (rolling, tipo arch)
  system.stateVersion = "21.11";
  # Permitir software proprietário
  nixpkgs.config.allowUnfree = true;

  services = {
    xserver = {
      # X11
      enable = false;
      # Habilitar GDM
      displayManager.gdm.enable = false;
      # Habilitar gnome
      desktopManager.gnome.enable = false;
    };

    # Fazer o promptzinho de senha do gpg funcionar
    dbus.packages = [ pkgs.gcr ];
  };

  nix = {
    # Use latest stable nix (nixUnstable is deprecated)
    package = pkgs.nixVersions.latest;
    # Use flakes and new commands via settings
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      warn-dirty = false;
      # Automatically optimise the store
      auto-optimise-store = true;
    };
    # Use nixpkgs from the flake
    registry = {
      nixpkgs.flake = nixpkgs;
      nix-colors.flake = nix-colors;
    };
    # Automatically garbage collect unused packages
    # (Does not delete old system generations,
    # use sudo nix-collect-garbage -d for that)
    gc = {
      automatic = true;
      dates = "daily";
    };
  };

  networking = {
    # Nome do pc
    hostName = "rimuru";
    # Networking manager (dhcp e tal)
    networkmanager.enable = true;
  };

  # Inglês com suporte utf8
  i18n.defaultLocale = "en_US.UTF-8";
  # Fuso horário
  time.timeZone = "America/Sao_Paulo";

  boot = {
    # Telinha bonitinha de boot (n fica o tempo inteiro, pq o nix só inicia ela meio tarde, mas enfim)
    plymouth.enable = true;
    # Linux zen
    kernelPackages = pkgs.linuxPackages_zen;
    # Parametros de kernel para ele n printar mil coisas
    kernelParams = [ "quiet" "udev.log_priority=3" ];
    consoleLogLevel = 3;
    # Configs do sysctl
    kernel.sysctl = {
      # Star Citizen
      "vm.max_map_count" = 16777216;
      # League of Legends
      "abi.vsyscall32" = 0;
    };
    # Suporte ao btrfs no boot
    supportedFilesystems = [ "btrfs" "ntfs" ];
    # Configurações do boot loader
    loader = {
      # Não mostrar se não segurar shift
      timeout = 0;
      systemd-boot = {
        enable = true;
        consoleMode = "max";
        editor = false;
      };
      efi.canTouchEfiVariables = true;
    };
  };

  programs = {
    dconf.enable = true;
    # Usar gpg como gerenciador de chaves SSH
    ssh.startAgent = false;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
    # Gamemode
    gamemode.enable = true;
    # fuse
    fuse.userAllowOther = true;
    # Configurações globais do fish
    # (precisa aqui pra configuração do usuário ter as completions dos programas do sistema)
    fish = {
      enable = true;
      vendor = {
        completions.enable = true;
        config.enable = true;
        functions.enable = true;
      };
    };
  };

  hardware = {
    # Graphics (opengl is deprecated, use graphics instead)
    graphics.enable = true;
    # OTD
    opentabletdriver.enable = true;
    # PulseAudio
    pulseaudio.enable = true;
    # Desabilitar offload PRIME
    nvidia = {
      prime.offload.enable = false;
      modesetting.enable = true;
      powerManagement.enable = false;
      package = config.boot.kernelPackages.nvidiaPackages.beta;
    };
  };
}
