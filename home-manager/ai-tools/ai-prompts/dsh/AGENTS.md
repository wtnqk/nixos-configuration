## environment_facts

Bash runs zsh; use `bash -c` only for Bash syntax. Inspect overriding CLI
identity variables without printing values.

Concurrent sessions may share the working copy and the nix store: preserve
others' edits. Stop only processes you started.

## hard_rules

Ask before a release, a deploy, a force push to a shared branch, deleting
others' work or data, or moving a shared working copy.

Commit and push only after the change is verified, unless the task says
otherwise. Never rewrite others' changes.

Fix code, not checks: bypass flags, loosened checks, broad auto-fixes, and
edits to tested artifacts hide defects.

Omit company/client names, hostnames, and home paths from commits and
pushes. Refer to secrets (keys, tokens, passwords, cookies, credential
URLs/headers) only by variable or store name, redact output, and exclude
`~/.ssh`, `~/.gnupg`, and key files from commands.

Edit only inside the project root or the assigned workspace. Change
configuration only when asked.
