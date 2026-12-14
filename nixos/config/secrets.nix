{
  # Decrypt with the host SSH key converted to age. The key lives only on the
  # machine. A new key decrypts nothing until the editing key adds it as a
  # recipient in .sops.yaml of the repository that defines the host.
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
}
