{ identity, pkgs, ... }:
{
  wsl = {
    enable = true;
    defaultUser = identity.username;
  };

  # WSL has no virtual consoles; agetty on tty1 is hung up during a switch and
  # the unit fails after hitting its restart limit. NixOS-WSL sets
  # console.enable = false, which no longer disables the tty1 getty in nixpkgs:
  # getty.target wants autovt@tty1, an alias instance of getty@.service, so
  # both instance names are disabled.
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  # WSL generates wsl-mnt-guard.service at boot so that unmounts during shutdown
  # do not propagate to other distributions through /mnt/wsl. The generated unit
  # calls /bin/true and /bin/mount, which do not exist on NixOS, so redefine it
  # with store paths. A unit in /etc/systemd/system replaces the generated one
  # entirely, so the other settings are copied from WSL's unit.
  systemd.services.wsl-mnt-guard = {
    description = "WSL Cross-Distribution Mount Guard";
    after = [
      "local-fs.target"
      "remote-fs.target"
    ];
    unitConfig.ConditionPathIsMountPoint = "/mnt/wsl";
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/true";
      ExecStop = "-${pkgs.util-linux}/bin/mount --make-rslave /mnt/wsl";
    };
  };
}
