{ identity, ... }:
{
  users.users.${identity.username}.openssh.authorizedKeys.keys = identity.sshAuthorizedKeys;
}
