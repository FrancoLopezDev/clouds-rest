#!/usr/bin/env bash
#
# build-static.sh - build the archive's static binaries from the Debian source
# packages in source/, test them, and put them in a NEW folder.
#
# Usage (from the archive's top folder):
#     scripts/build-static.sh [OUTDIR]          (default OUTDIR: ./bin-new)
#
# Needs a C compiler and GMP, installed once:
#     sudo apt install build-essential libgmp-dev
# (on Tails: install them from compilers/debs, README section 7.1)
#
# What it does:
#   0. if compilers/debs/ exists: checks the installed compiler and C library
#      versions are exactly the archived ones (the binaries contain their own
#      copy of the C library); stops if not
#   then for paperkey, ssss, par2 and busybox:
#   1. unpacks the source package from source/ (dpkg-source -x: checks the
#      files against the .dsc and applies Debian's patches)
#   2. compiles it with static linking, and strips it (smaller, same program)
#   3. checks the result is positively a static executable (fails closed)
#   4. tests it (paperkey: key -> paper -> key; ssss: split/combine, and two
#      splits must differ; par2: repairs a damaged file; busybox: sha256sum)
#   5. only if ALL tools succeed, moves the results into OUTDIR (so a failure
#      never leaves a partial OUTDIR)
#
# It does NOT: use sudo, download anything, install anything, or touch any
# folder except OUTDIR and a temporary build folder (deleted at the end).
# Every command is printed before it runs (lines starting with "+").
#
# Afterwards: replace bin/ with OUTDIR yourself. Make the checksums only when
# the whole archive is final (the guide, step 8). (A rebuild never
# matches the old bin/ byte for byte - busybox, for one, records its build
# time - so the tests above are the check, not a comparison.)

set -euo pipefail

OUT="${1:-./bin-new}"

die()  { echo "error: $*" >&2; exit 1; }
step() { echo; echo "==> $*"; }
run()  { echo "+ $*"; "$@"; }
runlog() {     # $1 = log file; prints the command, sends its output to the log
    local log="$1"; shift
    echo "+ $*    (output in $(basename "$log"))"
    "$@" >"$log" 2>&1
}

# --- Checks before building anything ------------------------------------------

[[ -d source ]] || die "no source/ folder here. Run this from the archive's top folder."

for cmd in gcc g++ make dpkg-source strip readelf; do
    command -v "$cmd" >/dev/null || die "missing: $cmd (install build-essential first)"
done
[[ -f "$(gcc -print-file-name=libgmp.a)" ]] \
    || die "static GMP library not found (install libgmp-dev first)"

[[ -e "$OUT" ]] && die "$OUT already exists. Move it away or choose another folder."
case "$OUT" in /*) FINAL="$OUT" ;; *) FINAL="$PWD/$OUT" ;; esac
[[ -d "$(dirname "$FINAL")" && -w "$(dirname "$FINAL")" ]] \
    || die "cannot write to $(dirname "$FINAL"). Does that folder exist?"

# The binaries contain their own copy of the C library, so they must be built
# with exactly the compiler packages archived in compilers/debs/. Compare the
# installed versions of the packages that end up inside the binaries.
if [[ -d compilers/debs ]]; then
    mismatch=""
    for deb in compilers/debs/*.deb; do
        pkg="$(dpkg-deb -f "$deb" Package)"
        case "$pkg" in
            libc6|libc6-dev|libgmp10|libgmp-dev|linux-libc-dev|libstdc++-*-dev|libgcc-*-dev|libgomp1|gcc-[0-9]*|g++-[0-9]*|cpp-[0-9]*|binutils*) ;;
            *) continue ;;
        esac
        want="$(dpkg-deb -f "$deb" Version)"
        have="$(dpkg-query -W -f='${Version}' "$pkg" 2>/dev/null || true)"
        [[ "$have" == "$want" ]] || mismatch+="    $pkg: installed ${have:-not installed}, archived $want"$'\n'
    done
    if [[ -n "$mismatch" && "${ALLOW_TOOLCHAIN_MISMATCH:-}" != 1 ]]; then
        echo "error: the installed compiler packages differ from those in compilers/debs/:" >&2
        printf '%s' "$mismatch" >&2
        echo "Refresh both together (scripts/download-compilers.sh, then this script)," >&2
        echo "or install the archived ones. To build anyway: ALLOW_TOOLCHAIN_MISMATCH=1" >&2
        exit 1
    fi
    [[ -z "$mismatch" ]] && echo "Toolchain matches compilers/debs/."
fi

SRC="$(cd source && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
OUT="$WORK/out"                 # everything is built here, and moved to FINAL
mkdir "$OUT"                    # only if every tool succeeds: no partial output
JOBS="$(nproc 2>/dev/null || echo 2)"

# Unpack a tool's source package into $WORK/<tool>, print that folder.
unpack() {      # $1 = folder in source/
    local dsc dscs
    dscs=("$SRC/$1"/*.dsc)
    [[ ${#dscs[@]} -eq 1 && -f "${dscs[0]}" ]] || die "expected exactly one .dsc in source/$1"
    dsc="${dscs[0]}"
    echo "+ dpkg-source -x $(basename "$dsc")" >&2
    ( cd "$WORK" && dpkg-source -x "$dsc" "$WORK/$1" >"$WORK/$1.unpack.log" 2>&1 ) \
        || { cat "$WORK/$1.unpack.log" >&2; die "could not unpack source/$1"; }
    echo "$WORK/$1"
}

# Fail unless $1 is a statically linked program.
# Fails closed: anything readelf cannot read, or that is not positively a
# static executable, is rejected.
check_static() {
    local f="$1" n hdr prog dyn
    n="$(basename "$f")"
    hdr="$(readelf -h "$f" 2>&1)"  || die "$n: not a valid program (readelf -h failed)"
    grep -qE '^ +Type: +EXEC ' <<<"$hdr" \
        || die "$n: not a static executable ($(grep -E '^ +Type:' <<<"$hdr" | sed 's/^ *//'))"
    prog="$(readelf -lW "$f" 2>&1)" || die "$n: readelf -l failed"
    if grep -qE 'program interpreter|^ +INTERP ' <<<"$prog"; then
        die "$n: uses a program interpreter (dynamically linked)"
    fi
    dyn="$(readelf -dW "$f" 2>&1)"  || die "$n: readelf -d failed"
    if grep -q '(NEEDED)' <<<"$dyn"; then
        die "$n: needs shared libraries (dynamically linked)"
    fi
    echo "    $n: statically linked (executable, no interpreter, no shared libraries)"
}

# --- paperkey ------------------------------------------------------------------
step "paperkey"
D="$(unpack paperkey)"
cd "$D"
runlog "$WORK/paperkey.configure.log" ./configure LDFLAGS=-static \
    || { tail -20 "$WORK/paperkey.configure.log"; die "paperkey: configure failed"; }
runlog "$WORK/paperkey.make.log" make -j"$JOBS" \
    || { tail -20 "$WORK/paperkey.make.log"; die "paperkey: make failed"; }
run strip paperkey
check_static paperkey
v="$(./paperkey --version 2>&1 || true)"; echo "    ${v%%$'\n'*}"     # (no pipe into head: see busybox below)
cp paperkey "$OUT/"
if command -v gpg >/dev/null; then
    G="$(mktemp -d "$WORK/gnupg.XXXXXX")"
    GNUPGHOME="$G" gpg --batch --passphrase '' --quick-gen-key 'Build Test <test@example.invalid>' \
        ed25519 default never >/dev/null 2>&1 || die "paperkey test: could not create a test GPG key"
    GNUPGHOME="$G" gpg --batch --export-secret-keys >"$G/secret.gpg"
    GNUPGHOME="$G" gpg --batch --export >"$G/public.gpg"
    "$OUT/paperkey" --secret-key "$G/secret.gpg" --output "$G/paper.txt"
    "$OUT/paperkey" --pubring "$G/public.gpg" --secrets "$G/paper.txt" --output "$G/restored.gpg"
    GNUPGHOME="$G" gpgconf --kill gpg-agent 2>/dev/null || true
    cmp -s "$G/secret.gpg" "$G/restored.gpg" || die "paperkey test failed: restored key differs"
    echo "    test: GPG key -> paper -> restored key, identical: OK"
else
    echo "    test: skipped (gpg not available)"
fi

# --- ssss ------------------------------------------------------------------------
step "ssss  (needs Debian's patches, which dpkg-source applied)"
D="$(unpack ssss)"
cd "$D"
runlog "$WORK/ssss.make.log" make ssss-split LDFLAGS=-static \
    || { tail -20 "$WORK/ssss.make.log"; die "ssss: make failed"; }
run strip ssss-split
check_static ssss-split
cp ssss-split "$OUT/ssss-split"
cp ssss-split "$OUT/ssss-combine"     # same program; it acts on the name it is called by
result="$(echo "clouds rest test" | "$OUT/ssss-split" -t 3 -n 5 -q | sed -n '2,4p' | "$OUT/ssss-combine" -t 3 -q 2>&1)"
[[ "$result" == "clouds rest test" ]] || die "ssss test failed (got: $result)"
echo "    test: split into 5 shares, rebuilt from 3: OK"
# Splitting the same secret twice must give different shares; identical ones
# would mean ssss is not using fresh randomness. (Catches only gross faults.)
a="$(echo "clouds rest test" | "$OUT/ssss-split" -t 3 -n 5 -q)"
b="$(echo "clouds rest test" | "$OUT/ssss-split" -t 3 -n 5 -q)"
[[ -n "$a" && "$a" != "$b" ]] || die "ssss produced identical shares twice: its randomness is broken"
echo "    test: two splits of the same secret differ: OK"

# --- par2 ------------------------------------------------------------------------
step "par2  (a warning about 'dlopen' is expected and harmless)"
D="$(unpack par2)"
cd "$D"
runlog "$WORK/par2.configure.log" ./configure LDFLAGS=-static \
    || { tail -20 "$WORK/par2.configure.log"; die "par2: configure failed"; }
runlog "$WORK/par2.make.log" make -j"$JOBS" \
    || { tail -20 "$WORK/par2.make.log"; die "par2: make failed"; }
run strip par2
check_static par2
cp par2 "$OUT/"
T="$WORK/par2-test"; mkdir "$T"
head -c 300000 /dev/urandom >"$T/testfile.bin"     # normal name: par2 0.8.1 crashes on 1-letter names
cp "$T/testfile.bin" "$T/original.bin"
"$OUT/par2" create -q -r10 "$T/recovery.par2" "$T/testfile.bin" >/dev/null
printf 'DAMAGE' | dd of="$T/testfile.bin" bs=1 seek=1000 conv=notrunc 2>/dev/null
"$OUT/par2" repair -q "$T/recovery.par2" >/dev/null
cmp -s "$T/testfile.bin" "$T/original.bin" || die "par2 test failed: file not repaired"
echo "    test: damaged file repaired: OK"

# --- busybox ---------------------------------------------------------------------
step "busybox  (upstream default configuration, made static)"
D="$(unpack busybox)"
cd "$D"
runlog "$WORK/busybox.config.log" make defconfig || die "busybox: defconfig failed"
# Static, and without 'tc' (a network tool that no longer compiles against
# current Linux headers, and is irrelevant here).
run sed -i -e 's/^# CONFIG_STATIC is not set/CONFIG_STATIC=y/' \
           -e 's/^CONFIG_TC=y/# CONFIG_TC is not set/' .config
runlog "$WORK/busybox.config.log" make oldconfig </dev/null || die "busybox: oldconfig failed"
runlog "$WORK/busybox.make.log" make -j"$JOBS" busybox \
    || { tail -20 "$WORK/busybox.make.log"; die "busybox: make failed"; }
run strip busybox
check_static busybox
# Capture first, then print line 1. Piping into "head -1" would make busybox
# die of a broken pipe, which "set -o pipefail" treats as a failure.
v="$(./busybox 2>&1 || true)"; echo "    ${v%%$'\n'*}"
[[ "$(echo test | ./busybox sha256sum | cut -c1-8)" == "f2ca1bb6" ]] || die "busybox sha256sum test failed"
echo "    test: busybox sha256sum: OK"
cp busybox "$OUT/"

# --- Done ------------------------------------------------------------------------
chmod 755 "$OUT"/*
mv "$OUT" "$FINAL"
step "Done. Built into $FINAL:"
ls -l "$FINAL"
echo
if [[ "${FINAL##*/}" == bin-new ]]; then
    echo "Next, on a first build:   mv bin-new bin"
    echo "To replace an older bin/: rm -rf bin && mv bin-new bin"
    echo "Make the checksums only when the whole archive is final (step 8 of the guide)."
fi
