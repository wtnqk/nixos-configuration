# OpenSSH server. NixOS only: nix-darwin manages Apple's server with
# services.openssh in a different shape, and the macOS hosts take their server
# settings from that instead.
{
  services.openssh = {
    enable = true;
    ports = [ 2222 ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}
