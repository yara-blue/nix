{
  pkgs,
  lib,
  hostname,
  ...
}:
let
  high_dpi_sizes = {
    terminal = 20;
    applications = 12;
    desktop = 12;
  };
  low_dpi_sizes = {
    terminal = 13;
    applications = 8;
    desktop = 8;
  };
  sizes =
    {
      "work" = high_dpi_sizes;
      "abydos" = high_dpi_sizes;
      "prometheus" = low_dpi_sizes;
    }
    ."${hostname}";
in
{
  environment.systemPackages = with pkgs; [
    grim # screenshot functionality
    slurp # screenshot functionality
    swaybg # wallpaper
    wl-clipboard # wl-copy and wl-paste for copy/paste from stdin / stdout

    hyprpicker # color picker
    kooha # screen recording

    waybar
    # widgets
    # text-widget

    kickoff
    kickoff-dot-desktop

    break-enforcer

    alsa-utils

    tuigreet
    plymouth
    plymouth-blahaj-theme
  ];

  # environment.pathsToLink = [
  # 	"/share/applications"
  # 	"/share/xdg-desktop-portal"
  # ];

  services.break-enforcer = {
    enable = true;
    tcp-api = true;
    work-duration = "25m";
    break-duration = "5m";
    break-start-notify = [
      "audio"
      "command(${pkgs.procps}/bin/pkill --ignore-ancestors --full java.*minecraft)"
    ];
    break-end-notify = [ "audio" ];
    work-reset-notify = [ ];
  };
  # services.greetd = {
  #   enable = true;
  #   settings = rec {
  #     initial_session = {
  #       command = "${config.programs.sway.package}/bin/sway";
  #       user = "yara";
  #     };
  #     default_session = initial_session;
  #   };
  # };

  imports = [
    ./desktop-env/niri.nix
    ./desktop-env/gnome.nix
    ./desktop-env/sway.nix
    ./desktop-env/gdm.nix
  ];

  gdm.enable = true;
  gnome.enable = true;
  sway.enable = true;
  niri.enable = true;

  # stores secrets in pass password store
  services.passSecretService.enable = true;
  services.gnome.gnome-keyring.enable = true;
  security.polkit.enable = true;

  # for minecraft server plugin
  age.secrets.mc-server-address = {
    owner = "yara";
    group = "users";
    mode = "400";
    rekeyFile = ./../secrets/system/mc-server-address.age;
  };

  specialisation.day.configuration = {
    stylix.base16Scheme = lib.mkForce "${pkgs.base16-schemes}/share/themes/selenized-light.yaml";
  };

  stylix = {
    enable = true;
    # anything from: https://tinted-theming.github.io/tinted-gallery/
    # base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
    # base16Scheme = "${pkgs.base16-schemes}/share/themes/nord.yaml";
    # base16Scheme = "${pkgs.base16-schemes}/share/themes/kanagawa.yaml";
    # base16Scheme = "${pkgs.base16-schemes}/share/themes/selenized-light.yaml";
    # base16Scheme = "${pkgs.base16-schemes}/share/themes/solarized-light.yaml";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/rose-pine-moon.yaml";

    targets.plymouth.enable = false;

    fonts = {
      sizes = sizes;
      serif = {
        package = pkgs.dejavu_fonts;
        name = "DejaVu Serif";
      };
      sansSerif = {
        package = pkgs.dejavu_fonts;
        name = "DejaVu Sans";
      };
      monospace = {
        package = pkgs.dejavu_fonts;
        name = "FantasqueSansM Nerd Font Mono";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
    };
  };

  systemd.services.theme-switcher = {
    enable = true;
    description = "switch to dark mode at night, light mode during the day";
    unitConfig = {
      Type = "simple";
    };
    serviceConfig = {
      ExecStart = "${pkgs.switch-theme}/bin/switch-theme";
    };
    wantedBy = [ "multi-user.target" ];
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
      xdg-desktop-portal-wlr
    ];
    config.common.default = [ "gtk" ];
  };
}
