{ pkgs, config, ... }:
{
  services.xremap = {
    enable = true;

    # Sway is based on wlroots
    withWlroots = true;

    config.modmap = [
      {
        name = "Disable Alt in Firefox";

        application.only = [
          "firefox"
        ];

        remap = {
          "Alt_L" = [ ];
          "Alt_R" = [ ];
        };
      }
    ];
  };
}
