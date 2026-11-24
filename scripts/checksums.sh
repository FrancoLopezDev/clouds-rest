#!/usr/bin/env bash
#
# checksums.sh - record or check a SHA-256 fingerprint of every file in a folder.
#
# Usage (run inside the folder to protect, or give the folder as 2nd argument):
#   ./checksums.sh create [FOLDER]                write SHA256SUMS.txt (+ a copy)
#   ./checksums.sh verify [FOLDER] [FINGERPRINT]  check everything against it
#
# create  lists EVERY file (par2 repair files included) in SHA256SUMS.txt,
#         writes an identical SHA256SUMS-copy.txt, and prints the FINGERPRINT:
#         the SHA-256 of SHA256SUMS.txt. Write that fingerprint on paper and
#         keep it away from the archive. It is the one thing an attacker who
#         alters a copy of the archive cannot also change.
#         Refuses to run if the folder contains symlinks or other non-regular
#         files (they could point anywhere).
#
# verify  reports, and fails on, any of:
#   FINGERPRINT MISMATCH  SHA256SUMS.txt is not the one you wrote on paper
#   FAILED      a file changed (damaged or edited) since 'create'
#   MISSING     a file was deleted or moved
#   NEW         a file was added (whatever its name)
#   NOT A FILE  a symlink or other non-regular file appeared
#   MALFORMED   a line of SHA256SUMS.txt is damaged or edited
#   COPY DIFFERS / COPY MISSING  the spare copy of the list is altered or gone
# and prints "ALL OK" only if there is nothing to report. Without FINGERPRINT,
# "ALL OK" only means the files match the list - not that the list is genuine.
#
# The list is plain text and can also be checked without this script:
#   sha256sum -c --quiet --strict SHA256SUMS.txt && echo "ALL OK"

set -euo pipefail
export LC_ALL=C          # fixed message language, so the checks below work

LIST="SHA256SUMS.txt"
COPY="SHA256SUMS-copy.txt"
MODE="${1:-}"
DIR="${2:-.}"
EXPECT="${3:-}"

die() { echo "error: $*" >&2; exit 1; }

cd "$DIR" || die "no such folder: $DIR"

# Every regular file, as ./relative/path, sorted, one per line - except the
# two lists at the top of the folder. Nothing else is ever skipped.
all_files() {
    find . -type f ! -path "./$LIST" ! -path "./$COPY" -print | sort
}

# Anything that is not a regular file or a folder (symlinks, devices, ...).
odd_files() {
    find . ! -type f ! -type d -print | sort
}

case "$MODE" in
create)
    odd="$(odd_files)"
    [[ -z "$odd" ]] || die "not regular files (remove them first):
$odd"
    if find . \( -name $'*\n*' -o -name '*\\*' \) -print -quit | grep -q .; then
        die "a file name contains a line break or a backslash; rename it first"
    fi
    tmp="$(mktemp ./.checksums.tmp.XXXXXX)"
    trap 'rm -f "$tmp"' EXIT
    find . -type f ! -path "./$LIST" ! -path "./$COPY" ! -path "./$(basename "$tmp")" -print0 \
        | sort -z | xargs -0 sha256sum >"$tmp"
    mv "$tmp" "$LIST"            # replaced only once the new list is complete
    trap - EXIT
    cp "$LIST" "$COPY"
    echo "Recorded $(wc -l <"$LIST") files in $(pwd)/$LIST (and $COPY)"
    echo
    echo "FINGERPRINT (write this on paper, with the date):"
    echo "  $(sha256sum "$LIST" | cut -d' ' -f1)"
    ;;

verify)
    [[ -f "$LIST" ]] || die "no $LIST here. Run: $0 create"
    problems=0
    actual="$(sha256sum "$LIST" | cut -d' ' -f1)"

    # 0. The list itself: is it the one written on paper?
    if [[ -n "$EXPECT" ]]; then
        if [[ "${EXPECT,,}" != "$actual" ]]; then
            echo "FINGERPRINT MISMATCH: $LIST is not the list your paper note describes."
            echo "  expected $EXPECT"
            echo "  actual   $actual"
            echo "Do not trust or run anything in this folder. Try another copy."
            exit 1
        fi
        echo "Fingerprint matches the paper note."
    fi
    if [[ ! -f "$COPY" ]]; then
        echo "COPY MISSING  $COPY (the spare copy of the list) is gone"
        problems=1
    elif ! cmp -s "$LIST" "$COPY"; then
        echo "COPY DIFFERS  $LIST and $COPY are not identical"
        problems=1
    fi

    # 1. Symlinks and other non-regular files: never expected.
    odd="$(odd_files)"
    if [[ -n "$odd" ]]; then
        sed 's/^/NOT A FILE  /' <<<"$odd"
        problems=1
    fi

    # 2. Changed, missing, malformed: sha256sum does the real check.
    out="$(mktemp)"
    if ! sha256sum -c --quiet --strict "$LIST" >"$out" 2>&1; then
        problems=1
    fi
    grep ': FAILED$' "$out" | sed 's/: FAILED$//; s/^/FAILED      /' || true
    grep ': FAILED open or read$' "$out" | sed 's/: FAILED open or read$//; s/^/MISSING     /' || true
    grep -i 'improperly formatted' "$out" | sed 's/^.*: /MALFORMED   /' || true
    rm -f "$out"

    # 3. New files: in the folder but not in the list (any name, any depth).
    listed="$(sed -E 's/^\\?[0-9a-f]{64}  //' "$LIST" | sort)"
    new="$(comm -13 <(printf '%s\n' "$listed") <(all_files) || true)"
    if [[ -n "$new" ]]; then
        sed 's/^/NEW         /' <<<"$new"
        problems=1
    fi

    if [[ $problems -eq 0 ]]; then
        echo "ALL OK: $(wc -l <"$LIST") files match, nothing missing, nothing added."
        if [[ -z "$EXPECT" ]]; then
            echo "BUT: the list itself was NOT checked. Anyone who altered this copy"
            echo "could have rewritten the list too. Compare its fingerprint with a"
            echo "paper note:  $actual"
        fi
    else
        echo
        echo "PROBLEMS FOUND (see above). Do not rely on this copy until resolved."
        exit 1
    fi
    ;;

*)
    echo "Usage: $0 create [FOLDER]  |  $0 verify [FOLDER] [FINGERPRINT]" >&2
    exit 1
    ;;
esac
