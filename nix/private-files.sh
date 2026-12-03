umask 077
state=.inv-self-age
identity="${XDG_CONFIG_HOME:-$HOME/.config}/age/inv-self.key"
files=(nix/home/ssh.private.nix nix/home/syncthing.private.nix nix/secrets/syncthing-api-key)

mkdir -p -- "$state"
exec 9<"$state"
flock 9
scratch=$(mktemp -d "$state/.work.XXXXXX")
trap 'rm -r -- "$scratch"' EXIT

for file in "${files[@]}"; do
  name=${file##*/}
  sealed="$file.age"
  previous="$state/$name.age"

  cp -- "$sealed" "$scratch/$name.age"
  age -d -i "$identity" -o "$scratch/$name" "$scratch/$name.age"

  if [[ $INV_SELF_AGE_ACTION == unlock ]]; then
    if [[ -e $file ]] && ! cmp -s -- "$file" "$scratch/$name"; then
      if [[ ! -f $previous ]] || ! age -d -i "$identity" "$previous" | cmp -s -- - "$file"; then
        printf 'Local edits in %s. Save them before unlocking.\n' "$file" >&2
        exit 1
      fi
    fi
  else
    if [[ ! -f $file ]]; then
      printf 'Missing %s. Run nix run .#unlock first.\n' "$file" >&2
      exit 1
    fi
    if ! cmp -s -- "$file" "$scratch/$name"; then
      if ! cmp -s -- "$sealed" "$previous"; then
        printf '%s changed since unlock. Reconcile it with %s before sealing.\n' "$sealed" "$file" >&2
        exit 1
      fi
      age -a -R "$INV_SELF_AGE_RECIPIENTS" -o "$scratch/$name.new.age" "$file"
      mv -T -- "$scratch/$name.new.age" "$scratch/$name.age"
    fi
  fi
done

for file in "${files[@]}"; do
  name=${file##*/}
  if [[ $INV_SELF_AGE_ACTION == unlock ]]; then
    if ! cmp -s -- "$scratch/$name" "$file"; then
      mv -T -- "$scratch/$name" "$file"
    fi
    chmod 600 -- "$file"
  elif ! cmp -s -- "$scratch/$name.age" "$file.age"; then
    cp -- "$scratch/$name.age" "$scratch/$name.new.age"
    mv -T -- "$scratch/$name.new.age" "$file.age"
  fi
  mv -T -- "$scratch/$name.age" "$state/$name.age"
done
