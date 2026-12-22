==============================================================================
                      CLOUDS REST DATA ARCHIVE - README
==============================================================================

  Archive version : <<FILL IN: date, YYYY-MM-DD>>   (newest disc/drive wins)
  Built on        : Debian 13 (trixie), amd64
  Tested with     : <<FILL IN: Tails version and date of your test>>

This file is plain text on purpose. Read it with any text viewer.
Every copy of this archive is identical, file for file. Which copy this is,
and what it is stored on, is written on its label, not in here.


------------------------------------------------------------------------------
 0. IF YOU FOUND THIS
------------------------------------------------------------------------------

This is a personal backup. The private part (vault/) is encrypted and is
useless without a key that is NOT stored here. Everything else is ordinary
free software and documentation.

If you found this by accident, please return it:
  <<FILL IN: contact details, or "please leave it where you found it">>


------------------------------------------------------------------------------
 1. WHO SHOULD READ WHAT
------------------------------------------------------------------------------

  The owner, with the passphrase -> sections 3, 4, 6
  Family / trustees with shares  -> sections 3, 4, 5, 6
  The programs won't run         -> section 7
  Nothing at all works           -> section 8

You will need: a computer that can read this disc/drive, and patience.
You do NOT need the internet. Nothing here has to touch the internet, and
for the private data it SHOULD NOT. Use a computer with Wi-Fi off and no
network cable plugged in. Tails (https://tails.net) is ideal: start it
from its own USB stick or disc, and it leaves nothing behind. When Tails
starts, do NOT connect to a network and do NOT unlock Persistent Storage
(if it offers): then everything is erased when you shut down.

Only have a Windows PC? It works too, but not from inside Windows: most of
the programs here need Linux. Start the PC from a Tails USB stick instead.

The commands below are typed into a terminal (on Tails: Apps > Utilities >
Console). Type them exactly. Lines starting with # are explanations, not
commands.


------------------------------------------------------------------------------
 2. WHAT IS ON HERE
------------------------------------------------------------------------------

  README.txt          this file
  SHA256SUMS.txt      fingerprints of every file, to detect damage and
                      tampering (section 3)
  SHA256SUMS-copy.txt a spare copy of that list
  recovery.par2       repair data: can rebuild damaged files (section 3)
  recovery.vol*.par2

  vault/
    vault.tar.gz.age  THE PRIVATE DATA (encrypted with "age")
    vault*.par2       extra repair data, for the private data alone

  bin/                READY-TO-RUN PROGRAMS for most PCs (Linux, 64-bit
                      "amd64"/"x86_64"). Nothing to install. All built from
                      source/ by scripts/build-static.sh (section 9).
    ssss-combine        rebuilds the passphrase from shares (section 5)
    ssss-split          splits a secret into shares (same program, 2 names)
    par2                checks and repairs damaged files (section 3)
    paperkey            restores GPG secret keys from paper
    busybox             one program with ~300 basic Unix commands, for
                        computers where even those are missing

  age/                THE ENCRYPTION PROGRAM, version 1.4.0, from its author
    age-v1.4.0-linux-amd64.tar.gz   most PCs
    age-v1.4.0-linux-arm64.tar.gz   64-bit ARM (newer Raspberry Pi, ARM laptops)
    age-v1.4.0-linux-arm.tar.gz     32-bit ARM (older Raspberry Pi)
    age-v1.4.0-darwin-amd64.tar.gz  Intel Mac
    age-v1.4.0-darwin-arm64.tar.gz  Apple Silicon Mac (M1 and later)
    age-v1.4.0-windows-amd64.zip    Windows PC. Only decrypts, if you already
                                    have the passphrase: combining the shares
                                    (section 5) needs Linux, such as Tails
    age-v1.4.0-source.tar.gz        source code, all dependencies included
    *.proof, SIGSUM.md              proofs that these are the author's files

  source/             SOURCE CODE of every tool, as Debian 13 source packages
                      (the author's code + Debian's fixes), one folder per
                      tool. VERSIONS.txt lists them.

  compilers/          WHAT YOU NEED TO REBUILD THE TOOLS (section 7)
    debs/               C compiler (gcc), make, etc. as Debian 13 packages,
                        plus xorriso (builds the archive ISO, section 9)
    go/                 Go compiler 1.27.4 (for rebuilding age)
    CONTENTS.txt        list of the packages

  docs/specs/         written specifications of the file formats and the
                      cryptography (for section 8)

  scripts/            how this archive was made (section 9)


------------------------------------------------------------------------------
 3. COPY TO THE COMPUTER, CHECK FOR DAMAGE OR TAMPERING (and repair)
------------------------------------------------------------------------------

DO THIS BEFORE RUNNING ANYTHING FROM THE ARCHIVE. Damage happens by accident;
tampering means someone deliberately changed a copy (for example, replaced a
program with one that steals the passphrase). The paper note kept with each
share is what tells them apart: it holds a FINGERPRINT of this archive that
nobody could change along with the archive.

3.1  Copy the whole archive into your home folder first. A disc is read-only
     (repairs need a writable copy), and the rest of this file assumes the
     archive is at ~/archive. Find where the disc/drive appeared (on Tails:
     /media/amnesia/<name>), then:

       mkdir ~/archive
       cp -r /media/amnesia/DATA_ARCHIVE/. ~/archive/
       cd ~/archive

3.2  Compare the archive with the FINGERPRINT on a paper note (64 letters and
     digits). First check the DATE on the note: it must be the same as
     "Archive version" at the top of this file. A note with a different date
     belongs to a different version of the archive and will never match -
     find a note with this date (or a disc whose version matches the note).

     If you can reach the other share holders (or the owner, who keeps a
     note too), compare at least TWO notes: same date, same fingerprint.
     One note is enough to go on, but two agreeing notes rule out a single
     altered note.

     Type the fingerprint in place of <FINGERPRINT>, keeping the two spaces:

       echo "<FINGERPRINT>  SHA256SUMS.txt" | sha256sum -c

     It must print exactly:   SHA256SUMS.txt: OK

     If it says FAILED, first suspect a typing mistake: one wrong character
     is enough. Show the real fingerprint and compare it with the note in
     groups of 4 characters:

       sha256sum SHA256SUMS.txt

     If it truly differs, try the spare copy of the list:

       echo "<FINGERPRINT>  SHA256SUMS-copy.txt" | sha256sum -c

     If that says OK, use it:  cp SHA256SUMS-copy.txt SHA256SUMS.txt
     If ANOTHER copy of the archive (same version) has a list that matches,
     you may copy that SHA256SUMS.txt into this one: all copies are
     identical, and 3.3 will then show which files here are damaged.
     If nothing matches: STOP. This copy was damaged or altered. Do not run
     any program from it. Try another copy.

3.3  Check every file:

       sha256sum -c --quiet --strict SHA256SUMS.txt && echo "ALL OK"

     It must print only:   ALL OK
     Any other line is a problem: "FAILED" names a damaged file, and a
     "WARNING" means the list itself is damaged. Then check that nothing was
     ADDED (now that the list is proven genuine, so is this script):

       bash scripts/checksums.sh verify .

     It must end with "ALL OK: ... nothing missing, nothing added."
     (sha256sum is part of every Linux. On macOS use shasum -a 256 instead.
      Never use bin/busybox for these checks: it is one of the files being
      checked. If this computer has no sha256sum, use another computer.)

3.4  If anything FAILED: try another copy first (there are several, see
     section 9). If every copy is damaged, repair - but ONLY after 3.2 said
     OK (the repair files are checked by the list, so a damaged or altered
     repair file shows up in 3.3 as FAILED; never use one that did):

     First delete every .par2 file that 3.3 named as FAILED (par2 works
     with the remaining ones). Then:

       chmod +x bin/par2
       bin/par2 verify recovery.par2
       bin/par2 repair recovery.par2

     par2 can rebuild damaged or missing files as long as the damage is
     smaller than the repair data (about 10% of the archive). It keeps each
     damaged original as <name>.1 - delete those. Then run both checks of
     3.3 again; both must say ALL OK. If bin/par2 itself is damaged, take
     par2 from another copy (after that copy passes 3.2).

     If it says "Repair is not possible", there is too much damage to repair
     everything. The private data has its own, much stronger repair data, so
     repair just that:

       bin/par2 repair vault/vault.par2
       grep ' ./vault/vault.tar.gz.age$' SHA256SUMS.txt | sha256sum -c

     It must print:   ./vault/vault.tar.gz.age: OK
     The private data is then safe. Take the programs from another copy, or
     use the ones here that 3.3 did not name.


------------------------------------------------------------------------------
 4. GET THE TOOLS RUNNING
------------------------------------------------------------------------------

4.1  Which kind of computer is this? Run:   uname -m

       x86_64             -> "amd64": everything in bin/ works. Use 4.2.
       aarch64 or arm64   -> ARM: age has a ready-made version (arm64), but
                             ssss/par2/paperkey must be compiled (section 7).
       armv7l             -> older ARM: same, using age's "arm" version.

4.2  Set up the ready-made programs (no installation, no admin password):

       mkdir -p ~/tools
       cd ~/archive/bin
       cp ssss-split ssss-combine par2 paperkey busybox ~/tools/
       cd ~
       tar -xzf ~/archive/age/age-v1.4.0-linux-amd64.tar.gz -C /tmp
       cp /tmp/age/age /tmp/age/age-keygen ~/tools/
       chmod +x ~/tools/*
       export PATH=~/tools:$PATH

     Check:
       age --version              (should print v1.4.0)
       ssss-combine -v            (prints the ssss version)

     The "export PATH" line only lasts for this terminal window. In a new
     window, run it again. Copy only the programs named above, never
     "everything in bin/": a file added by someone else would then run in
     place of a normal command.

4.3  Problems:
       "Permission denied"   -> run:  chmod +x ~/tools/*
       "Exec format error"   -> wrong kind of computer (4.1), or the file
                                is damaged (section 3)
       "command not found"   -> run the export PATH line again

     Still not working? Go to section 7.

4.4  GnuPG (gpg) is not in bin/: it is already part of Tails and almost every
     Linux. Its source code is in source/gnupg/ (section 7.4).


------------------------------------------------------------------------------
 5. REBUILD THE PASSPHRASE FROM SHARES  (family / trustees)
------------------------------------------------------------------------------

The passphrase was split into 5 "shares" with Shamir's Secret Sharing.
ANY 3 shares rebuild it. 2 or fewer reveal nothing at all. Each share is
a line that looks like:

    vault-3-6c1f0e2a9b...   (a label, a number, then letters/digits)

The shares are held by:
  <<FILL IN: who can help find them, or "see the owner's paper notes">>
Each share comes on a note that also shows: a short CHECK code for that
share, the archive FINGERPRINT (section 3.2), and the archive version date.

Do all of this offline, as described in section 1.

Before using a share, check you copied it correctly. Run this, paste or
type the share, press Enter:

    read -r s; printf '%s' "$s" | sha256sum | cut -c1-8

The 8 characters it prints must match the CHECK code on that share's note.
(Typing the share at "read" keeps it out of the terminal's history.)

With the tools set up (section 4), run:

    ssss-combine -t 3

It shows:

    Enter 3 shares separated by newlines:
    Share [1/3]:

Type or paste each share exactly (including the number and dash at the
front) and press Enter after each one. Any 3 different shares work, in any
order. It then prints:

    Resulting secret: <the passphrase>

The passphrase is <<FILL IN: number>> ordinary words. If instead you get
gibberish or "WARNING: binary data detected", a share was mistyped or the
same share was entered twice. ssss does NOT detect this for you. Check each
share character by character and try again.

Write the passphrase down on paper, NOT in a file. Then continue with
section 6, and destroy that paper (shred or burn it) when you are finished.

If the shares were made in hex mode (the note on each share says so), use
"ssss-combine -t 3 -x" instead.
If shares are also stamped on steel, those are a backup of the SHARES, not
of the passphrase: use them in the same way.


------------------------------------------------------------------------------
 6. DECRYPT THE VAULT
------------------------------------------------------------------------------

6.1  Decrypt and unpack it:

       mkdir ~/vault && cd ~/vault
       age -d -o vault.tar.gz ~/archive/vault/vault.tar.gz.age
            (it asks for the passphrase: type it exactly, spaces included)
       tar -xzf vault.tar.gz

     If it says "incorrect passphrase", check spelling, spaces and capital
     letters. The passphrase is lowercase words separated by single
     spaces.

6.2  What you get: a folder with
       <<FILL IN: for example GPG keys, passwords, ID scans>>
     Start with INDEX.txt inside it: it explains every file.

6.3  Clean up when finished. On Tails without Persistent Storage, shutting
     down erases vault.tar.gz, the unpacked folder and everything typed.
     Never save the passphrase or the decrypted files to Persistent Storage,
     a USB drive or an online computer. Destroy the paper with the
     passphrase. Copy out only the specific items you need, onto media you
     will keep as safe as the shares.


------------------------------------------------------------------------------
 7. IF THE READY-MADE PROGRAMS DON'T RUN: REBUILD THEM
------------------------------------------------------------------------------

Everything needed to rebuild the tools is here: their source code
(source/) and the compilers (compilers/). The compiler packages in
compilers/debs/ install on Debian 13 and systems built on it, such as
Tails 7. On other systems, see 7.4.

(What these steps were tested with is at the top of this file.)

7.1  Install the compilers (Debian 13 / Tails 7). Needs an administration
     password: on Tails, set one on the Welcome Screen when starting up.
     Type these in ONE terminal window (the A= line only lasts for it):

       # 1. A copy apt is allowed to read. apt reads files as a restricted
       #    user that cannot open your home folder ("Permission denied").
       sudo mkdir -p /tmp/compilers
       sudo cp -r ~/archive/compilers/debs /tmp/compilers/
       sudo chmod -R a+rX /tmp/compilers

       # 2. Tell apt to use ONLY that folder, not the internet.
       echo "deb [trusted=yes] file:/tmp/compilers/debs ./" > /tmp/archive.list
       A="-o Dir::Etc::sourcelist=/tmp/archive.list -o Dir::Etc::sourceparts=- -o Acquire::Languages=none"
       sudo apt-get $A update

       # 3. Skip Tails' "Additional Software" helper, which would otherwise
       #    crash ("KeyError ... asp-pre-apt") because it looks the packages
       #    up in Tails' normal, online package lists.
       mkdir -p /tmp/empty-apt-conf.d
       echo 'Dir::Etc::parts "/tmp/empty-apt-conf.d";' > /tmp/offline-apt.conf
       sudo APT_CONFIG=/tmp/offline-apt.conf apt-get $A install build-essential libgmp-dev

       gcc --version              (should print 14.2.0)

     To build a new archive ISO (section 9), install xorriso the same way:
       sudo APT_CONFIG=/tmp/offline-apt.conf apt-get $A install xorriso

     "trusted=yes" (spell it exactly) is fine here ONLY because section 3.2
     matched the paper fingerprint, which proves these are the original
     files. Never use it on a copy that did not pass 3.2. Without it apt
     complains the folder "does not have a Release file". On an ordinary
     Debian 13 computer, step 3 can be a plain:  sudo apt-get $A install ...

     If something goes wrong, the message tells you which step was missed:
       "Could not open file ... Packages - open (13: Permission denied)"
            -> step 1 (apt cannot read your home folder; use the /tmp copy)
       "... does not have a Release file"
            -> "trusted=yes" missing or misspelled in /tmp/archive.list
       "Err ... Translation-en ... File not found"
            -> harmless (no translations offline); -o Acquire::Languages=none
               hides it
       "KeyError ... asp-pre-apt" then "Failure running script"
            -> step 3 skipped (Tails' Additional Software helper crashed)

7.2  Rebuild ssss, paperkey and par2.

     The quick way (also rebuilds busybox, and tests everything):
       cd ~/archive && bash scripts/build-static.sh ~/tools-new
     It writes into ~/tools-new (only if every tool builds and passes its
     test) and changes nothing else. Then:
       cp ~/tools-new/* ~/tools/
     It first checks that the installed compilers are exactly those in
     compilers/debs (installed by 7.1), and stops if not. If it names a
     package, install that one from the archive, in the same terminal
     window as 7.1, for example:
       sudo APT_CONFIG=/tmp/offline-apt.conf apt-get $A install linux-libc-dev
     and run it again.

     By hand, step by step. Work in a scratch folder:

       mkdir -p ~/build && cd ~/build

     ssss:
       dpkg-source -x ~/archive/source/ssss/ssss_*.dsc
       cd ssss-*/
       make ssss-split LDFLAGS=-static
       cp ssss-split ~/tools/ssss-split
       cp ssss-split ~/tools/ssss-combine
       cd ~/build

     paperkey:
       dpkg-source -x ~/archive/source/paperkey/paperkey_*.dsc
       cd paperkey-*/
       ./configure LDFLAGS=-static && make
       cp paperkey ~/tools/
       cd ~/build

     par2:
       dpkg-source -x ~/archive/source/par2/par2cmdline_*.dsc
       cd par2cmdline-*/
       ./configure LDFLAGS=-static && make
       cp par2 ~/tools/
       cd ~/build

     Expected, harmless messages: dpkg-source "cannot verify inline
     signature"; par2 "warning: ... memset" and "Using 'dlopen' in
     statically linked applications".

     No dpkg-source? It only unpacks the source and applies Debian's fixes.
     By hand (ssss shown; same idea for the others):
       tar -xzf ~/archive/source/ssss/ssss_*.orig.tar.gz
       tar -xJf ~/archive/source/ssss/ssss_*.debian.tar.xz -C ssss-*/
       cd ssss-*/
       for p in $(cat debian/patches/series); do patch -p1 < debian/patches/$p; done
     (ssss MUST have Debian's fixes applied, or it will not compile.)

7.3  Rebuild age with the Go compiler (any 64-bit Linux PC; no admin
     password needed):

       mkdir -p ~/gotool
       tar -xzf ~/archive/compilers/go/go1.27.4.linux-amd64.tar.gz -C ~/gotool
       export PATH=~/gotool/go/bin:$PATH
       cd ~/build
       tar -xzf ~/archive/age/age-v1.4.0-source.tar.gz
       cd age
       export GOTOOLCHAIN=local GOFLAGS=-mod=vendor GOPROXY=off CGO_ENABLED=0
       go build -trimpath -o bin/ ./cmd/...
       bin/age --version
       cp bin/age bin/age-keygen ~/tools/

     The "export GOTOOLCHAIN=local GOPROXY=off" line is REQUIRED offline.
     Without it, Go tries to download things from the internet and fails
     ("dial tcp ... no such host").

     Go can also build age for other kinds of computer, e.g. for 64-bit
     ARM:  GOARCH=arm64 go build -trimpath -o bin-arm64/ ./cmd/...

7.4  On a system that is NOT Debian 13 / Tails 7, or a different kind of
     computer: use that system's own C compiler (gcc or clang) and the
     source in source/. Each tool's folder holds the author's original code
     (*.orig.tar.*), Debian's fixes (*.debian.tar.*), and an index (*.dsc).
     The steps in 7.2 work the same way. build-static.sh also works if the
     system has gcc, make, dpkg-source and a static GMP library; start it
     as  ALLOW_TOOLCHAIN_MISMATCH=1 bash scripts/build-static.sh ~/tools-new
     (the programs are still static and tested, just built with a
     different compiler than the archived ones).

     ssss needs the GMP library (source/gmp/). GnuPG needs, in this order:
     libgpg-error, then libgcrypt20, libassuan, libksba, npth, and zlib,
     then gnupg itself. For each:  ./configure && make && make install

7.5  Checking age's files against the author's proofs (optional, needs a
     program called sigsum-verify): see age/SIGSUM.md. Section 3.2 proves
     the files have not changed since this archive was made; the Sigsum
     proofs show they are what the author of age published.


------------------------------------------------------------------------------
 8. LAST RESORT: WRITE YOUR OWN DECRYPTOR
------------------------------------------------------------------------------

If no program here can run on any computer you have, the vault can still be
opened. "age" is a small, fully documented format built from standard
cryptography:

  age format           docs/specs/age.md (start here; online at
                       https://age-encryption.org/v1)
  scrypt               RFC 7914   (turns the passphrase into a key)
  HKDF-SHA-256         RFC 5869   (derives sub-keys)
  ChaCha20-Poly1305    RFC 8439   (the actual encryption)

These four are all you need (plus PBKDF2, RFC 8018, HMAC, RFC 2104,
SHA-256, FIPS 180-4, and Base64, RFC 4648, which they build on). The vault
uses a passphrase, so you can skip everything the age format says about
key files (X25519 and post-quantum keys). A capable programmer can implement
it in a few hundred lines. age's source code (age/, section 7.3) is a
complete working example, and includes test files.

After decrypting you have a gzip-compressed tar file: gzip is RFC 1952
(its compression, DEFLATE, is RFC 1951), and tar is the POSIX "pax"
format (docs/specs/pax.html), an extension of the older "ustar".

Copies of these specifications are in docs/specs/ (RFCs as plain text,
FIPS standards as PDF), along with the OpenPGP (RFC 9580, RFC 4880) and
par2 specifications.


------------------------------------------------------------------------------
 9. COPIES AND MAINTENANCE  (for the owner)
------------------------------------------------------------------------------

Copies (3-2-1 rule):  <<FILL IN: where they are, or "listed on paper only">>
Spare Blu-ray drive:  <<FILL IN: where it is, or "none">>
Key shares:           5 shares, any 3 recover. Holders listed on paper only.
                      Each share note: the share, its CHECK code, the
                      archive FINGERPRINT and version date (sections 3.2, 5).

Refresh schedule:
  - Every year:     run section 3 on one copy; do a test decrypt on an
                    offline machine
  - Every 3 years:  rewrite USB drives (flash slowly loses data unpowered)
  - Every 5-10 yrs: rebuild the tools on a current OS (below), burn new
                    discs, retire the oldest copies
  - When rebuilding: update "Archive version" at the top of this file

How this archive was made (on an internet-connected Debian 13 machine,
WITHOUT the vault; the vault is added offline):
  1. scripts/download-sources.sh     Debian source packages -> source/
  2. scripts/download-compilers.sh   compiler packages -> compilers/debs/
     (both use their own private apt setup that trusts only Debian's
     official archive and its signing key)
  3. scripts/build-static.sh         static binaries -> bin-new/
     (checks the installed compilers are exactly those in compilers/debs,
     builds paperkey, ssss, par2 and busybox from source/, checks each is
     a static program, tests each; then: rm -rf bin && mv bin-new bin)
     The same steps by hand are in section 7.2.
  4. Downloaded by hand and verified:
       age v1.4.0 from https://github.com/FiloSottile/age/releases
         (SHA-256 against the release page; Sigsum proofs per SIGSUM.md)
       Go 1.27.4 from https://go.dev/dl (SHA-256 against the page)
  (The checksums and repair files are made last, offline: see below.)

Keep compilers/ and bin/ in step: when rebuilding, run steps 2 and 3 in
the same sitting. The binaries contain their own copy of the C library, so
they must be built with exactly the compiler packages that are archived;
build-static.sh refuses to build if they differ.

Then, offline, after vault/ and README.txt are final (search this file for
"<<": nothing should be left to fill in), in this order:
    rm -f SHA256SUMS.txt SHA256SUMS-copy.txt recovery*.par2 vault/*.par2
    bin/par2 create -r100 vault/vault.par2 vault/vault.tar.gz.age
    (repair data for the vault alone: 100%, enough to rebuild all of it)
    bin/par2 create -r10 -R recovery.par2 .
    (-R = everything, recursively; 10% repair data. Takes a few minutes.)
    bash scripts/checksums.sh create
    (lists every file, repair files included, and prints the FINGERPRINT.
     Write the fingerprint and date on every share note, and on one note
     you keep yourself, apart from the archive copies. Any later change
     to the archive means a new fingerprint and new notes.)
    cd ~
    xorriso -as mkisofs -R -J -V DATA_ARCHIVE -o ~/archive.iso ~/archive
    (Not from inside the archive, or the image ends up in it. -R keeps Linux
     file permissions, -J makes it readable on Windows. xorriso comes from
     compilers/debs, section 7.1.)
Burn archive.iso to disc with Brasero ("Burn Image", included in Tails) or:
    xorriso -as cdrecord -v dev=/dev/sr0 ~/archive.iso
M-Disc BD-R needs a burner that supports M-Disc.
Check the ISO and every burned disc with section 3 before storing it.

The shares for a NEW vault: create them offline on Tails (with bin/ssss-split,
or with ssss rebuilt there from source/, section 7.2), and test them against
the vault before handing them out - see the vault procedure (docs/vault.md in
the Clouds Rest project). In short: copy each share onto its paper or steel,
type them all back from those copies, combine two different groups of three
that together use all five, and decrypt the real vault file from the final
disc with the result. Only then destroy the plaintext and the passphrase
paper, and hand out the shares. Write every password that items inside the
vault need (such as GPG key passphrases) in the vault's INDEX.txt.

==============================================================================
