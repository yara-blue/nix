{ pkgs, ... }:
{
  nix.distributedBuilds = true;
  nix.settings.builders-use-substitutes = true;

  nix.buildMachines = [
    {
      hostName = "abydos";
      protocol = "ssh-ng";
      sshUser = "remotebuild";
      sshKey = "/root/.ssh/id_ed25519";
      system = "x86_64-linux";
      supportedFeatures = [
        "nixos-test"
        "big-parallel"
        "kvm"
      ];
      speedFactor = 9999;
    }
  ];
}
