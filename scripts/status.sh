#!/usr/bin/env bash
set -euo pipefail
MACOS_VERSION=$(sw_vers -productVersion)
printf 'macOS: %s\n' "$MACOS_VERSION"

if (( ${MACOS_VERSION%%.*} >= 27 )); then
  printf '%s\n' 'Legacy upgrade deferrals were removed. Check the declarative policy in your MDM console.'
elif PROFILES=$(/usr/bin/profiles list -type configuration 2>/dev/null); then
  if grep -Eq 'profileIdentifier:[[:space:]]+org\.stayonsequoia\.profile[[:space:]]*$' <<< "$PROFILES"; then
    printf '%s\n' 'The deferral profile is installed. Check its delay in System Settings.'
  else
    printf '%s\n' 'The deferral profile was not listed in this scope.'
  fi
else
  printf '%s\n' 'Could not list configuration profiles.'
fi

printf '\n%s\n' 'To verify which upgrades are offered, check System Settings → General → Software Update.'
printf '\n%s\n' 'Software Update preferences (for reference only):'
defaults read /Library/Preferences/com.apple.SoftwareUpdate 2>/dev/null || true
