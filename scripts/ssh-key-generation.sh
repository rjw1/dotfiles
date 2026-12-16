#!/usr/bin/env bash
# script to generate ssh keys if they dont exist

KEYS="github gitlab personal dxw govpress codeberg"

generate() {
  local key=$1 type=$2
  shift 2
  local keypath=~/.ssh/id_$type.$key
  if [ ! -f "$keypath" ]; then
    echo "$type $key does not exist"
    # ssh-keygen treats a failed askpass as an empty passphrase and writes
    # an unencrypted key, so make sure the entry decrypts to something first.
    if [ -z "$(pass show "sshkey/$key" 2>/dev/null | head -n1)" ]; then
      echo "No passphrase in pass at sshkey/$key, skipping $type $key" >&2
      return 1
    fi
    echo "Generating $type $key"
    SSHKEY=$key SSH_ASKPASS_REQUIRE=force SSH_ASKPASS="$HOME/bin/sshkey-pass" \
      ssh-keygen -o -a 1024 -t "$type" "$@" -f "$keypath" -C "bob+$key@$HOSTNAME" </dev/null
    if ssh-keygen -y -P "" -f "$keypath" >/dev/null 2>&1; then
      echo "$type $key came out unencrypted, removing it" >&2
      rm -f "$keypath" "$keypath.pub"
      return 1
    fi
  else
    echo "$type $key does exist"
  fi
}

for key in $KEYS; do
  generate "$key" ed25519
  generate "$key" mldsa44-ed25519
  generate "$key" ecdsa -b 521
done
