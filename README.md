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

On an internet-connected **Debian 13** machine (Tails 7 is built on Debian 13):

```sh
mkdir archive && cd archive
cp -r /path/to/clouds-rest/scripts .
sudo apt install build-essential libgmp-dev dpkg-dev
scripts/download-sources.sh          # -> source/
scripts/download-compilers.sh        # -> compilers/debs/
scripts/build-static.sh              # -> bin-new/   (then: mv bin-new bin)
# by hand, verifying each: age release -> age/, Go -> compilers/go/, specs -> docs/specs/
cp /path/to/clouds-rest/template/README.txt .   # fill in your details
```

Then, on **Tails, offline**:

1. Copy the archive to `~/archive`, check it and test the static tools (archive README sections 3 and 4).
2. Test the fallback: install the compilers from the archive, rebuild from source, and build age with Go (README section 7).
3. Rehearse the vault with fake data ([docs/vault.md](docs/vault.md)), then build the real one.
4. Finalize exactly as in archive README section 9: par2 **first**, then `scripts/checksums.sh create` (which lists the par2 files too and prints the fingerprint for the share notes), then the ISO.
5. Burn, copy to USB drives, and check every copy with archive README section 3, **including the paper fingerprint**.

**Keep `compilers/` and `bin/` in step:** static binaries contain their own copy of the C library, so whenever you refresh the compiler packages, rebuild `bin/` in the same sitting.

## Status

Tested on Tails 7.17.1, offline: checksum verification, the static tools, installing the compilers from the archive, rebuilding the tools from source, and building age 1.3.2 with the archived Go.

## Known pitfalls

- **The machine that builds the archive is trusted.** The paper fingerprint catches any change made *after* the archive is built, but not a build machine that was already compromised. If that matters to you, verify the scripts and downloads from a second device, and build ssss offline ([docs/vault.md](docs/vault.md), step A).
- **A checksum list stored next to the files detects damage, not tampering.** Anyone can regenerate it. Anchor it with its fingerprint on paper, kept apart from the archive.
- **`ssss-split` asks for the passphrase only once.** Always prove the shares open the real vault before handing them out ([docs/vault.md](docs/vault.md)).
- **Downloading with the machine's normal apt setup trusts whatever it is configured with** (extra repositories, `trusted=yes` entries, proxies). The download scripts use a private apt configuration with only the official archive and its `Signed-By` keyring.
- **Build on Debian matching your Tails release** (Tails 7 is Debian 13). Ubuntu packages are not reliably installable on Tails.
- **ssss 0.5 doesn't compile from the author's tarball** on a modern toolchain. It needs Debian's patches, which `dpkg-source -x` applies.
- **par2cmdline 0.8.1 crashes on one-character file names.** Use normal names.
- **Debian 13's own age is 1.2.x, which has no post-quantum support.** Use the author's 1.3.x release in `age/`.
- **Static binaries change with every glibc update.** Refresh `compilers/` and rebuild `bin/` together.
- **On Tails, installing .debs offline needs three workarounds** (the `_apt` permissions, `trusted=yes`, and Tails' Additional Software hook). They're explained in the archive README, section 7.1.
- **In `set -o pipefail` scripts, `cmd | head -1` can kill `cmd` with SIGPIPE** and exit silently. Capture the output first.

## Tools used

[age](https://github.com/FiloSottile/age) · [ssss](http://point-at-infinity.org/ssss/) · [par2cmdline](https://github.com/Parchive/par2cmdline) · [paperkey](https://www.jabberwocky.com/software/paperkey/) · [GnuPG](https://gnupg.org) · [BusyBox](https://busybox.net) · [xorriso](https://www.gnu.org/software/xorriso/) · [Debian](https://www.debian.org) · [Tails](https://tails.net)

## License

Scripts: MIT. Documentation: CC BY 4.0. See [LICENSE](LICENSE).

*This is a personal project shared as-is. It describes one person's approach. Review everything before trusting your own secrets to it.*
