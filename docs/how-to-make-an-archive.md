# How to make an archive

This guide takes you from an empty folder to a finished disc: your private
files, encrypted, together with everything needed to open them again without
the internet.

It is only for the person who MAKES the archive. Whoever opens it one day
needs only the README.txt on the disc.

How to read it:

- Indented lines are commands. Copy them into a terminal and press Enter.
  Run them one block at a time.
- Text after a # is a comment. It does nothing.
- "You should see" tells you whether it worked. If you see something else,
  stop there and find out why.


## Contents

- Before you start
- Step 1. Build the archive (online)
- Step 2. Copy it to a USB drive
- Step 3. Start Tails and copy the archive over
- Step 4. Test the tools
- Step 5. Put your files together
- Step 6. Choose a passphrase and encrypt
- Step 7. Split the passphrase into shares
- Step 8. Finish the archive
- Step 9. Burn the disc and check it
- Step 10. Recover it from scratch
- Step 11. Store the discs and hand out the notes
- Later: looking after it


## Before you start

### Do it twice

Go through steps 3 to 10 once with FAKE files, then again with your REAL
ones. The steps are the same both times. Only step 5 differs. The practice
run is where you find out what goes wrong, while nothing is at stake.

### What you need

- A computer with Debian 13 and internet access, for steps 1 and 2.
- A USB stick with Tails (https://tails.net), for everything after that, and
  a computer to start it on. 8 GB of memory or more is best, because Tails
  keeps everything in memory.
- An empty USB drive, to carry the archive from one to the other.
- A Blu-ray burner. For M-Discs, one that supports M-Disc.
- Optional: a second Blu-ray drive, to store with the discs. Fewer and fewer
  computers can read them.
- Blank discs: a cheap one for practice, M-Discs for the real thing.
- Paper and a pen. Five or more ordinary dice, for the passphrase.

### What you end up with

- Discs and USB drives, all identical, kept in different places.
- Five notes on paper, each with one "share" of the passphrase. Any three
  open the vault. One or two reveal nothing.
- One note for yourself, with the archive's fingerprint and date.

### Three words to know

- Passphrase: the words that open the vault. After you finish, they exist
  only as the five shares, unless you decide to keep a copy.
- CHECK code: 8 characters that tell you whether ONE SHARE was copied
  correctly. Different for every share.
- Fingerprint: 64 characters that tell you whether THE WHOLE DISC is genuine
  and undamaged. The same on every note. It is not secret.


## Step 1. Build the archive (online)

This happens on the Debian 13 computer. Your private files are not involved
yet, and they never touch this computer.

### 1.1 Update Debian

    sudo apt update && sudo apt full-upgrade
    sudo apt install git wget file gnupg build-essential libgmp-dev dpkg-dev

Don't skip this. Step 1.4 stops if your compilers are not the newest ones.

### 1.2 Make two folders

    git clone https://github.com/FrancoLopezDev/clouds-rest.git
    mkdir archive
    cd archive
    cp -r ../clouds-rest/scripts .
    chmod +x scripts/*.sh

"clouds-rest" is the kit. You copy things out of it, and never build in it.
"archive" is what you are making, and it ends up on the disc. Stay inside
"archive" for the rest of steps 1 and 2.

If the website no longer exists one day, take the folder docs/clouds-rest from
an older archive, and use it in place of the first line.

### 1.3 Download the source code and the compilers

    scripts/download-sources.sh
    scripts/download-compilers.sh

You should see: "Done." at the end of each.

### 1.4 Build the tools

    scripts/build-static.sh
    mv bin-new bin

You should see: "Toolchain matches compilers/debs/." at the start, and OK
after every test. If it reports a mismatch, repeat 1.1, move the compilers
folder out of the way, and run download-compilers.sh and the build again.

If you have built the tools here before, remove the old ones first, with
rm -rf bin bin-new

### 1.5 Download age, the encryption program

You need these 7 files, version 1.4.0:

- linux-amd64: most PCs, and Tails. The one you will normally use
- linux-arm64: newer Raspberry Pi, ARM laptops
- linux-arm: older Raspberry Pi
- darwin-amd64: Intel Macs
- darwin-arm64: Apple Silicon Macs (M1 and later)
- windows-amd64: Windows PCs
- source: the source code, to rebuild age

Each has a .proof file, and there is one SIGSUM.md. That makes 15 files:

    mkdir age
    cd age
    BASE=https://github.com/FiloSottile/age/releases/download/v1.4.0
    for f in linux-amd64.tar.gz linux-arm64.tar.gz linux-arm.tar.gz \
             darwin-amd64.tar.gz darwin-arm64.tar.gz windows-amd64.zip source.tar.gz; do
      wget "$BASE/age-v1.4.0-$f" "$BASE/age-v1.4.0-$f.proof"
    done
    wget https://raw.githubusercontent.com/FiloSottile/age/v1.4.0/SIGSUM.md
    ls | wc -l
    sha256sum *.tar.gz *.zip
    cd ..

You should see: 15, then seven long codes. Compare each code with the one
next to that file on the release page:
https://github.com/FiloSottile/age/releases/tag/v1.4.0
If one differs, delete that file and don't use it.

If you download by hand, don't take the files GitHub calls "Source code".
They can't be built offline.

### 1.6 Download Go, the compiler for age

You need one file. It can rebuild age for every kind of computer.

    mkdir compilers/go
    wget -P compilers/go https://go.dev/dl/go1.27.4.linux-amd64.tar.gz
    sha256sum compilers/go/*.tar.gz

Compare the code with the one on https://go.dev/dl/ (look under "Archived
versions" if it isn't near the top).

### 1.7 Recommended: check who made the age files

The codes in 1.5 come from the same page as the files. If someone broke into
that page, they could change both. The .proof files show that age's author
signed each file, and that the signature is in a public log.

    mkdir -p /tmp/gotool
    tar -xzf compilers/go/go1.27.4.linux-amd64.tar.gz -C /tmp/gotool
    GOBIN=/tmp/gotool/bin /tmp/gotool/go/bin/go install sigsum.org/sigsum-go/cmd/sigsum-verify@v0.13.1
    cd age
    grep '^ssh-ed25519' SIGSUM.md > /tmp/age-key.pub
    for f in *.tar.gz *.zip; do
      /tmp/gotool/bin/sigsum-verify -k /tmp/age-key.pub -P sigsum-generic-2025-1 "$f.proof" < "$f" && echo "OK  $f"
    done
    cd ..

You should see: seven lines starting with OK.

### 1.8 Download the specifications

These describe how everything works, in case no program here runs one day.
The word list for your passphrase is one of them.

    mkdir -p docs/specs
    cp ../clouds-rest/specs/SOURCES.txt docs/specs/
    wget -P docs/specs -i docs/specs/SOURCES.txt

Check that they are real documents:

    ls docs/specs | wc -l
    file docs/specs/*.txt docs/specs/*.md | grep HTML
    cut -f2 docs/specs/eff_large_wordlist.txt | sort -u | wc -l

You should see: 25, then nothing (HTML here would mean an error page), then
7776 (the number of words to choose from).

### 1.9 Add the README and a copy of this guide

    cp ../clouds-rest/template/README.txt .
    cp -r ../clouds-rest docs/
    rm -rf docs/clouds-rest/.git

The first line adds the README your family will follow. The others put this
whole project on the disc, without its history, so that you can make a new
archive one day even if the website is gone.

Now fill in the README:

    nano README.txt

To find the places to fill in, press Ctrl+W, type <<FILL and press Enter.
Alt+W jumps to the next one. Replace everything from << to >>. Leave these
three for step 8:

- Archive version
- Tested with
- The number of words in the passphrase

Ctrl+O and Enter save, Ctrl+X leaves. This shows what is left:

    grep -n '<<FILL' README.txt

### 1.10 Check that nothing is missing

    ls
    ls bin compilers docs

You should see: README.txt age bin compilers docs scripts source. Inside bin:
busybox paperkey par2 ssss-combine ssss-split. Inside compilers: CONTENTS.txt
debs go. Inside docs: clouds-rest specs.


## Step 2. Copy it to a USB drive

### 2.1 Empty the drive

This ERASES the drive. Open the Disks app and choose your USB drive on the
left. Check its name and size: it must not be your Tails stick, or your
computer's own disk.

- In the menu at the top right, choose Format Disk, then "Compatible with all
  systems and devices (MBR / DOS)".
- Click the + under the empty space. Use the whole size, name it TRANSFER,
  and choose FAT.

Unplug it and plug it back in.

### 2.2 Copy

You should still be in the "archive" folder. If you opened a new terminal, go
back there first. The first command makes a temporary list of checksums, so
that you can check on Tails that everything arrived. Ignore the fingerprint
it prints. You will make the real one in step 8. If it asks whether to replace
a list, you have done this step before: answer yes.

    bash scripts/checksums.sh create
    cp -r ../archive /media/$USER/TRANSFER/
    ls /media/$USER/TRANSFER/archive

You should see: the same files as in 1.10, plus two SHA256SUMS files. The
copy takes a few minutes and prints nothing.

Eject the drive in the Files app before you unplug it.


## Step 3. Start Tails and copy the archive over

### 3.1 Start Tails

Update your Tails stick first, if it isn't the newest version. Then start it
again, and on the Welcome Screen:

- Under Additional Settings, set an administration password.
- Don't unlock Persistent Storage.
- Don't connect to a network, from here to the end.

Everything on Tails is erased when you shut it down. So do steps 3 to 9 in
one sitting. Plug the laptop into the wall.

### 3.2 Copy the archive

Plug in the TRANSFER drive and open it once in the Files app. Then:

    mkdir ~/archive
    cp -r /media/amnesia/TRANSFER/archive/. ~/archive/
    cd ~/archive
    bash scripts/checksums.sh verify .

You should see: "ALL OK". It also says that the list itself was not checked.
That is fine here. If a file is FAILED or MISSING, copy it again.

You can now unplug the TRANSFER drive. Never unplug the Tails stick.

### 3.3 Open this guide on Tails

You are offline now, so open the copy you brought along, in the Files app:

    archive/docs/clouds-rest/docs/how-to-make-an-archive.md


## Step 4. Test the tools

### 4.1 Set up the ready-made tools

    chmod +x ~/archive/bin/* ~/archive/scripts/*.sh
    mkdir -p ~/tools
    cd ~/archive/bin
    cp ssss-split ssss-combine par2 paperkey busybox ~/tools/
    tar -xzf ~/archive/age/age-v1.4.0-linux-amd64.tar.gz -C /tmp
    cp /tmp/age/age /tmp/age/age-keygen ~/tools/
    echo 'export PATH=~/tools:$PATH' >> ~/.bashrc
    export PATH=~/tools:$PATH
    age --version
    ssss-combine -v

You should see: v1.4.0, then a few lines ending in "Version: 0.5".

If a new terminal window ever says "command not found", run the line that
starts with "export PATH" again.

### 4.2 Install the compilers and the disc program

You need the compilers for step 4.3, and xorriso to make the disc. They are in
your archive already, so this works offline.

Use ONE terminal window for all of step 4.2: the lines that start with A= only
work in the window where you typed them. sudo asks for the administration
password that you set when Tails started.

First, make a copy that the installer is allowed to read:

    sudo mkdir -p /tmp/compilers
    sudo cp -r ~/archive/compilers/debs /tmp/compilers/
    sudo chmod -R a+rX /tmp/compilers

Then tell it to use only that copy, and not the internet:

    mkdir -p /tmp/empty-apt-conf.d
    echo "deb [trusted=yes] file:/tmp/compilers/debs ./" > /tmp/archive.list
    printf 'Package: *\nPin: origin ""\nPin-Priority: 1001\n' > /tmp/archive.pref
    echo 'Dir::Etc::parts "/tmp/empty-apt-conf.d";' > /tmp/offline-apt.conf
    A="-o Dir::Etc::sourcelist=/tmp/archive.list -o Dir::Etc::sourceparts=- -o Acquire::Languages=none"
    A="$A -o Dir::Etc::preferences=/tmp/archive.pref -o Dir::Etc::preferencesparts=/tmp/empty-apt-conf.d"
    sudo apt-get $A update

Now install everything:

    sudo APT_CONFIG=/tmp/offline-apt.conf apt-get $A install --allow-downgrades build-essential libgmp-dev xorriso

Answer y when it asks whether to continue, even if it says that packages will
be DOWNGRADED. A restart undoes it.

    gcc --version
    xorriso -version

You should see: 14.2.0 for gcc, and a version number such as 1.5.6 for
xorriso. If something goes wrong, section 7.1 of ~/archive/README.txt lists
the error messages. It has the same commands, for your family.

### 4.3 The first time: rebuild everything

This proves that the tools can be rebuilt from the disc, offline. You can skip
it the second time, if nothing in the archive has changed.

    cd ~/archive
    bash scripts/build-static.sh ~/tools-new

You should see: "Toolchain matches compilers/debs/." at the start, OK after
every test, and "Done." at the end.

Now age:

    mkdir -p ~/gotool ~/build
    tar -xzf ~/archive/compilers/go/go1.27.4.linux-amd64.tar.gz -C ~/gotool
    tar -xzf ~/archive/age/age-v1.4.0-source.tar.gz -C ~/build
    cd ~/build/age
    export GOTOOLCHAIN=local GOFLAGS=-mod=vendor GOPROXY=off CGO_ENABLED=0
    ~/gotool/go/bin/go build -trimpath -o bin/ ./cmd/...
    bin/age --version

You should see: a version line, and no errors.

This was only a test. Keep using the ready-made tools from 4.1, because those
are the ones your family will use. To free some memory, remove the test:

    cd ~
    rm -rf ~/tools-new ~/gotool ~/build


## Step 5. Put your files together

Everything you want to protect goes into one folder, called "contents". These
commands make it, with a few folders to start from and a blank INDEX.txt:

    mkdir -p ~/vault/contents
    cd ~/vault/contents
    mkdir passwords identity legal financial digital
    cp ~/archive/docs/clouds-rest/template/INDEX.txt .

The folders are only a suggestion. Add, rename or remove them as you like.

Only what is inside "contents" gets encrypted. The rest of ~/vault is working
space: later steps put temporary files there, and none of them go on the disc.
Don't confuse it with ~/archive/vault, which holds the encrypted file that does.

Now do 5A or 5B, and then 5.1 and 5.2.

### 5A. Practice: fake files

    mkdir gpg
    export GNUPGHOME="$(mktemp -d)"
    gpg --batch --passphrase 'test-key-pass' --quick-gen-key 'Test Person <test@example.invalid>' ed25519 default never
    gpg --armor --batch --pinentry-mode loopback --passphrase 'test-key-pass' --export-secret-keys > gpg/secret-key.asc
    gpg --armor --export > gpg/public-key.asc
    unset GNUPGHOME
    printf 'title,username,password\nExample,testuser,NotARealPassword1\n' > passwords/passwords.csv
    cp ~/archive/docs/specs/NIST.FIPS.180-4.pdf identity/fake-passport.pdf
    find . -type f

You should see: five files, INDEX.txt among them.

### 5B. For real: your own files

Bring them on a separate USB drive, and copy them into ~/vault/contents.
That drive now holds your secrets with no protection. Deleting files from a
USB drive does not really erase them, so keep it as safe as the files
themselves, or destroy it when you are done.

- Keep it small. Tails holds everything in memory, and the next steps need
  room for about ten copies of your files. To see how much is free, run
  df -h ~ and look under "Avail". Stay below a tenth of that.
- Use formats that will still open in 50 years: plain text, CSV, PDF, JPEG,
  PNG. For a password manager, add a plain CSV export.

Easy to forget:

- Backup codes for two-factor logins, especially for your main email
- The PIN of your phone and the password of your computer
- A list of your banks, loans, insurance and pensions, with contacts
- Where the paper originals are: will, passport, birth certificate
- The password of every file or key that has its own

Leave out:

- The vault's own passphrase, and its shares
- The only copy of anything

### 5.1 Both: fill in INDEX.txt

Your family starts with this file, so write it for someone who is upset and
not technical. Passwords are safe in it, because the vault is encrypted.

    nano INDEX.txt

Find the places to fill in as in 1.9, with Ctrl+W and <<FILL. For the
practice run, make up the answers. The fake key's password is test-key-pass,
and it belongs in section 4.

Then remove the folders you left empty, and check your work:

    find . -type d -empty -delete
    grep -n '<<FILL' INDEX.txt
    find . -type f ! -name INDEX.txt ! -name 'SHA256SUMS*' -printf '%P\n' | while read -r f; do grep -qF -- "$f" INDEX.txt || echo "Not in INDEX.txt: $f"; done

You should see: nothing. The second command shows places you haven't filled in.
The third shows files that INDEX.txt doesn't mention, folder included, such
as identity/passport.pdf. Add a line for each one, and run it again.

### 5.2 Both: list what is in there

    bash ~/archive/scripts/checksums.sh create ~/vault/contents

This lets your family check that every file came out intact. Ignore the
fingerprint here too. If you change a file after this, run it again, and
answer yes when it asks whether to replace the list.


## Step 6. Choose a passphrase and encrypt

### 6.1 Choose the passphrase

Use real dice and the word list. For each word, roll five dice, read them
from left to right, and look up the number:

    less ~/archive/docs/specs/eff_large_wordlist.txt

In less, type / and the number to find it, and q to leave.

How many words is up to you. 8 is already far beyond guessing. 10 adds a
margin for the decades ahead, but makes every share longer to copy by hand:
about 160 characters, instead of 125. For the practice run, use as many as
you plan to use for real, so that you know what you are in for. Don't go
above 12: the program in step 7 takes at most 128 characters.

Write it on paper, in small letters, with one space between words. Never save
it in a file, and only type it where a program asks for it.

### 6.2 Encrypt

    cd ~/vault
    tar --format=pax -cf vault.tar -C contents .
    age -p -o vault.tar.age vault.tar

It asks for the passphrase twice, and shows nothing while you type. Don't
leave it empty: age would make up one of its own.

    mkdir -p ~/archive/vault
    cp vault.tar.age ~/archive/vault/
    rm vault.tar
    ls ~/archive/vault

You should see: vault.tar.age


## Step 7. Split the passphrase into shares

### 7.1 Split it

For the practice run, write "practice" where it says "vault" here, so that
you can never mix up the notes.

    cd ~/vault
    ssss-split -t 3 -n 5 -w vault | tail -n 5 > shares.txt

It asks for the passphrase, and shows nothing while you type. It asks only
ONCE, so a typing mistake would give you five useless shares. Step 7.4 finds
that out.

### 7.2 Show the shares with their CHECK codes

    while read -r s; do printf '%s  CHECK %s\n' "$s" "$(printf '%s' "$s" | sha256sum | cut -c1-8)"; done < shares.txt

You should see: five lines like this one.

    vault-1-8c7439f482542d81142f76b5a4054544  CHECK eb552d92

Yours will be longer. A share has two characters for every character of the
passphrase, so 8 words give about 125 characters per share, and 10 words
about 160.

### 7.3 Write five notes

One share on each note, by hand. Copy it in groups of 4, and leave out the
gaps when you type it in later:

    Share:        vault-1-8c7439f4...
    CHECK:        eb552d92
    Fingerprint:  (leave room: 64 characters, step 8)
    Archive date: (step 8)

Don't photograph or print them. Phones upload photos, and printers can keep
what they print. Never keep all five shares, or all five CHECK codes, in one
place.

### 7.4 Prove that the notes open the vault

Work from the paper, not the screen. First check your handwriting. Run this
once for each note:

    read -rp "Type the share, then press Enter: " s; printf '%s' "$s" | sha256sum | cut -c1-8

You should see: the same 8 characters as the CHECK code on that note.

Then rebuild the passphrase, with shares 1, 2 and 3:

    ssss-combine -t 3

Do it again with shares 3, 4 and 5. Both times, you should see your
passphrase. Gibberish means that a share is wrong.

Finally, open the vault with it, and compare the result with your files:

    mkdir -p ~/vault/check
    cd ~/vault/check
    age -d ~/archive/vault/vault.tar.age | tar -x
    diff -r ~/vault/contents ~/vault/check && echo "vault OK"

You should see: vault OK

If any of this fails, start again from 6.2, with new notes. Nothing is lost.


## Step 8. Finish the archive

### 8.1 Finish the README

    cd ~/archive
    nano README.txt

Find the last three places with Ctrl+W and <<FILL, as in 1.9:

- Archive version: today's date. For the practice run, add the word TEST.
- Tested with: your Tails version (Apps, Tails, About Tails) and the date.
- The number of words in the passphrase.

Then check that nothing is left to fill in:

    grep -n '<<FILL' README.txt

You should see: nothing.

### 8.2 Make the repair data

Repair data can rebuild damaged files. The vault gets its own set, big enough
to rebuild all of it. The second set covers everything, up to about 10%.

    rm -rf SHA256SUMS.txt SHA256SUMS-copy.txt repair vault/*.par2
    bin/par2 create -r100 vault/vault.par2 vault/vault.tar.age
    mkdir repair
    bin/par2 create -B "$PWD" -b20000 -r10 -R repair/recovery.par2 .

You should see: "Done" after each. The last one takes a few minutes. "-b20000"
cuts the archive into many small pieces, so that the repair data can also cope
with lots of small scratches.

### 8.3 Make the checksums and the fingerprint

    bash scripts/checksums.sh create

You should see: "FINGERPRINT" and 64 characters. Write it on all five share
notes and on one note for yourself, with the archive date. Copy it in groups
of 4 to avoid mistakes.

From now on, don't change anything in ~/archive. Even one character means
doing 8.2 and 8.3 again, with a new fingerprint on every note.

### 8.4 Check every note

A miscopied fingerprint would make a perfectly good disc look like a fake one
day. So type it in from each note, in place of FINGERPRINT. You can type it
in groups, with the gaps:

    bash scripts/checksums.sh verify . FINGERPRINT

You should see: "Fingerprint matches the paper note", then "ALL OK". If it
doesn't match, compare the two lines it shows, group by group. It is nearly
always one wrong character.

### 8.5 The first time: damage it on purpose

This shows you that damage gets noticed, and can be repaired. It uses a copy,
so your archive stays as it is.

    mkdir ~/damage-test
    cp -r ~/archive/vault ~/damage-test/
    cd ~/damage-test
    printf 'XXXX' | dd of=vault/vault.tar.age bs=1 seek=500 conv=notrunc
    age -d -o /dev/null vault/vault.tar.age

Type the passphrase. You should see: an error that says the file "may be
corrupted or tampered with". Now repair it:

    par2 repair vault/*.par2
    cmp vault/vault.tar.age ~/archive/vault/vault.tar.age && echo "repaired"

You should see: "Repair complete.", then "repaired". The good file has its
old name back. The one ending in .1 is the damaged one.


## Step 9. Burn the disc and check it

### 9.1 Make the disc image

Do this from your home folder. Inside ~/archive, the image would end up in
the archive itself. The second line makes sure that every computer is allowed
to read the files on the disc. It doesn't change what is in them.

    cd ~
    chmod -R a+rX ~/archive
    xorriso -as mkisofs -R -J -V DATA_ARCHIVE -o ~/archive.iso ~/archive
    ls -lh ~/archive.iso

You should see: "completed successfully", then a size of about 400M, plus
about twice the size of your own files.

### 9.2 Connect the burner

Most portable burners get their power from USB, and a burn fails if it isn't
enough. Connect both plugs if the cable has two. Keep the laptop plugged into
the wall.

    xorriso -devices

You should see: a line with '/dev/sr0'. If yours has another name, use that
one below. If nothing is listed, try another USB port, or a USB hub that has
its own power supply.

### 9.3 Put in a blank disc

Label side up. Wait about 20 seconds, and close any window that pops up.

    xorriso -outdev /dev/sr0 -toc

You should see: "Media status : is blank". If not, use another disc.

### 9.4 Burn

    xorriso -as cdrecord -v dev=/dev/sr0 speed=4b ~/archive.iso

Don't touch the drive until it's finished. "4b" means 4x Blu-ray speed, which
is gentle, and suits M-Discs.

You should see: "completed successfully". It also says "Disc status
unsuitable for writing". That is good: nobody can add to the disc any more.

### 9.5 Check the disc

Eject it, put it back in, and open it once in the Files app. Type the
fingerprint from a paper note:

    bash ~/archive/scripts/checksums.sh verify /media/amnesia/DATA_ARCHIVE FINGERPRINT

You should see: "Fingerprint matches the paper note", then "ALL OK".

Label the disc with the archive date and its number, such as "copy 1 of 3".
Use a marker made for discs. Repeat 9.3 to 9.5 for each disc.

### 9.6 USB copies

USB drives are easier to read than discs, but lose their data sooner. Keep
some of each. Empty the drive as in 2.1, but name it ARCHIVE. Then:

    cp -r ~/archive/. /media/amnesia/ARCHIVE/
    bash ~/archive/scripts/checksums.sh verify /media/amnesia/ARCHIVE FINGERPRINT

You should see the same two lines as in 9.5.


## Step 10. Recover it from scratch

This is the test that matters most.

Before you shut down Tails, make sure that you have:

- a disc that passed 9.5;
- five notes, each with a share, its CHECK code, the fingerprint and the date.

Now restart Tails, which erases everything else. Put the passphrase paper out
of sight. Using only a disc and three of the notes, follow the README.txt on
the disc from the beginning. Don't look at this guide.

Better still, let someone else do it while you watch without helping. Every
place where they hesitate is something to improve in the README.

You are done when you can open the files in the vault.

After the practice run, shred the test notes, never use the test passphrase
again, and go back to step 3 with your real files.


## Step 11. Store the discs and hand out the notes

- Keep copies in at least two different places, in their cases, away from
  sunlight and damp.
- Give each share to a different person. Tell them what it is, and who the
  others are, or how to find out.
- Never keep a disc together with three shares.
- Keep a ready-made Tails USB stick with every disc, labelled "Tails: start the
  computer from this". Your family may only have a Windows PC, and without
  Tails they can't use the programs on the disc.
- Keep your own note with the fingerprint and the date, away from the discs.

Two shares can be lost, and the vault still opens. For more safety, make a
second copy of each share, for example stamped on steel, and leave it with
the same person.

### Should you keep the passphrase itself?

That is your decision:

- If you destroy it, only the shares can open the vault. Nobody can do it
  alone, not even you.
- If you keep a copy, you can open the vault yourself, and it still opens if
  too many shares are lost. But anyone who finds that paper and a disc has
  everything.

If you keep one, seal it, store it somewhere like a bank deposit box, and
never with a disc. If not, shred or burn it now.


## Later: looking after it

- Every year: check one copy with section 3 of its README, and open the vault
  as a test. Ask the share holders whether they still have their notes.
- Every 3 years: make the USB copies and the Tails sticks again. USB drives
  slowly lose data when they aren't used.
- Every 5 to 10 years, or when your files change: make a new archive with
  this guide, starting at step 1.

A new vault needs a new passphrase, new shares and a new fingerprint. Destroy
the old discs, the old shares and the old notes. Otherwise anyone with three
old shares and an old disc can still open the old vault.
