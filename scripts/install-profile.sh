#!/usr/bin/env bash
set -euo pipefail
PROFILE="${1:-profiles/deferral-90days.mobileconfig}"

if [[ ! -f "$PROFILE" ]]; then
  echo "Profile not found: $PROFILE" >&2
  exit 1
fi

MACOS_VERSION=$(sw_vers -productVersion)
MACOS_MAJOR=${MACOS_VERSION%%.*}
if (( MACOS_MAJOR >= 27 )) && grep -Fq 'forceDelayedMajorSoftwareUpdates' "$PROFILE"; then
  printf 'macOS %s removed legacy upgrade deferrals. Use the declarative policy through MDM (see README.md).\n' "$MACOS_VERSION" >&2
  exit 1
fi

# Generate two distinct UUIDs
UUID1=$(uuidgen)
UUID2=$(uuidgen)

# Create profile with UUIDs inserted
TEMP_DIR=$(mktemp -d)
TEMP_PROFILE="$TEMP_DIR/profile.mobileconfig"
trap 'rm -rf "$TEMP_DIR"' EXIT
sed -e "s/PAYLOAD-UUID/$UUID1/" -e "s/PROFILE-UUID/$UUID2/" "$PROFILE" > "$TEMP_PROFILE"

echo "Installing profile: $PROFILE"
echo "  Payload UUID: $UUID1"
echo "  Profile UUID: $UUID2"

# macOS 11 and later require manual installation for local profiles.
if (( MACOS_MAJOR < 11 )) && sudo /usr/bin/profiles install -type configuration -path "$TEMP_PROFILE" 2>/dev/null; then
  echo "Done. Check System Settings → Privacy & Security → Profiles to verify."
else
  echo "Opening profile in System Settings for manual approval..."
  open "$TEMP_PROFILE"
  echo "Press Enter after you've approved (or declined) the profile in System Settings."
  read -r
fi
