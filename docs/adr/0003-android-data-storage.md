# ADR-0003 — Android data & storage

- **Status:** accepted (2026-12-14)
- **Deciders:** user (fork maintainer)
- **Related:** `docs/03-arquitetura.md` §3, §6; `docs/01-requisitos.md` §7 (LGPD), RF-21, RF-11;
  `src/refrata/settings.py`, `src/refrata/history.py`, `src/refrata/library.py`

## Context

Upstream stores preferences in `settings.json` and watch history in a SQLite `history.db` under
`%LOCALAPPDATA%/Refrata` (Windows) or `~/Refrata` (Linux), with a `REFRATA_DATA` env override for
tests. On Android TV there is no `%LOCALAPPDATA%`; media lives in user-granted storage, and the app
runs in the Android sandbox.

## Decision

- **App-private storage:** `settings.DATA_DIR` maps to the Android app-private files dir on TV. The
  `REFRATA_DATA` override is kept for tests.
- **Carry over both stores verbatim:** `settings.json` (preferences) and `history.db` (SQLite, schema
  and WAL/resilience rules unchanged — see `docs/03-arquitetura.md` §3.2). History is kept until the
  user removes it (no auto-expiry).
- **Media via SAF:** monitored folders and picked files use Storage Access Framework URIs
  (`ACTION_OPEN_DOCUMENT`/`ACTION_VIEW`); the desktop `folders` default (`~/Videos`, `~/Music`) is
  replaced by user-granted URIs. No broad storage permission.
- **Personal data stays local:** history, resume positions, URIs and settings never leave the device;
  network egress only for explicit-action integrations (ADR-0004).

## Consequences

- **Positive:** reuses the upstream data layer with minimal change; LGPD posture is preserved
  (local-first, no telemetry); resilience rules (damaged-file set-aside, WAL) carry over.
- **Cost:** folder/URI handling differs from desktop paths; library scan and the history "exists"
  check adapt to SAF URIs (worker thread + `EXISTS_TTL` cache retained).
- **Retention:** personal data (history) is removable by the user (clear history = double
  confirmation, RN-06; clear cache, RF-24).