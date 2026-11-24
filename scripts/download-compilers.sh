#!/usr/bin/env bash
#
# download-compilers.sh - download a complete, offline-installable set of
# Debian compiler packages (.debs) into compilers/debs/.
#
# Usage:   scripts/download-compilers.sh        (run it in the archive folder)
#
# Run on the Debian release your recovery Tails is built on (Tails 7 =
# Debian 13 "trixie"). No sudo needed. Needs dpkg-dev (for
# dpkg-scanpackages): sudo apt install dpkg-dev
# The machine's own apt sources are not used: see scripts/debian-apt.sh.
#
# Nothing is installed on this machine: apt only downloads. It fetches the
# packages below PLUS everything they depend on, as if for an empty computer,
# so the set is complete for a fresh Tails.
#
# Result:
#   compilers/debs/            the .debs + a Packages index (lets apt install from the folder)
#   compilers/CONTENTS.txt     what was downloaded
#
# On Tails, install them as described in the archive README, section 7.1.

set -euo pipefail

# What to download. apt adds every dependency automatically.
PACKAGES=(
    build-essential   # gcc, g++, make, binutils, C library headers, dpkg-dev
    libgmp-dev        # maths library: needed to compile ssss

    # Development files for building GnuPG from source (insurance for a
    # future OS without GnuPG; Tails already includes it):
    zlib1g-dev
    libgpg-error-dev
    libgcrypt20-dev
    libassuan-dev
    libksba-dev
    libnpth0-dev

    # Archive-building tools (used offline on Tails, not for compiling):
    xorriso           # builds the archive ISO and can burn it to disc
)

OUT="compilers/debs"
# shellcheck source=debian-apt.sh
. "$(dirname "$0")/debian-apt.sh"

command -v dpkg-scanpackages >/dev/null \
    || { echo "error: dpkg-scanpackages not found. Run: sudo apt install dpkg-dev" >&2; exit 1; }
[[ -e "$OUT" ]] && { echo "error: $OUT already exists. Move it away first." >&2; exit 1; }

apt_private_setup deb
trap apt_private_cleanup EXIT

mkdir -p "$OUT/partial"     # apt needs a 'partial' folder while downloading
echo "==> Downloading ${PACKAGES[*]} and all their dependencies"
apt-get -y "${APT_OPTS[@]}" -o Dir::Cache::archives="$PWD/$OUT" \
    install --download-only "${PACKAGES[@]}"
rm -rf "$OUT/partial" "$OUT/lock"

# The Packages index lets apt treat this folder as an offline package source.
# Plain text on purpose: readable without any tools.
echo "==> Writing the Packages index"
( cd "$OUT" && dpkg-scanpackages -m . 2>"$APT_DIR/scan.log" >Packages ) \
    || { cat "$APT_DIR/scan.log" >&2; echo "error: dpkg-scanpackages failed" >&2; exit 1; }
debs="$(ls "$OUT"/*.deb | wc -l)"
stanzas="$(grep -c '^Package:' "$OUT/Packages")"
[[ "$debs" -eq "$stanzas" ]] \
    || { echo "error: $debs .debs but $stanzas entries in the Packages index" >&2; exit 1; }

{
    echo "Compiler packages for the data archive"
    echo "Downloaded: $(date -u +%Y-%m-%d), release $RELEASE, from $MIRROR (+ security), $(dpkg --print-architecture)"
    echo "Requested:  ${PACKAGES[*]}"
    echo "Files:      $debs .deb, $(du -sh "$OUT" | cut -f1)"
    echo
    ( cd "$OUT" && ls -1 ./*.deb | sed 's|^\./|  |' )
} >"compilers/CONTENTS.txt"

echo
head -5 compilers/CONTENTS.txt
echo
echo "Done. Packages are in $OUT, list in compilers/CONTENTS.txt"
