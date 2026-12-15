# ADR-0005 — Update policy (fork Ed25519 key; deferred post-v1)

- **Status:** accepted (2026-12-14)
- **Deciders:** user (fork maintainer)
- **Related:** `docs/01-requisitos.md` RF-26, RN-05, RNF-10; `docs/android-tv.md` (risk 4);
  `src/refrata/updater.py`, `src/refrata/ed25519.py`

## Context

Upstream Refrata checks GitHub Releases and verifies updates with SHA-256 + Ed25519
(`updater.py`, `ed25519.py`). The fork distributes by **sideloading APK** for v1 (RN-07) and must not
reuse the upstream signing/update key. The interview (round 3) decided to **defer the auto-updater
to post-v1**.

## Decision

- **v1 distribution:** sideloading APK only; no store submission; no in-app auto-update.
- **Updater deferred (RF-26, Could/post-v1):** the auto-updater lands after v1. In v1 the "Updates"
  card (frame 15) is a releases link/placeholder.
- **Fork key policy (RN-05):** when the updater ships, it uses the **fork's own Ed25519 key**; the
  upstream key is **never** reused. The private key never enters the repo (managed like other
  secrets, ADR-0004). Updates are verified by SHA-256 + Ed25519 before install.
- **APK signing:** the v1 APK is signed with a release key kept outside the repo (RNF-10); signing
  key management is a step 7/8 (security/devops) concern.

## Consequences

- **Positive:** v1 scope stays small (no updater work blocks the first release); the key-separation
  rule prevents any upstream-key reuse.
- **Cost / follow-up:** before the first fork release, a fork Ed25519 key + APK signing key must be
  generated and stored securely (never committed). The "Updates" UI must not imply auto-update in
  v1 (link/placeholder only).