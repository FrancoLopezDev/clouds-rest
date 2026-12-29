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

The disc is a Blu-ray disc, so it needs a Blu-ray drive. A DVD or CD drive
cannot read it. An external USB Blu-ray drive works, and nothing needs to be
installed: the disc opens like a USB stick. The copies on USB drives need no
special drive.

WHICH COMPUTER? Most of the programs here need Linux. Any PC that normally
runs Windows will do, if you start it from a Tails USB stick: nothing on the
PC is changed. Some older Macs with an Intel processor work too. Macs with
an Apple chip (M1, M2 and later), tablets and phones do NOT run Tails: borrow
a PC. One with 8 GB of memory or more is best.

THE TAILS STICK. Section 9 says whether there is a ready-made one. An old
version is fine. If you have none, or it no longer works, make a new one. Only
this needs the internet: on any computer, go to https://tails.net and follow
the instructions there. You need an empty USB stick of 8 GB or more.

To start it: switch the PC off, plug the stick in, switch the PC on, and
right away press the key for its boot menu again and again. It is often F12,
F10, F9 or Esc. Then choose the USB stick. On an Intel Mac, hold down Option
(Alt) instead.

The commands below are typed into a terminal (on Tails: Apps > Utilities >
Console). You don't have to type the long ones: open this file next to the
terminal, select a command, copy it (Ctrl+C), and paste it into the terminal
(Ctrl+Shift+V, or right-click and Paste). Press Enter after each line. Lines
starting with # are explanations, not commands.


------------------------------------------------------------------------------
 2. WHAT IS ON HERE
------------------------------------------------------------------------------

  README.txt          this file
  SHA256SUMS.txt      fingerprints of every file, to detect damage and
                      tampering (section 3)
  SHA256SUMS-copy.txt a spare copy of that list
  repair/             repair data: can rebuild damaged files (section 3)

  vault/
    vault.tar.age     THE PRIVATE DATA (encrypted with "age")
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
                        plus xorriso (makes new discs)
    go/                 Go compiler 1.27.4 (for rebuilding age)
    CONTENTS.txt        list of the packages

  docs/specs/         written specifications of the file formats and the
                      cryptography (for section 8)
  docs/clouds-rest/   how to make a NEW archive (section 9). You do NOT need
                      it to open this one.

  scripts/            programs that check and rebuild this archive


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
     archive is at ~/archive. Open the disc/drive once in the Files app, and
     find where it appeared (on Tails: /media/amnesia/<name>). The disc is
     called DATA_ARCHIVE. If you use a USB drive, type its name instead:

       mkdir ~/archive
       cp -r /media/amnesia/DATA_ARCHIVE/. ~/archive/
       cd ~/archive

     The copy takes a few minutes and prints nothing until it is done.

     If it prints "Input/output error" for some files, the disc has spots that
     cannot be read. All other files were copied. If you have another copy of
     the archive, use that one. If not, copy each file that it named again,
     like this. Only the bad spots are left blank, and 3.4 can then repair
     them. Put the file's name in the first line, without /media/... in front:

       F="compilers/go/example.tar.gz"
       D=/media/amnesia/DATA_ARCHIVE
       dd if="$D/$F" of="$F" bs=2048 iflag=fullblock conv=noerror,sync
       truncate -s "$(stat -c %s "$D/$F")" "$F"

     It prints an error for every bad spot. That is normal, but can be slow.

3.2  Compare the archive with the FINGERPRINT on a paper note (64 letters and
     digits). First check the DATE on the note: it must be the same as
     "Archive version" at the top of this file. A note with a different date
     belongs to a different version of the archive and will never match -
     find a note with this date (or a disc whose version matches the note).

     If you can reach the other share holders (or the owner, who keeps a
     note too), compare at least TWO notes: same date, same fingerprint.
     One note is enough to go on, but two agreeing notes rule out a single
     altered note.

     Type the fingerprint in place of <FINGERPRINT>, as one long word (without
     the gaps, if the note shows it in groups). Keep the two spaces after it:

       echo "<FINGERPRINT>  SHA256SUMS.txt" | sha256sum -c

     It must print exactly:   SHA256SUMS.txt: OK

     If it says "no properly formatted checksum lines found", a character is
     missing, there is one too many, or there are not exactly two spaces.

     If it says FAILED, first suspect a typing mistake: one wrong character
     is enough. Show the real fingerprint and compare it with the note in
     groups of 4 characters:

       sha256sum SHA256SUMS.txt

     If it truly differs, or SHA256SUMS.txt is missing, try the spare copy of
     the list:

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
     Any other line is a problem: "FAILED" names a damaged file, "FAILED open
     or read" a missing or unreadable one, and "improperly formatted" means
     that the list itself is damaged. Then check that nothing was ADDED (now
     that the list is proven genuine, so is this script):

       bash scripts/checksums.sh verify .

     It must say "ALL OK: ... nothing missing, nothing added." Then it adds
     "BUT: the list itself was NOT checked". That is normal here: you have
     already checked the list, in 3.2.
     (sha256sum is part of every Linux. On macOS use shasum -a 256 instead.
      Never use bin/busybox for these checks: it is one of the files being
      checked. If this computer has no sha256sum, use another computer.)

     Does it list only NEW files with names like "System Volume Information",
     ".Trash-1000", ".Spotlight-V100", ".fseventsd" or "._something"? Another
     computer left those on a USB drive. They do no harm: delete them from
     ~/archive, and check again.

     Once both say ALL OK, you can eject the disc and put it away. From here
     on, everything uses the copy in ~/archive. (If the disc is "busy", run
     cd ~ and try again. Leave the Tails USB stick in.)

3.4  If anything FAILED: try another copy first (there are several, see
     section 9). If every copy is damaged, repair - but ONLY after 3.2 said
     OK (the repair files are checked by the list, so a damaged or altered
     repair file shows up in 3.3 as FAILED; never use one that did):

     First delete every .par2 file that 3.3 named as FAILED (par2 works
     with the remaining ones). Then:

       cd ~/archive
       chmod +x bin/par2
       bin/par2 repair -B "$PWD" repair/*.par2

     par2 can rebuild damaged or missing files, up to about 10% of the
     archive in total. It can take several minutes. The repaired,
     good file gets the original name. The damaged one is kept as <name>.1:
     delete those. Then run both checks of 3.3 again; both must say ALL OK.
     (Only the .par2 files that you deleted yourself may still be reported as
     missing.) If bin/par2 itself is damaged, take par2 from another copy
     (after that copy passes 3.2).

     If it says "Repair is not possible", there is too much damage to repair
     everything. The private data has its own, much stronger repair data, so
     repair just that:

       bin/par2 repair vault/*.par2
       grep ' ./vault/vault.tar.age$' SHA256SUMS.txt | sha256sum -c

     It must print:   ./vault/vault.tar.age: OK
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
       echo 'export PATH=~/tools:$PATH' >> ~/.bashrc
       export PATH=~/tools:$PATH

     Check:
       age --version              (should print v1.4.0)
       ssss-combine -v            (prints the ssss version)

     The last two lines let the computer find these programs, in this window
     and in new ones. Copy only the programs named above, never "everything
     in bin/": a file added by someone else would then run in place of a
     normal command.

4.3  Problems:
       "Permission denied"   -> run:  chmod +x ~/tools/*
       "Exec format error"   -> wrong kind of computer (4.1), or the file
                                is damaged (section 3)
       "command not found"   -> run:  export PATH=~/tools:$PATH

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

First compare the DATES on your three notes. They must all be the same, and
the same as "Archive version" at the top of this file. Shares from different
versions do not work together.

After the label and the number, a share contains only the digits 0 to 9 and
the letters a to f. So it is never the letter O (it is a zero), and never the
letter l (it is a one).

Do all of this offline, as described in section 1.

Now check that you can type each share correctly. Run this command. It
asks for a share: type it from the note, starting with the label, without
spaces, and press Enter:

    read -rp "Type the share, then press Enter: " s; printf '%s' "$s" | sha256sum | cut -c1-8

It answers with 8 characters. They must be the same as the CHECK code on
that note. If not, there is a typing mistake: try again. Do this once for
each of your three shares. (No CHECK code on the note? Skip this step.)

With the tools set up (section 4), run:

    ssss-combine -t 3

It shows:

    Enter 3 shares separated by newlines:
    Share [1/3]:

Type each share exactly (including the label, number and dashes at the
front) and press Enter after each one. Any 3 different shares work, in any
order. It then prints:

    Resulting secret: <the passphrase>

The passphrase is <<FILL IN: number>> ordinary words. If you see something
else, nothing is lost. Find the message here, and run the command again:

  "illegal length" or "different security levels"
       -> a character is missing, or there is one too many. If every CHECK
          code is right, the notes are from different versions: compare the
          dates
  "invalid syntax" or "invalid share"
       -> a wrong character, or the label, number or a dash is missing
  "shares inconsistent"
       -> the same share was entered twice
  gibberish, or "binary data detected, use -x mode instead"
       -> one character is wrong, or the notes are from different versions.
          Do NOT use -x: it only shows the same gibberish in another way

Write the passphrase down on paper, NOT in a file. Then continue with
section 6, and destroy that paper (shred or burn it) when you are finished.

If shares are also stamped on steel, those are a backup of the SHARES, not
of the passphrase: use them in the same way.


------------------------------------------------------------------------------
 6. DECRYPT THE VAULT
------------------------------------------------------------------------------

6.1  Decrypt and unpack it:

       mkdir -p ~/vault && cd ~/vault
       age -d -o vault.tar ~/archive/vault/vault.tar.age
            (it asks for the passphrase: type it exactly, spaces included.
             Nothing shows while you type. No message means it worked.)
       tar -xf vault.tar

     If it says "incorrect passphrase", check spelling, spaces and capital
     letters. The passphrase is lowercase words separated by single
     spaces. Then run the "age" line again.

     Closed the window, or not sure where you were? Start again from the first
     line of 6.1. That does no harm.

6.2  To see the files, open the Files app, then Home, then the folder "vault".
     It contains:
       <<FILL IN: for example GPG keys, passwords, ID scans>>
     Start with INDEX.txt inside it: it explains every file. If there is also
     a SHA256SUMS.txt, it is only for checking that the files are undamaged:
       sha256sum -c --quiet SHA256SUMS.txt && echo "ALL OK"

6.3  Clean up when finished. On Tails without Persistent Storage, shutting
     down erases vault.tar, the unpacked folder and everything typed. So
     before you shut down, copy the files you need, and ONLY those, to a USB
     drive. That drive is not protected: keep it locked away, and destroy it
     when you no longer need it. Don't copy the whole vault, and never save
     the passphrase. Destroy the paper with the passphrase.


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
     Type these in ONE terminal window (the A= lines only last for it):

       # 1. A copy apt is allowed to read. apt reads files as a restricted
       #    user that cannot open your home folder ("Permission denied").
       sudo mkdir -p /tmp/compilers
       sudo cp -r ~/archive/compilers/debs /tmp/compilers/
       sudo chmod -R a+rX /tmp/compilers

       # 2. Tell apt to use ONLY that folder, not the internet, and to prefer
       #    its packages even if this system has newer ones.
       mkdir -p /tmp/empty-apt-conf.d
       echo "deb [trusted=yes] file:/tmp/compilers/debs ./" > /tmp/archive.list
       printf 'Package: *\nPin: origin ""\nPin-Priority: 1001\n' > /tmp/archive.pref
       A="-o Dir::Etc::sourcelist=/tmp/archive.list -o Dir::Etc::sourceparts=- -o Acquire::Languages=none"
       A="$A -o Dir::Etc::preferences=/tmp/archive.pref -o Dir::Etc::preferencesparts=/tmp/empty-apt-conf.d"
       sudo apt-get $A update

       # 3. Skip Tails' "Additional Software" helper (called "Debian
       #    Packages" since Tails 7.19), which would otherwise
       #    crash ("KeyError ... asp-pre-apt") because it looks the packages
       #    up in Tails' normal, online package lists.
       echo 'Dir::Etc::parts "/tmp/empty-apt-conf.d";' > /tmp/offline-apt.conf
       sudo APT_CONFIG=/tmp/offline-apt.conf apt-get $A install --allow-downgrades build-essential libgmp-dev

       gcc --version              (should print 14.2.0)

     On a newer Tails, apt may say that packages "will be DOWNGRADED". Answer
     y. That is what makes the archived compilers fit, and a restart undoes
     it. For the same reason, do this on Tails, NOT on your everyday computer,
     where the older packages would stay.

     To make new discs, install xorriso the same way:
       sudo APT_CONFIG=/tmp/offline-apt.conf apt-get $A install --allow-downgrades xorriso

     "trusted=yes" (spell it exactly) is fine here ONLY because section 3.2
     matched the paper fingerprint, which proves these are the original
     files. Never use it on a copy that did not pass 3.2. Without it apt
     complains the folder "does not have a Release file".

     If something goes wrong, the message tells you which step was missed:
       "Could not open file ... Packages - open (13: Permission denied)"
            -> step 1 (apt cannot read your home folder; use the /tmp copy)
       "... does not have a Release file"
            -> "trusted=yes" missing or misspelled in /tmp/archive.list
       "Err ... Translation-en ... File not found"
            -> harmless (no translations offline); -o Acquire::Languages=none
               hides it
       "you have held broken packages"
            -> the A= lines of step 2, or --allow-downgrades, were left out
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
       sudo APT_CONFIG=/tmp/offline-apt.conf apt-get $A install --allow-downgrades linux-libc-dev
     and run it again.

     By hand, step by step. Work in a scratch folder:

       mkdir -p ~/build && cd ~/build

     ssss:
       dpkg-source -x ~/archive/source/ssss/ssss_*.dsc
       cd ssss-*/
       make ssss-split LDFLAGS=-static
       ./ssss-split -v            (should print Version: 0.5)
       cp ssss-split ~/tools/ssss-split
       cp ssss-split ~/tools/ssss-combine
       cd ~/build

     paperkey:
       dpkg-source -x ~/archive/source/paperkey/paperkey_*.dsc
       cd paperkey-*/
       ./configure LDFLAGS=-static && make
       ./paperkey --version
       cp paperkey ~/tools/
       cd ~/build

     par2:
       dpkg-source -x ~/archive/source/par2/par2cmdline_*.dsc
       cd par2cmdline-*/
       ./configure LDFLAGS=-static && make
       ./par2 --version
       cp par2 ~/tools/
       cd ~/build

     Expected, harmless messages: dpkg-source "cannot verify inline
     signature"; par2 "warning: ... memset" and "Using 'dlopen' in
     statically linked applications".

     No dpkg-source? It only unpacks the source and applies Debian's fixes.
     By hand (ssss shown; same idea for the others):
       cd ~/build
       tar -xzf ~/archive/source/ssss/ssss_*.orig.tar.gz
       tar -xJf ~/archive/source/ssss/ssss_*.debian.tar.xz -C ssss-*/
       cd ssss-*/
       for p in $(cat debian/patches/series); do patch -p1 < debian/patches/$p; done
     Then go on with the "make" line for that tool, above.
     (ssss MUST have Debian's fixes applied, or it will not compile.)

7.3  Rebuild age with the Go compiler (any 64-bit Linux PC; no admin
     password needed):

       mkdir -p ~/gotool
       tar -xzf ~/archive/compilers/go/go1.27.4.linux-amd64.tar.gz -C ~/gotool
       export PATH=~/gotool/go/bin:$PATH
       mkdir -p ~/build && cd ~/build
       tar -xzf ~/archive/age/age-v1.4.0-source.tar.gz
       cd age
       export GOTOOLCHAIN=local GOFLAGS=-mod=vendor GOPROXY=off CGO_ENABLED=0
       go build -trimpath -o bin/ ./cmd/...
       bin/age --version
       cp bin/age bin/age-keygen ~/tools/

     The last line replaces the ready-made age with the one you just built.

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
     For gnupg itself, use  ./configure --disable-doc  (without it, the build
     stops, because the program that makes its manual is not in here).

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

FROM SHARES TO THE PASSPHRASE. If you have the shares but not the passphrase,
you also need what the program "ssss" does. It is Shamir's Secret Sharing with
two additions, so a textbook version gives gibberish. "Bits" below are counted
from 0, the lowest. ^ is exclusive or (XOR).

  1. A share is LABEL-X-Y. X is a small number, Y a long hexadecimal one. The
     passphrase has n = (length of Y) / 2 characters, and all numbers have
     8 * n bits.
  2. Calculate in the finite field GF(2^(8n)). Adding and subtracting are both
     XOR. Multiplying is multiplying polynomials over GF(2), then taking the
     remainder of the division by the field polynomial. That one has the bits
     8n, a, b, c and 0 set. a, b and c are the three numbers at position
     3 * (n - 1), counted from 0, in the table "irred_coeff" in ssss.c
     (source/ssss/, in the file ending in .orig.tar.gz).
  3. First addition: replace every Y with  Y ^ (X * X * X), multiplied in the
     field. (In general X to the power t, where t shares are needed. Here t
     is 3.)
  4. Now the textbook part: find the polynomial of degree 2 that goes through
     the three points (X, Y), and take its value at 0. With Lagrange, that is
     the sum of  Yi * product of (Xj / (Xj ^ Xi))  over the other two j. Call
     the result S.
  5. Second addition: S is scrambled (only if n is 8 or more). Put it into an
     array V of bytes. Cut S into pieces of 16 bits, the LOWEST piece first,
     and write each piece with its high byte first. If n is odd, the last
     piece is a single byte: write only that byte. V now has n bytes.
  6. For i = 40 * n - 2, then i - 2, and so on down to 0: take the 8 bytes of V
     from position i, where positions are counted modulo n (so they wrap
     around). Make two 32-bit numbers A and B of them, 4 bytes each, high byte
     first. Unscramble them as in step 7, and write them back to the same
     places, A first and then B.
  7. Unscrambling A and B, everything modulo 2^32. Start with
     sum = C6EF3720 (hexadecimal). Repeat 32 times:
        B = B - ((((A << 4) ^ (A >> 5)) + A) ^ sum)
        sum = sum - 9E3779B9 (hexadecimal)
        A = A - ((((B << 4) ^ (B >> 5)) + B) ^ sum)
  8. Undo step 5: turn V back into a number, lowest 16 bits first. Written as
     n bytes, highest first, that number is the passphrase in ASCII.

The original program is the reference: ssss.c is about 600 lines long. To test
your version, use 3 shares and the matching passphrase that you made up with
ssss-split, if any computer still runs it.

After decrypting you have a plain, uncompressed tar file, in the POSIX "pax"
format (docs/specs/pax.html), an extension of the older "ustar". (The .gz
files elsewhere on here use gzip, RFC 1952, with DEFLATE, RFC 1951.)

Copies of these specifications are in docs/specs/ (RFCs as plain text,
FIPS standards as PDF), along with the OpenPGP (RFC 9580, RFC 4880) and
par2 specifications.


------------------------------------------------------------------------------
 9. COPIES AND MAINTENANCE  (for the owner)
------------------------------------------------------------------------------

Copies (3-2-1 rule):  <<FILL IN: where they are, or "listed on paper only">>
Ready-made Tails stick: <<FILL IN: where it is, or "none, see section 1">>
Spare Blu-ray drive:  <<FILL IN: where it is, or "none">>
Key shares:           5 shares, any 3 recover. Holders listed on paper only.
                      Each share note: the share, its CHECK code, the
                      archive FINGERPRINT and version date (sections 3.2, 5).

Refresh schedule:
  - Every year:     run section 3 on one copy; do a test decrypt on an
                    offline machine
  - Every 3 years:  rewrite USB drives (flash slowly loses data unpowered)
  - Every 5-10 yrs: make a new archive (below), retire the oldest copies

Making a new archive, new discs or a new vault: follow the guide on this
disc, from beginning to end:

    docs/clouds-rest/docs/how-to-make-an-archive.md

What this archive was made from:
  source/, compilers/   Debian's official archive, checked with Debian's
                        signing key (scripts/download-*.sh)
  bin/                  built from source/ with the compilers in
                        compilers/debs (scripts/build-static.sh). Always
                        refresh both together: the programs contain their own
                        copy of the C library.
  age/                  https://github.com/FiloSottile/age/releases, v1.4.0
  compilers/go/         https://go.dev/dl, Go 1.27.4

Any change to the archive means new repair data, new checksums, and a new
fingerprint on every note. A new passphrase means a new vault and new shares:
then destroy every old disc, share and note.

==============================================================================
