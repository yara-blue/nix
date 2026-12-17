{
  pkgs,
  lib,
  myOverlays,
  hostname,
  ...
}:
let
  editor =
    {
      "work" = "nix run ~/Projects/yi/.";
      "abydos" = "nix run ~/Projects/yi/.";
      "prometheus" = "nix run github:yara-blue/yi";
    }
    ."${hostname}";
  exclude-calendar-args = lib.strings.join " " (
    map (cal: "--exclude-calendar " + cal) (
      map lib.strings.escapeShellArg [
        "Agenda Eva"
        "Boodschappen"
        "Huishouden"
      ]
    )
  );
in
{
  users.users.yara.isNormalUser = true;
  users.users.yara.extraGroups = [ "adbusers" ];
  users.defaultUserShell = pkgs.fish;

  programs = {
    fish.enable = true;
  };

  environment.localBinInPath = true;
  environment.shellAliases = {
    # Git abbreviations
    "gau" = "git add --update";
    "ga" = "git add";
    "gcmsg" = "git commit -am";
    "gcob" = "git checkout -b";
    "gd" = "git diff";
    "gst" = "git status";
    "gp" = "git push";
    "gpf" = "git push --force-with-lease";

    # jj abbreviations
    "js" = "jj status";
    "jd" = "jj describe -m";
    "jf" = "jj diff";
    "jdr" = "jj describe -r";
    "jn" = "jj edit @+";
    "jp" = "jj edit @+";

    # other
    "v" = editor;
    "ca" = "khal new -a";
    "cl" = "khal list " + exclude-calendar-args;
    "c" = "khal calendar";
    "m" = "neomutt";
    "la" = "exa -la";
    "ls" = "exa";

    "tt" = "trash put";
    "ctrlc" = "wl-copy";
    "ctrlv" = "wl-paste";

    "big" = "alacritty msg config font.size=30";
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    dina-font
    proggyfonts
    libertine
    nerd-fonts.open-dyslexic
    nerd-fonts.im-writing
    nerd-fonts.fira-code
    nerd-fonts.caskaydia-mono
    nerd-fonts.fantasque-sans-mono
    xkcd-font
  ];

  # enable usb automount
  services.devmon.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true; # thumbnail support
  services.udisks2.enable = true;

  environment.sessionVariables = {
    VISUAL = "nix run ~/Projects/yi/.";
    EDITOR = "nix run ~/Projects/yi/.";
  };

  networking.extraHosts = ''
    	192.168.1.43 sgc
    	192.168.1.15 asgard
  '';

  nixpkgs = {
    overlays = myOverlays;
    config.allowUnfree = true;
  };
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [
    "root"
    "@wheel"
    "yara"
  ];

  # secrets management
  age = {
    identityPaths = [ "/home/yara/.ssh/yara_agenix_ed25519" ]; # TODO relative?
  };

  # WARNING/NOTE
  # If you get an error that the identity files where not found then they may
  # have been garbage collected (since only needed by agenix edit not by flake?)
  # explicitly running `nix flake archive` before `agenix edit` resolves that.
  age.rekey =
    let
      yubikey1 = ../age-yubikey-identity-1b1c41c4.pub; # NOTE: see above
      yubikey2 = ../age-yubikey-identity-3035da2f.pub; # NOTE: see above
      hostPubkey =
        {
          "work" =
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPtMJfpjMBdWXrXEzm8wvuvVVSl5IQqDJv0slYnGuhJA yara@work";
          "abydos" =
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIzIRtes7reuVAAUZnRj5O3ti+aSURofgbS4DbTkmVvU yara@abydos";
          "prometheus" =
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINspiwjBmeiIEpodnaBobSRJKnJAnxXeAGcsEJz466Va root@prometheus-nix";
        }
        ."${hostname}";
    in
    {
      inherit hostPubkey;
      masterIdentities = [
        yubikey1
        yubikey2
      ];
      storageMode = "local";
      localStorageDir = ./. + "/../secrets/system/rekeyed/${hostname}";
    };

  # users.users.root.hashedPasswordFile = config.age.secrets.root-pw-hash.path;
}
