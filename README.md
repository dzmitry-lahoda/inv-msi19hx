inv-msi18hx
~~~~

# keys

- private key in TMP for age, non quantum resitant
- private key in TMP for ssh, quantum resistant

## Private files

Put the age identity at `${XDG_CONFIG_HOME:-$HOME/.config}/age/inv-self.key`. From the checkout root, set up the Git filter once.

```sh
nix build .#git-age-filter --out-link "$(git rev-parse --git-common-dir)/inv-self-age"
"$(git rev-parse --git-common-dir)/inv-self-age/bin/git-age-filter" install
```

Edit `nix/home/ssh.nix`, `nix/home/syncthing.nix`, and `nix/secrets/syncthing-api-key` in place. Git uses age to encrypt them when staging and decrypt them on checkout. Run `nix run .#activate` to apply the static Nix modules. Syncthing reads its API key from its local configuration. The activation flake excludes the checked-out API key from its source tree.
