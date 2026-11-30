inv-msi18hx
~~~~

# keys

- private key in TMP for age, non quantum resitant
- private key in TMP for ssh, quantum resistant

## Private files

Put the age identity at `${XDG_CONFIG_HOME:-$HOME/.config}/age/inv-self.key`. From the checkout root, unlock the private files and activate Home Manager.

```sh
nix run .#unlock
nix run .#activate
```

Edit `nix/home/ssh.nix`, `nix/home/syncthing.nix`, and `nix/secrets/syncthing-api-key` in place. Run `nix run .#seal` before committing private edits. Git and JJ track the `.age` files. Run `nix run .#unlock` after switching to a revision that updates them. Unlock preserves local edits and reports conflicts.

Activation imports the two plaintext Nix modules from a local `nix/home` input. The modules and generated configuration can be readable in the Nix store. Syncthing uses the API key in its own local configuration.

JJ can run checkout and unlock together through a repository-local alias. Add this to the repository configuration using `jj config edit --repo`.

```toml
[aliases]
edit-unlock = ["util", "exec", "--", "sh", "-c", 'cd "$(jj root)" && jj edit "$@" && nix run .#unlock', "jj-edit-unlock"]
```

Use `jj edit-unlock REVISION` on revisions that use the `.age` layout.
