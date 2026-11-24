#!/usr/bin/env bash
#
# download-sources.sh - download the Debian source package for each tool in
# the archive, one folder per tool.
#
# Usage:   scripts/download-sources.sh [OUTDIR]        (default OUTDIR: ./source)
#
# Run on the Debian release your recovery Tails is built on (Tails 7 =
# Debian 13 "trixie"). No sudo needed. The machine's own apt sources are not
# used: see scripts/debian-apt.sh. You do not need to enable deb-src.
#
# Result:
#   source/
#     paperkey/        paperkey_*.dsc  paperkey_*.orig.tar.gz  (.asc)  paperkey_*.debian.tar.xz
#     ssss/  ...
#     VERSIONS.txt     which version of each tool was downloaded, and when
#
# apt checks every file against Debian's signed index while downloading,
# and refuses any file that does not match. Checksums for the whole archive
# are made separately, at the end, once everything is assembled.

set -euo pipefail

# The tools to download. Add or remove names here.
# (These are the program names; apt finds the matching source package,
# e.g. par2 comes from the source package "par2cmdline".)
TOOLS=(
    # --- The vault depends on these ---
    paperkey      # GPG secret key <-> paper
    ssss          # Shamir's Secret Sharing
    gmp           #   maths library ssss needs to compile
    par2          # repair data
    age           # Debian's age (older; the archive's main age is the
                  # author's release in age/). A cheap extra.

    # --- GnuPG (in Tails, but maybe not in a future OS) ---
    gnupg         # GPG keys stored in the vault
    libgpg-error  #   the libraries gnupg needs to compile
    libgcrypt20
    libassuan
    libksba
    npth
    zlib          #   compression, used by gnupg (and many others)

    # --- Basic tools the recovery steps use ---
    busybox       # the static last-ditch toolkit
    coreutils     # sha256sum, cp, ls...
    tar
    gzip
    xz-utils
    toybox        # busybox alternative (extra insurance)
    vim           # text editor

    # --- Archive building ---
    xorriso       # builds the archive ISO (source package: libisoburn)

    # --- A small C compiler ---
    tcc           # Tiny C Compiler: small, simple, can compile itself
)

OUT="${1:-./source}"
# shellcheck source=debian-apt.sh
. "$(dirname "$0")/debian-apt.sh"

[[ -e "$OUT" ]] && { echo "error: $OUT already exists. Move it away or choose another folder." >&2; exit 1; }

apt_private_setup deb-src
trap apt_private_cleanup EXIT

mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"     # full path, so it still works after cd

{
    echo "Debian source packages for the data archive"
    echo "Downloaded: $(date -u +%Y-%m-%d), release $RELEASE, from $MIRROR (+ security)"
    echo
    printf '%-14s %-14s %s\n' "TOOL" "SOURCE" "VERSION"
} >"$OUT/VERSIONS.txt"

for tool in "${TOOLS[@]}"; do
    echo "==> $tool"
    mkdir "$OUT/$tool"
    # --download-only: keep the original files, do not unpack them here.
    if ! ( cd "$OUT/$tool" && apt-get -q "${APT_OPTS[@]}" source --download-only "$tool" ); then
        echo "error: could not download the source for $tool" >&2
        exit 1
    fi
    dscs=("$OUT/$tool"/*.dsc)
    [[ ${#dscs[@]} -eq 1 && -f "${dscs[0]}" ]] || { echo "error: expected exactly one .dsc for $tool" >&2; exit 1; }
    src="$(awk '/^Source:/  {print $2; exit}' "${dscs[0]}")"
    ver="$(awk '/^Version:/ {print $2; exit}' "${dscs[0]}")"
    printf '%-14s %-14s %s\n' "$tool" "$src" "$ver" >>"$OUT/VERSIONS.txt"
done

echo
cat "$OUT/VERSIONS.txt"
echo
echo "Done. Files are in $OUT"
