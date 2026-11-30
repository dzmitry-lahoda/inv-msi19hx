#!/bin/sh
set -eu

identity="${XDG_CONFIG_HOME:-$HOME/.config}/age/inv-self.key"
modules="${XDG_STATE_HOME:-$HOME/.local/state}/inv-self/modules"

(umask 077; mkdir -p -- "$modules")
exec 9<"$modules"
if ! flock -n 9; then
  printf 'Could not lock %s. Check for another activation in progress.\n' "$modules" >&2
  exit 1
fi

printf 'Decrypting Home Manager modules...\n' >&2
(
  unpack=$(mktemp -d "$modules/.unpack.XXXXXX")
  trap 'rm -r -- "$unpack"' EXIT

  for module in ssh syncthing; do
    age -d -i "$identity" -o "$unpack/$module.nix" "nix/home/$module.nix.age"
  done
  for module in ssh syncthing; do
    mv -T -- "$unpack/$module.nix" "$modules/$module.nix"
  done
)

printf 'Decrypted Home Manager modules are in %s\n' "$modules"
printf 'Evaluating and building the Home Manager generation before switching...\n' >&2
INV_SELF_MODULE_DIR="$modules" home-manager switch --impure --flake .#dz --print-build-logs \
  --extra-experimental-features 'nix-command flakes' 9>&-
