#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
cd "$(dirname "$0")"

printf '\n  MVP SENSI — OWNER PASSWORD SETUP\n\n'
read -r -s -p 'Set access password: ' pass1; printf '\n'
read -r -s -p 'Confirm access password: ' pass2; printf '\n'
if [ -z "$pass1" ]; then echo 'ERROR: Password cannot be empty.'; exit 1; fi
if [ "$pass1" != "$pass2" ]; then echo 'ERROR: Passwords do not match.'; exit 1; fi
if [ "${#pass1}" -lt 8 ]; then echo 'ERROR: Use at least 8 characters.'; exit 1; fi
printf '%s' "$pass1" | sha256sum | awk '{print $1}' > access.sha256
chmod 600 access.sha256
unset pass1 pass2
printf '\nPassword hash created in access.sha256. Upload this file with the project files.\n'
printf 'Never upload or share the original password.\n'
