#!/usr/bin/env bash
# Fail when a file under the given directory contains a literal absolute home
# path such as /home/<name> or /Users/<name>. These leak the local account
# layout into a public repository. Interpolated forms like /home/${user} are
# allowed because they carry no name.
set -euo pipefail

root=${1:?usage: check-home-paths.sh <directory>}

status=0
grep -rInE --exclude-dir=.git '/(home|Users)/[A-Za-z0-9._-]+' "$root" || status=$?

case $status in
0)
  printf 'error: literal home paths found (lines above)\n' >&2
  exit 1
  ;;
1) ;;
*)
  printf 'error: grep failed with status %s\n' "$status" >&2
  exit 2
  ;;
esac
