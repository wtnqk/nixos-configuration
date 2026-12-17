# Network settings shared by every Darwin host.
{ identity, ... }:
{
  networking.hostName = identity.hostName;
}
