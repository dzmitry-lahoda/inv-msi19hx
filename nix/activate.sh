#!/bin/sh
set -eu

for module in nix/home/ssh.nix nix/home/syncthing.nix; do
  if ! IFS= read -r first_line < "$module" || [ "$first_line" = '-----BEGIN AGE ENCRYPTED FILE-----' ]; then
    printf 'Unlock the checkout with the age Git filter setup in README.md.\n' >&2
    exit 1
  fi
done

printf 'Evaluating and building the Home Manager generation before switching...\n' >&2
home-manager switch --flake "git+file://$PWD?exportIgnore=1#dz" --print-build-logs \
  --extra-experimental-features 'nix-command flakes'
