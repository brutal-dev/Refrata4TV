# ADR-0004 — Integrations & secrets (no telemetry; keys outside repo; explicit actions)

- **Status:** accepted (2026-12-14)
- **Deciders:** user (fork maintainer)
- **Related:** `docs/03-arquitetura.md` §4, §5, §6; `docs/01-requisitos.md` RNF-10, §7 (LGPD);
  `src/refrata/subsearch.py`, `src/refrata/ytdlp.py`, `src/refrata/engine.py`

## Context

Refrata4TV has **no inbound HTTP API** (it is a local player). It makes **outbound** calls to
third parties: OpenSubtitles (subtitle search), yt-dlp/site resolvers (streams), Chromecast/cast
(LAN), and — post-v1 — GitHub Releases (updater). Some need API keys. The LGPD decision (interview
round 2) is: **no telemetry; third parties only by explicit action.** Secrets must never be
committed.

## Decision

- **No inbound API / no OpenAPI spec.** The architecture documents outbound integration contracts
  instead (`docs/03-arquitetura.md` §4).
- **Explicit action only:** every third-party call is triggered by a user action (subtitle search,
  stream play, cast). Nothing contacts a third party at startup or in the background.
- **No telemetry/analytics/crash reporting** (RNF-10).
- **Keys outside the repo:** API keys are read from the environment (`REFRATA_OPENSUBTITLES_KEY`,
  etc.) or the git-ignored `refrata/_keys.py` written by the build. Without a key, the dependent
  feature stays hidden (e.g., OpenSubtitles search). Keys are never committed (RNF-10).
- **Cast is LAN-only** and user-initiated.
- **OMDb / online covers** are referenced by the requirements/design but **do not exist in the
  current tree** (gap G-1). They belong to the important, non-blocking settings phase; provider and
  key provisioning are an open decision (OQ-A1) before slice S4.

## Consequences

- **Positive:** strong privacy posture (local-first, zero telemetry); secrets stay out of the public
  repo; integrations are isolated and auditable.
- **Cost:** features that need a key are hidden until the key is provisioned; the build must inject
  `_keys.py` from environment variables (never from the repo).
- **Open:** OQ-A1 (metadata provider), OQ-A2 (cast discovery: mDNS vs DIAL) — tracked in
  `docs/03-arquitetura.md` §9.