# Clouds Rest

**A 50-year, offline, self-contained backup for the data you can't afford to lose.**

Clouds Rest is a method, plus a few small scripts, for building a personal "root of trust" archive: encrypted secrets (GPG keys, password-manager exports, ID scans, recovery passphrases), plus every tool needed to recover them, on durable media, recoverable **without the internet**, **without the original author**, and **decades from now**.

It's named after a peak in Yosemite, after the question that started it:

> If I buried this in the middle of Yosemite and came back in 50 years, could I still get the data out? And if someone else found it, could they?

## The idea in one picture

```
archive.iso  (burned to M-Disc, copied to USB drives, stored in several places)
├── README.txt        step-by-step recovery instructions, plain text
├── SHA256SUMS.txt    a fingerprint of every file: detects any damage
├── recovery.par2     repair data: fixes damage (about 10%)
├── vault/            the secrets, encrypted with age (passphrase split 3-of-5 with Shamir's scheme)
├── bin/              static binaries: copy and run on almost any 64-bit Linux, nothing to install
├── age/              the encryption tool from its author, for several platforms, with source
├── source/           Debian source packages for every tool
├── compilers/        gcc + Go, as offline-installable packages
└── docs/specs/       the specifications (RFCs, FIPS) needed to write a new decryptor from scratch
```

## Design principles

1. **Durable media.** M-Disc (write-once, rated for decades), plus USB copies, following 3-2-1 (3 copies, 2 media types, 1+ off-site).
2. **Obsolescence-resistant.** The tools come in layers. If one layer stops working, fall back to the next:
   1. **Static binaries.** Run anywhere, no installation, no admin rights.
   2. **Source code.** Debian source packages, including Debian's patches. Some old tools (ssss) no longer compile without them.
   3. **Compilers.** gcc and Go, packaged to install offline, so the source can actually be built.
   4. **Specifications.** If nothing runs, the formats are documented well enough to reimplement.
3. **Integrity you can check, and tampering you can detect.** `sha256sum -c --strict SHA256SUMS.txt` checks every file, par2 repair data fixes damage, and a **fingerprint of the checksum list, written on paper** with each share, proves nobody altered the archive (a list on the same disc alone can't prove that).
4. **Offline, assume a capable adversary.** The vault never touches an internet-connected machine; built and recovered on [Tails](https://tails.net), offline.
5. **Recoverable without me.** The passphrase is split with Shamir's Secret Sharing: any 3 of 5 trusted people can rebuild it; 2 learn nothing.
6. **Small and mostly text.** The whole tools archive is ~1 GB.

More in [docs/principles.md](docs/principles.md).

## What's in this repository

| Path | What |
|---|---|
| [`scripts/download-sources.sh`](scripts/download-sources.sh) | Downloads Debian source packages for every tool (one folder per tool) |
| [`scripts/download-compilers.sh`](scripts/download-compilers.sh) | Downloads a complete, offline-installable set of compiler .debs (gcc, GMP, GnuPG libraries, xorriso) |
| [`scripts/debian-apt.sh`](scripts/debian-apt.sh) | Shared by the two download scripts: a private, throwaway apt setup that ignores the machine's own sources and trusts only the official archive's signing key |
| [`scripts/build-static.sh`](scripts/build-static.sh) | Checks the installed compilers match the archived ones, builds static paperkey, ssss, par2 and busybox from those sources, checks they're static (fails closed), and tests them |
| [`scripts/checksums.sh`](scripts/checksums.sh) | `create` a SHA-256 list of every file and print its fingerprint for paper; `verify` against it, failing on any changed, missing, added or non-regular file |
| [`template/README.txt`](template/README.txt) | The recovery README that goes **inside** the archive, with placeholders for personal details. It covers checking, recovering, using Tails offline, and rebuilding the tools from source |
| [`specs/SOURCES.txt`](specs/SOURCES.txt) | Where to download every specification for `docs/specs/` |
| [`docs/vault.md`](docs/vault.md) | Vault format, and a full rehearsal with fake data |

The archive's contents (binaries, packages, sources, specs) are **not** in this repository. The scripts regenerate them.

## Quick start

You work with **two folders**, side by side:

- **`clouds-rest/`** is the kit: this repository. You copy things out of it, and never build inside it.
- **`archive/`** is what you're building. It ends up on the disc. **Run every command below from inside it.**

And with three documents, one after the other:

| Stage | Follow |
|---|---|
| Part 1: build the archive (online) | This page |
| Part 2: test, add the vault, burn (offline) | This page, which points to the archive's own `README.txt` and to [docs/vault.md](docs/vault.md) |
| Recovering from a finished disc | Only the archive's `README.txt` |

### Part 1: build the archive

You need an internet-connected **Debian 13** machine (Tails 7 is built on Debian 13). Your secrets are not involved yet; they never touch this machine.

**1. Update Debian and install what the build needs**

```sh
sudo apt update && sudo apt full-upgrade
sudo apt install git wget build-essential libgmp-dev dpkg-dev
```

Don't skip the update: step 4 stops if your installed compilers aren't the current versions.

**2. Make the two folders**

```sh
git clone https://github.com/FrancoLopezDev/clouds-rest.git
mkdir archive
cd archive
cp -r ../clouds-rest/scripts .
```

The scripts are copied because they go on the disc too: they're needed to check and rebuild the archive offline. Stay in `archive/` from here on.

**3. Download the source code and the compilers**

```sh
scripts/download-sources.sh
scripts/download-compilers.sh
```

Each one should finish with `Done.` You now have `source/` and `compilers/`.

**4. Build the tools**

```sh
scripts/build-static.sh
mv bin-new bin
```

The build should start with `Toolchain matches compilers/debs/.` and every test should say `OK`. If it reports a version mismatch, repeat step 1, move `compilers/` out of the way, and run `scripts/download-compilers.sh` and the build again.

**5. Download age, and check it yourself**

The scripts leave steps 5 to 7 to you on purpose, so that you see each check pass.

These are the files you need, all version **1.4.0**:

| File | For |
|---|---|
| `age-v1.4.0-linux-amd64.tar.gz` | Most PCs, and Tails: the one recovery normally uses |
| `age-v1.4.0-linux-arm64.tar.gz` | Newer Raspberry Pi, ARM laptops |
| `age-v1.4.0-linux-arm.tar.gz` | Older Raspberry Pi |
| `age-v1.4.0-darwin-amd64.tar.gz` | Intel Macs |
| `age-v1.4.0-darwin-arm64.tar.gz` | Apple Silicon Macs (M1 and later) |
| `age-v1.4.0-windows-amd64.zip` | Windows PCs |
| `age-v1.4.0-source.tar.gz` | The source code, to rebuild age |

Each one has a matching `.proof` file, and there's one `SIGSUM.md`: 15 files in total. This downloads them all:

```sh
mkdir age
cd age
BASE=https://github.com/FiloSottile/age/releases/download/v1.4.0
for f in linux-amd64.tar.gz linux-arm64.tar.gz linux-arm.tar.gz \
         darwin-amd64.tar.gz darwin-arm64.tar.gz windows-amd64.zip source.tar.gz; do
  wget "$BASE/age-v1.4.0-$f" "$BASE/age-v1.4.0-$f.proof"
done
wget https://raw.githubusercontent.com/FiloSottile/age/v1.4.0/SIGSUM.md
ls | wc -l                      # 15
sha256sum *.tar.gz *.zip
cd ..
```

Compare each line with the hash shown next to that file on the [age v1.4.0 release page](https://github.com/FiloSottile/age/releases/tag/v1.4.0). If one differs, delete that file and don't use it. There's a stronger check at the end of step 6.

A newer age should work too, but the recovery README names 1.4.0 throughout, so you'd have to change it there. If you download by hand, take `age-v1.4.0-source.tar.gz`, not GitHub's automatic "Source code" files: those can't be built offline.

**6. Download Go, and check it**

You need one file, **`go1.27.4.linux-amd64.tar.gz`**. It rebuilds age, for this and every other kind of computer.

```sh
mkdir compilers/go
wget -P compilers/go https://go.dev/dl/go1.27.4.linux-amd64.tar.gz
sha256sum compilers/go/*.tar.gz
```

Compare it with the hash on [go.dev/dl](https://go.dev/dl/) (look under "Archived versions" if it isn't near the top).

**Recommended: check age's signatures too.** The hashes come from the same page as the files, so they can't show whether that page was tampered with. The `.proof` files can: they show that age's author signed each file, and that the signature is in a public log. Run this from `archive/`:

```sh
mkdir -p /tmp/gotool
tar -xzf compilers/go/go1.27.4.linux-amd64.tar.gz -C /tmp/gotool
GOBIN=/tmp/gotool/bin /tmp/gotool/go/bin/go install sigsum.org/sigsum-go/cmd/sigsum-verify@v0.13.1

cd age
grep '^ssh-ed25519' SIGSUM.md > /tmp/age-key.pub
for f in *.tar.gz *.zip; do
  /tmp/gotool/bin/sigsum-verify -k /tmp/age-key.pub -P sigsum-generic-2025-1 "$f.proof" < "$f" && echo "OK  $f"
done
cd ..
```

It should print seven `OK` lines. The first part builds the checking tool in `/tmp`, outside your archive.

**7. Download the specifications**

```sh
mkdir -p docs/specs
cp ../clouds-rest/specs/SOURCES.txt docs/specs/
wget -P docs/specs -i docs/specs/SOURCES.txt
```

Their publishers don't provide hashes, but nothing here gets run. Check that they arrived as real documents, and that the word list you'll choose your passphrase from is complete:

```sh
ls docs/specs | wc -l                                          # 25
file docs/specs/*.txt docs/specs/*.md | grep HTML              # nothing (HTML here means an error page)
file docs/specs/*.pdf                                          # three PDF documents
cut -f2 docs/specs/eff_large_wordlist.txt | sort -u | wc -l    # 7776
```

**8. Add the recovery README, and fill it in**

```sh
cp ../clouds-rest/template/README.txt .
grep -n '<<FILL' README.txt      # lists every place to fill in, with its line number
nano README.txt
```

Replace each `<<FILL IN: ...>>`, including the `<<` and `>>`:

| What | When |
|---|---|
| Archive version | Now. Set it to the final date just before you burn |
| Contact details, for whoever finds the disc | Now |
| Who holds the shares | Now |
| What's in the vault | Now |
| Where the copies and the spare drive are | Now |
| Tested with (Tails version and date) | After testing in Part 2 |
| Number of words in the passphrase | When you choose it, in Part 2 |

Run the `grep` again at any time to see what's left. When it prints nothing, the README is finished.

**9. Check that nothing is missing**

```sh
ls              # README.txt  age  bin  compilers  docs  scripts  source
ls bin          # busybox  paperkey  par2  ssss-combine  ssss-split
ls compilers    # CONTENTS.txt  debs  go
```

There are no checksums yet. They're made at the very end, when nothing will change any more.

### Part 2: test it, add the vault, burn it

This part happens on [Tails](https://tails.net), offline. "README" below means the archive's own `README.txt`. Where a step points to it, follow it exactly as written: that's also a test of the instructions your family will rely on.

Go through all of it once with fake data first. Then do it again for real, starting from a fresh copy of `archive/`.

**1. Copy everything to a USB drive** (still on the Debian machine)

If there's an older copy of the archive on the drive, delete it first, so old and new files don't mix.

```sh
cd ..                              # out of archive/, to the folder that holds both
ls /media/$USER/                   # shows the drive's name
USB="/media/$USER/DRIVE-NAME"      # put that name here

cp -r archive "$USB"/
cp clouds-rest/docs/vault.md "$USB"/
diff -r archive "$USB"/archive && echo "copy OK"
```

[`vault.md`](docs/vault.md) is your guide to making the vault. It's on the drive because you'll be offline when you need it. It isn't part of the archive, so it goes next to `archive/`, not inside it.

Wait for `copy OK`, then eject the drive.

**2. Start Tails**

On its Welcome Screen, set an **administration password** (under Additional Settings). Don't unlock Persistent Storage, and don't connect to a network.

**3. Copy the archive to the computer**

Plug in the USB drive and open it once in the Files app. Then, in a terminal:

```sh
ls /media/amnesia/                 # shows the drive's name
USB="/media/amnesia/DRIVE-NAME"    # put that name here

mkdir ~/archive
cp -r "$USB"/archive/. ~/archive/
cp "$USB"/vault.md ~/
chmod +x ~/archive/bin/* ~/archive/scripts/*.sh
```

The last line matters because many USB drives don't remember which files are programs. Skip the checks in README 3.2 and 3.3 for now: they need the final checksums.

**4. Test the tools**

- **The ready-made ones:** README section 4.
- **The fallback:** README 7.1 to 7.3 installs the compilers, rebuilds the tools, and builds age. In 7.1, install `xorriso` too. You need it in step 7.

**5. Make the vault**

Follow `~/vault.md`:

- **The first time (fake data):** "Rehearsal with fake data", steps 1 to 4. Stop before its step 5, which shuts down Tails and erases everything. Also write the shares on paper, each with its CHECK code ("Making the real vault", step C.1). You'll need them in step 10.
- **The second time (real data):** "Making the real vault", steps A to C. Its step D is steps 6 to 9 here.

At the end, `~/archive/vault/vault.tar.gz.age` should exist.

**6. Finalize the archive**

```sh
cd ~/archive
nano README.txt                    # the Tails version, the number of words, the final date
grep -n '<<FILL' README.txt        # must print nothing
```

Then make the repair data and the checksums, in this order:

```sh
rm -f SHA256SUMS.txt SHA256SUMS-copy.txt recovery*.par2 vault/*.par2
bin/par2 create -r100 vault/vault.par2 vault/vault.tar.gz.age
bin/par2 create -r10 -R recovery.par2 .
bash scripts/checksums.sh create
```

The last command prints the **fingerprint**. Write it on every share note and on one note of your own, with the archive's date. From here on, don't change anything in `~/archive`: even one character means doing this step again.

**7. Build the disc image and burn it**

Run this from your home folder. Inside `~/archive`, the image would end up in the archive itself.

```sh
cd ~
xorriso -as mkisofs -R -J -V DATA_ARCHIVE -o ~/archive.iso ~/archive
xorriso -devices                                       # shows your burner, usually /dev/sr0
xorriso -as cdrecord -v dev=/dev/sr0 ~/archive.iso
```

If it says "permission denied", put `sudo` in front. M-Discs need a burner that supports them. For a rehearsal, any blank Blu-ray disc will do.

**8. Check the disc**

Eject the disc, put it back in, and open it once in the Files app. Use the fingerprint **from your paper note**:

```sh
bash ~/archive/scripts/checksums.sh verify /media/amnesia/DATA_ARCHIVE FINGERPRINT
```

It must say that the fingerprint matches, and end with `ALL OK`. Do steps 7 and 8 for each disc.

**9. Make the USB copies**

```sh
USB="/media/amnesia/DRIVE-NAME"
mkdir "$USB"/DATA_ARCHIVE
cp -r ~/archive/. "$USB"/DATA_ARCHIVE/
bash ~/archive/scripts/checksums.sh verify "$USB"/DATA_ARCHIVE FINGERPRINT
```

**10. Prove that it can be recovered**

Restart Tails, so that nothing is left in memory. With **only a disc and three of the share notes**, follow the README from section 3 to section 6. Don't look at this page or `vault.md`. Even better, have someone else do it while you watch.

If that works, you're done. After a rehearsal, destroy the test notes, and never reuse the test passphrase.

**Keep `compilers/` and `bin/` in step:** static binaries contain their own copy of the C library, so whenever you refresh the compiler packages, rebuild `bin/` in the same sitting.

## Status

Tested on Tails 7.17.1, offline: checksum verification, the static tools, installing the compilers from the archive, rebuilding the tools from source, and building age (then 1.3.2) with the archived Go. The archive has since moved to age 1.4.0.

## Known pitfalls

- **The machine that builds the archive is trusted.** The paper fingerprint catches any change made *after* the archive is built, but not a build machine that was already compromised. If that matters to you, verify the scripts and downloads from a second device, and build ssss offline ([docs/vault.md](docs/vault.md), step A).
- **A checksum list stored next to the files detects damage, not tampering.** Anyone can regenerate it. Anchor it with its fingerprint on paper, kept apart from the archive.
- **`ssss-split` asks for the passphrase only once.** Always prove the shares open the real vault before handing them out ([docs/vault.md](docs/vault.md)).
- **Downloading with the machine's normal apt setup trusts whatever it is configured with** (extra repositories, `trusted=yes` entries, proxies). The download scripts use a private apt configuration with only the official archive and its `Signed-By` keyring.
- **Build on Debian matching your Tails release** (Tails 7 is Debian 13). Ubuntu packages are not reliably installable on Tails.
- **ssss 0.5 doesn't compile from the author's tarball** on a modern toolchain. It needs Debian's patches, which `dpkg-source -x` applies.
- **par2cmdline 0.8.1 crashes on one-character file names.** Use normal names.
- **Debian 13's own age is 1.2.x, which has no post-quantum support.** Use the author's 1.4.0 release in `age/`.
- **Static binaries change with every glibc update.** Refresh `compilers/` and rebuild `bin/` together.
- **On Tails, installing .debs offline needs three workarounds** (the `_apt` permissions, `trusted=yes`, and Tails' Additional Software hook). They're explained in the archive README, section 7.1.
- **In `set -o pipefail` scripts, `cmd | head -1` can kill `cmd` with SIGPIPE** and exit silently. Capture the output first.

## Tools used

[age](https://github.com/FiloSottile/age) · [ssss](http://point-at-infinity.org/ssss/) · [par2cmdline](https://github.com/Parchive/par2cmdline) · [paperkey](https://www.jabberwocky.com/software/paperkey/) · [GnuPG](https://gnupg.org) · [BusyBox](https://busybox.net) · [xorriso](https://www.gnu.org/software/xorriso/) · [Debian](https://www.debian.org) · [Tails](https://tails.net)

## License

Scripts: MIT. Documentation: CC BY 4.0. See [LICENSE](LICENSE).

*This is a personal project shared as-is. It describes one person's approach. Review everything before trusting your own secrets to it.*
