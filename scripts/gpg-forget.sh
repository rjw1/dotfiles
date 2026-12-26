#!/usr/bin/env bash
# script to forget GPG passphrases pinentry-mac saved to the keychain once
# they are too old. Run by _Library/LaunchAgents/local.gpg-forget.plist
#
# usage: gpg-forget.sh [max age in seconds, default 36000 (10 hours)]

# launchd starts jobs with a minimal PATH. System tools go first because
# this needs macOS date, not GNU date.
PATH=/usr/bin:/bin:/opt/homebrew/bin:/usr/local/bin:/usr/local/MacGPG2/bin

max_age=${1:-36000}
now=$(date +%s)

# Without -d this only dumps attributes, never the passphrases
security dump-keychain | awk -F'"' '
  /^keychain:/                  { acct = ""; made = "" }
  $2 == "acct"                  { acct = $4 }
  $2 == "cdat"                  { made = substr($4, 1, 14) }
  $2 == "svce" && $4 == "GnuPG" { print made, acct }
' | while read -r made acct
do
  created=$(date -j -u -f %Y%m%d%H%M%S "$made" +%s) || continue
  age=$((now - created))
  echo "$acct is $((age / 60)) minutes old"
  if [ "$age" -ge "$max_age" ]
  then
    # restart the agent too, so it doesn't keep its own copy in memory
    security delete-generic-password -s GnuPG -a "$acct" >/dev/null &&
      gpgconf --kill gpg-agent &&
      echo "$acct removed"
  fi
done
