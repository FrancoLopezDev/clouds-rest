# Principles

The goal: a backup of critical data (passwords, encryption keys, essential documents) that acts as the **root of trust** for everything else. If every device and account were lost, this alone would be enough to start again.

Honestly, it's mostly for fun: it's where an interest in cryptography meets the "prepper" mindset. But the constraints are real ones.

## The test

> If I buried the archive in the middle of Yosemite and came back in 50 years, could I reasonably expect to extract the data? And could anyone else who found it **not** extract it?

## The nine principles

1. **Safe from physical degradation** (bit rot, physical damage).
   M-Disc optical media, stored in jewel cases inside hard cases with silica gel.
2. **Resists technological obsolescence for at least 50 years.**
   Copies on USB drives are stored too, and ideally a spare Blu-ray drive. The tools are layered (static binaries, source, compilers, specifications) so there's always a fallback.
3. **Secure against sophisticated attacks.**
   Assume that whoever finds or steals a copy is highly capable. The private data never touches an internet-connected device. (The computer that builds the archive is trusted: see the pitfalls in the [README](../README.md).)
4. **Recovery is easy and intuitive.**
   Copies exist in several locations. A plain-text `README.txt` gives step-by-step instructions.
5. **Recovery is possible without me.**
   If I'm incapacitated, a group of trusted people can collectively recover the vault: Shamir's Secret Sharing, 3 of 5 shares, held by different people.
6. **Contains everything needed to start from scratch** after complete data loss.
7. **Easy to update periodically** without significant effort. Hence the scripts.
8. **Integrity over time.**
   M-Discs are write-once. SHA-256 checksums detect damage; par2 repairs it.
9. **Small (under 10 GB).**
   Store mostly text. Anything bulky lives on separate encrypted storage.

## Confidentiality, integrity, availability

| | How |
|---|---|
| **Confidentiality** | age encryption (scrypt-based passphrase); the passphrase is split into Shamir shares (whether to keep a copy of it is your choice); offline handling on Tails |
| **Integrity** | SHA-256 for every file, anchored by a paper fingerprint of the list (kept with each share); par2 repair data (itself covered by the list); age detects any tampering with the vault |
| **Availability** | 3-2-1 copies (several locations, two media types); layered tools; written specifications |

## Physical storage (in general terms)

- **3-2-1:** at least 3 copies, on 2 media types (M-Disc and USB flash), with at least 1 stored off-site (at several trusted locations).
- **USB drives** are rewritten every few years, since flash slowly loses data when unpowered.
- **The Shamir shares** may additionally be stamped on steel washers (impervious to water, heat and crushing). That protects the shares, not the vault data.
- **Refresh schedule:** a yearly integrity check and test decrypt; every 5–10 years, rebuild the tools on a current OS and burn new discs.

## Why passphrase mode, not post-quantum keys

Quantum computers threaten **public-key** cryptography (key files). age's passphrase mode uses scrypt and ChaCha20-Poly1305, symmetric primitives that remain safe against known quantum attacks with a long passphrase (8 diceware words is about 103 bits). The archive still carries age 1.4.0, which supports hybrid post-quantum key files, in case they're ever needed.
