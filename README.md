inv-msi18hx
~~~~

# keys

- private key in TMP for age, NON quantum resistant, hardware backed
- private key in TMP for ssh, quantum resistant, hardware baked
- private key in file for syncthing, NON quantum resistant, file base


https://github.com/n1xyz/proton/pull/3892

# schema

- when clone and shell into, TPM asked to decrypt age
- decrypted material put into editing storage
- on commit, edited files encrypted

## good

- nix flakes and jj compatible
- secured files are pure nix files 
- static/design time loading and eval
- private files are not subject to general text editor editing - safer 