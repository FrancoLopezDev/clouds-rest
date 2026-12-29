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
#         Asks first if there is a list already. Only replace it if YOU changed
#         the files on purpose, never while checking an archive you received.
#         Refuses to run if the folder contains symlinks or other non-regular
#         files (they could point anywhere).
#
# verify  reports, and fails on, any of:
#   FINGERPRINT MISMATCH  the fingerprint you typed is not that of SHA256SUMS.txt
#   FAILED      a file changed (damaged or edited) since 'create'
#   MISSING     a file was deleted or moved
#   UNREADABLE  the file is there, but the computer cannot read it (bad disc)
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
EXPECT="$(printf '%s' "${@:3}" | tr -d '[:space:]')"   # may be typed in groups, with gaps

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
    if [[ -e "$LIST" || -e "$COPY" ]]; then
        echo "There is already a list of checksums in $(pwd)" >&2
        echo "Replacing it accepts every file as it is now, damaged or altered ones" >&2
        echo "too, and makes a new fingerprint. If you are checking an archive that" >&2
        echo "you received, answer no." >&2
        printf 'Replace the list? (yes/no) ' >&2
        answer=""
        read -r answer || true
        [[ "$answer" == yes ]] || die "nothing was changed"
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
    if [[ ! -f "$LIST" ]]; then
        echo "error: there is no $LIST in $(pwd)" >&2
        echo "Is this the right folder? If so, the list was lost or removed." >&2
        if [[ -f "$COPY" ]]; then
            echo "There is a spare: $COPY. Compare it with the paper" >&2
            echo "fingerprint before you use it (README.txt, section 3.2)." >&2
        else
            echo "Get it from another copy of the archive (README.txt, section 3.2)." >&2
        fi
        echo "Do NOT make a new list: it would accept damaged or altered files." >&2
        exit 1
    fi
    problems=0
    actual="$(sha256sum "$LIST" | cut -d' ' -f1)"

    # 0. The list itself: is it the one written on paper?
    if [[ -n "$EXPECT" ]]; then
        if [[ "${EXPECT,,}" != "$actual" ]]; then
            echo "FINGERPRINT MISMATCH"
            echo "  you typed:  $(sed 's/..../& /g; s/ $//' <<<"${EXPECT,,}")"
            echo "  this copy:  $(sed 's/..../& /g; s/ $//' <<<"$actual")"
            echo "First check your typing: compare the two lines, group by group."
            echo "One wrong character is enough. Also check that the date on the note"
            echo "is the same as \"Archive version\" in README.txt."
            echo "If they really differ, this copy was damaged or altered: do not run"
            echo "anything from it. Try another copy."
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
    while IFS= read -r f; do
        if [[ -e "$f" ]]; then echo "UNREADABLE  $f"; else echo "MISSING     $f"; fi
    done < <(grep ': FAILED open or read$' "$out" | sed 's/: FAILED open or read$//')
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
