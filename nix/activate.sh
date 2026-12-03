#!/bin/sh
set -eu

state=.inv-self-age
(umask 077; mkdir -p -- "$state")
exec 9<"$state"
flock 9

for module in nix/home/ssh.private.nix nix/home/syncthing.private.nix; do
  if ! IFS= read -r first_line < "$module" || [ "$first_line" = '-----BEGIN AGE ENCRYPTED FILE-----' ]; then
    printf 'Unlock this checkout with nix run .#unlock.\n' >&2
    exit 1
  fi
done

printf 'Evaluating and building the Home Manager generation before switching...\n' >&2
home-manager switch --flake .#dz --override-input private-home "path:$PWD/nix/home" \
  --print-build-logs --extra-experimental-features 'nix-command flakes' 9>&-
