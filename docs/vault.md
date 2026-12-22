# The vault

## Format

Before encryption, the vault is an ordinary folder, using formats that will still open in 50 years (plain text, CSV, PDF, PNG/JPEG):

```
vault-src/
  INDEX.txt            what each file is, when it was made, how to use it,
                       and the passphrase of every key in it (see below)
  SHA256SUMS.txt       checksums of everything inside (made last)
  gpg/                 secret keys (gpg --export-secret-keys --armor), revocation certificate,
                       paperkey text
  passwords/           password-manager export + a plain CSV version
  documents/           scans of identity documents
  diceware/            pre-generated diceware passphrases for future use
```

It's packed and encrypted as:

```sh
tar --format=pax -czf vault.tar.gz -C vault-src .
age -p -o vault.tar.gz.age vault.tar.gz       # passphrase mode (scrypt)
```

The passphrase (8 words from the EFF long wordlist, chosen with real dice: about 103 bits) is split with Shamir's Secret Sharing:

```sh
ssss-split -t 3 -n 5 -w vault -q              # any 3 of 5 shares rebuild it (shares look like vault-3-...)
```

**The vault is all or nothing.** age authenticates the whole file: one damaged byte and nothing decrypts. That's why the archive carries par2 repair data, why there are several copies, and why the inner `SHA256SUMS.txt` exists (to confirm every file came out intact after decrypting).

Don't leave age's passphrase prompt empty: age would generate a random passphrase for you, which defeats the shares.

## Rehearsal with fake data

Do this on Tails, offline, before touching real data. It exercises building, splitting, recovering as a trustee (following only the README), and surviving damage. First set up the archive at `~/archive` and the tools (archive README, sections 3 and 4).

### 1. Fake contents

```sh
mkdir -p ~/vault-test/vault-src/{gpg,passwords,documents,diceware}
cd ~/vault-test/vault-src
echo "TEST VAULT - FAKE DATA ONLY" > INDEX.txt

export GNUPGHOME="$(mktemp -d)"
gpg --batch --passphrase '' --quick-gen-key 'Test Person <test@example.invalid>' ed25519 default never
gpg --armor --export-secret-keys > gpg/secret-key.asc
gpg --armor --export > gpg/public-key.asc
gpg --export-secret-keys | paperkey --output gpg/paperkey.txt
cp "$GNUPGHOME"/openpgp-revocs.d/*.rev gpg/revocation-certificate.rev
unset GNUPGHOME

printf 'title,url,username,password\nExample,https://example.com,testuser,NotARealPassword1\n' > passwords/test-export.csv
cp ~/archive/docs/specs/NIST.FIPS.180-4.pdf documents/fake-passport.pdf
for i in $(seq 1 10); do cut -f2 ~/archive/docs/specs/eff_large_wordlist.txt | shuf -n 8 | tr '\n' ' '; echo; done | nl > diceware/passwords.txt

bash ~/archive/scripts/checksums.sh create ~/vault-test/vault-src
```

### 2. Encrypt, split, place

Write a TEST passphrase on paper (for example, line 1 of `diceware/passwords.txt`).

```sh
cd ~/vault-test
tar --format=pax -czf vault.tar.gz -C vault-src .
age -p -o vault.tar.gz.age vault.tar.gz      # the test passphrase, twice
ssss-split -t 3 -n 5 -w test -q > shares.txt # the same passphrase; -q: shares only, one per line
mkdir -p ~/archive/vault && cp vault.tar.gz.age ~/archive/vault/
rm vault.tar.gz
```

### 3. Recover as a trustee

In a **new terminal window**, follow the archive README's recovery sections exactly: set up the tools, run `ssss-combine -t 3` with any 3 lines of `shares.txt`, decrypt, unpack into `~/vault`. Then:

```sh
cd ~/vault
bash ~/archive/scripts/checksums.sh verify .   # only vault.tar.gz itself should show as NEW
gpg --import gpg/secret-key.asc
```

Write down anything in the README that confused you.

### 4. Damage and repair

```sh
cd ~/vault-test
par2 create -q -r10 recovery.par2 vault.tar.gz.age
printf 'X' | dd of=vault.tar.gz.age bs=1 seek=500 conv=notrunc
age -d -o /dev/null vault.tar.gz.age     # must FAIL
par2 repair -q recovery.par2
age -d -o /dev/null vault.tar.gz.age     # works again
```

### 5. Clean up

If you're going on to finalize and burn a test disc (repository README, Part 2, step 6), do that first: shutting down erases everything. Then shut down Tails. Never reuse the test passphrase or shares.

## Making the real vault

Same steps as the rehearsal, with the additions below, which close the ways a real vault can silently become unrecoverable or leak. Everything happens on Tails, **offline, without Persistent Storage**.

### A. Optional: build ssss offline

The archive's `bin/ssss-split` is fine to use if you trust the machine that built the archive. If you'd rather not depend on that machine at all, build ssss again on the offline Tails machine from the archived source (Tails itself includes neither ssss nor gfsplit):

```sh
# install the compilers (archive README, section 7.1), then:
cd ~/archive && bash scripts/build-static.sh ~/offline-bin
```

and use `~/offline-bin/ssss-split` below. Its test includes a crude randomness check (splitting the same secret twice must give different shares), which catches only gross faults.

Either way, combine the shares in step C with `bin/ssss-combine`, and also with `~/offline-bin/ssss-combine` if you built it: they must agree.

### B. Passphrase and encryption

- Choose the passphrase with **real dice** and `docs/specs/eff_large_wordlist.txt`. Use at least 8 words; 10 adds margin for 50 years.
- Type it **only at the prompts** of `age -p` and `ssss-split`, never inside a command. Commands are saved in the shell history.
- The paper with the passphrase is destroyed (shredded or burned) at step D.5, together with the plaintext. After that it exists only as the shares.
- If `gpg/` holds secret keys, export them with their own passphrase intact (`gpg --export-secret-keys --armor`) rather than removing it first: the vault's encryption then isn't the keys' only protection. **Write each key's passphrase in `INDEX.txt`** (it is inside the encrypted vault), or say exactly where it is. Otherwise whoever opens the vault gets keys they can't use. The same goes for anything else in the vault that has its own password.

```sh
tar --format=pax -czf vault.tar.gz -C vault-src .
age -p -o vault.tar.gz.age vault.tar.gz
ssss-split -t 3 -n 5 -w vault -q > shares.txt     # or ~/offline-bin/ssss-split (step A); type the passphrase at the prompt
```

`age -p` asks twice, so a typo there is caught. **`ssss-split` asks only once**: a typo there produces shares for a passphrase that opens nothing. That's why step C is not optional.

### C. Prove the shares open the vault before anything else

1. **Write each share onto its permanent form** (paper or steel), plus its CHECK code:
   ```sh
   while read -r s; do printf '%s  CHECK %s\n' "$s" "$(printf '%s' "$s" | sha256sum | cut -c1-8)"; done < shares.txt
   ```
   Each CHECK code goes **only on its own share's note**. Never keep a master list of all five codes: they are fingerprints of the shares, and a list of them would let someone confirm guessed or stolen shares.
2. **Type every share back from the permanent copies**, not from the screen, checking each against its CHECK code (archive README, section 5).
3. **Combine two different groups of three that together use all five**, for example shares 1, 2, 3 and then 3, 4, 5. Each must print the passphrase.
4. **Decrypt the real vault file with that result**, and compare the output with the original folder:
   ```sh
   mkdir ~/check && cd ~/check
   age -d -o vault.tar.gz ~/archive/vault/vault.tar.gz.age && tar -xzf vault.tar.gz
   diff -r ~/check /path/to/vault-src         # only vault.tar.gz itself should differ
   ```

If any step fails, start over from step B. Nothing has been handed out yet, so nothing is lost.

### D. Finalize the archive, then fix the fingerprint on every note

1. Make sure the README is finished: `grep -n '<<FILL' README.txt` should print nothing. Then finalize as in archive README section 9 (par2 first: the vault's own set, then the whole archive; then `scripts/checksums.sh create`). That prints the **FINGERPRINT**.
2. **Each share note** gets: the share, its CHECK code, the archive FINGERPRINT, and the archive version date. Ideally also the three-line essence of recovery (check the fingerprint, combine 3 shares, `age -d`), so an edited README can't mislead the holder.
3. Build the ISO, burn, and check every copy with archive README section 3, **including the fingerprint**.
4. Repeat step C.4 once more, decrypting from the **burned disc**.
5. Only now: shut down Tails (which destroys the plaintext and `shares.txt`), destroy the paper with the passphrase, keep one note with the fingerprint and date yourself, and hand out the share notes.

### Rotation

A new passphrase means: a new vault file, new shares, a new fingerprint, new notes, and **physical destruction of every old share and old note**. Old discs plus old shares would otherwise stay decryptable forever. Re-check periodically that the share holders are still the right people.
