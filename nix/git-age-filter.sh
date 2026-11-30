identity="${XDG_CONFIG_HOME:-$HOME/.config}/age/inv-self.key"
umask 077

case "${1:-}" in
  smudge)
    exec age -d -i "$identity"
    ;;
  clean)
    scratch=$(mktemp -d)
    trap 'rm -r -- "$scratch"' EXIT
    cat > "$scratch/input"

    if age-inspect "$scratch/input" > /dev/null 2>&1; then
      cat "$scratch/input"
    elif git cat-file blob ":$2" > "$scratch/staged" 2>/dev/null &&
         age -d -i "$identity" "$scratch/staged" > "$scratch/decoded" 2>/dev/null &&
         cmp -s "$scratch/input" "$scratch/decoded"; then
      cat "$scratch/staged"
    else
      age -a -R "$INV_SELF_AGE_RECIPIENTS" "$scratch/input"
    fi
    ;;
  install)
    cd "$(git rev-parse --show-toplevel)"
    if [[ ! -r $identity ]]; then
      printf 'Cannot read age identity at %s\n' "$identity" >&2
      exit 1
    fi
    chmod 700 nix/secrets
    filter="\"\$(git rev-parse --git-common-dir)/inv-self-age/bin/git-age-filter\""
    git config --local filter.inv-self-age.required true
    git config --local filter.inv-self-age.clean "$filter clean %f"
    git config --local filter.inv-self-age.smudge "$filter smudge"

    scratch=$(mktemp -d)
    trap 'rm -r -- "$scratch"' EXIT
    files=(nix/home/ssh.nix nix/home/syncthing.nix nix/secrets/syncthing-api-key)

    for file in "${files[@]}"; do
      if [[ -f $file ]] &&
         git cat-file blob ":$file" > "$scratch/staged" 2>/dev/null &&
         cmp -s "$file" "$scratch/staged"; then
        age -d -i "$identity" -o "$scratch/${file##*/}" "$file"
      fi
    done
    for file in "${files[@]}"; do
      if [[ -f "$scratch/${file##*/}" ]]; then
        mv -T -- "$scratch/${file##*/}" "$file"
      fi
    done
    ;;
  *)
    printf 'Usage: git-age-filter install\n' >&2
    exit 2
    ;;
esac
