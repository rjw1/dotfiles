#!/usr/bin/env bash
# script to generate ssh keys if they dont exist

KEYS="github gitlab personal dxw govpress codeberg"

generate() {
  local key=$1 type=$2
  shift 2
  local keypath=~/.ssh/id_$type.$key
  if [ ! -f "$keypath" ]; then
    echo "$type $key does not exist"
    echo "Generating $type $key"
    ssh-keygen -o -a 1024 -t "$type" "$@" -f "$keypath" -C "bob+$key@$HOSTNAME"
  else
    echo "$type $key does exist"
  fi
}

for key in $KEYS; do
  generate "$key" ed25519
  generate "$key" mldsa44-ed25519
  generate "$key" ecdsa -b 521
done
