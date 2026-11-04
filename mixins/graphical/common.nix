{
  pkgs,
  lib,
  inputs,
  config,
  myOverlays,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    fluffychat
    signal-desktop
    firefox
    pavucontrol

    # picture editing
    gimp
    qimgv
    darktable

    whisrs

    # document viewing
    foliate # ebook viewer (supports pdf as well)

    # music player
    kdePackages.elisa

    alacritty
    alacritty-theme
    swappy # clipboard screenshot editor

    nautilus

    v4l-utils
    ffmpeg
    (pkgs.wrapOBS {
      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-vaapi # optional AMD hardware acceleration
        obs-gstreamer
        obs-vkcapture
      ];
    })
  ];

  # Enable the user service.
  systemd.user.services.whisrs = {
    description = "Whisrs Speech-to-Text Daemon";
    wantedBy = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];

    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.whisrs}/bin/whisrsd";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  boot.extraModulePackages = with config.boot.kernelPackages; [
    v4l2loopback
  ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    	options v4l2loopback devices=2 video_nr=1,2 card_label="OBS Cam, Virt Cam" exclusive_caps=1
  '';
  security.polkit.enable = true;
}
