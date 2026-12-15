# 07 — Security (Refrata4TV)

> **Status:** report complete (2026-12-14); observations resolved per user decision (2026-12-15):
> two **high** findings (SEC-01, SEC-02) fixed + retested; **OBS-01 fixed** (yt-dlp self-update now
> defaults OFF + guard test); **OBS-02 accepted** (gated test stand-ins); **OBS-03 partial**
> (desktop-only deps removed; module removal = S0.1/S1 slice, worklist in `docs/04-backend.md`
> §5.4); OBS-04 tracked post-v1. Device-dependent verification (cast LAN, SAF, APK signing,
> on-device malicious media) is deferred with implementation/toolchain and covered by the step-6
> manual scripts (M-10…M-13).
> **This is an AI-assisted code review, not a professional penetration test.** A pentest is
> recommended before any public release (v1 is sideloaded, which limits exposure — user decision).
> **Read before:** `docs/03-arquitetura.md` §4–§6 (contracts, STRIDE, LGPD), `docs/01-requisitos.md`
> (RNF-10, RN-05), `docs/06-testes.md` (matrix + M scripts).

## 1. Scope & method

Reviewed at **repo/code level** on branch `android-tv-app` (the only environment authorized here):

1. **Threat-model verification** — every STRIDE mitigation of `docs/03-arquitetura.md` §5 checked
   against the code (§3 below).
2. **OWASP Top 10 (2021)** review with the skill priorities (access control, authn/session,
   injection, configuration, cryptography) — mapping in §4.
3. **Dependencies** — `pip-audit` (OSV) over `requirements.txt` pins (§5).
4. **Secrets** — working tree + full git history scan (§6).
5. **Malicious input** — hostile-input tests executed locally (authorized environment; no third
   parties, no destructive/DoS testing beyond local bounds) — 52 pytest tests green (§7).
6. **Limits & logs** — outbound headers/timeouts/size caps, logging destinations (§8).

Out of inbound scope by design: **the app has no server** — no `QTcpServer`/HTTP listener exists; the
only sockets are an internal `socketpair` (engine ↔ libVLC notification), `fastlaunch.py` AF_UNIX
(desktop single-instance; reworked for Android lifecycle) and `single.py` **QLocalServer** (per-user
pipe, `UserAccessOption`). CORS/headers/rate-limiting for inbound API: **N/A** (no inbound API —
architecture §4).

## 2. Findings

| ID | Severity | Status | Finding |
|---|---|---|---|
| **SEC-01** | **High** | **FIXED + retested** (`__main__.py`, guard test) | Updater startup egress to upstream GitHub |
| **SEC-02** | **High** | **FIXED + retested** (`requirements.txt`, pip-audit clean) | Pillow 12.2.0 — 67 known vulnerabilities |
| SEC-03 | Low | tracked — resolves with the OBS-03 cleanup slice (S0.1/S1) | `app.py` `reveal()` Windows branch builds a string command |
| OBS-01 | Observation (residual risk) | **FIXED 2026-12-15** (default OFF + guard test) | yt-dlp self-update piggybacked on stream play, default ON |
| OBS-02 | Observation (residual risk) | **ACCEPTED** (gated test stand-ins; not user-settable on Android) | env-var overrides (`*_URL`, `REFRATA_UPDATE_PUBKEY`) |
| OBS-03 | Observation (tracked) | **PARTIAL 2026-12-15** — deps removed; module removal = S0.1/S1 slice (`docs/04-backend.md` §5.4 worklist) | desktop-only modules with network/lifecycle surface still in tree |
| OBS-04 | Observation (tracked) | open — S5 (post-v1) | upstream Ed25519 public key hardcoded; not constant-time (verify-only) |

### SEC-01 — Updater phoned the upstream GitHub API at startup (High)

- **Evidence:** `__main__.py:539` called `parts.updater.start()` at boot; `updater.py:167-175`
  gates only on the `autoUpdate` setting — **default `True`** (`updater.py:155`) — so a background
  check to `https://api.github.com/repos/LucsLabsStudios/refrata/releases/latest` fired ~6 s after
  launch (max every 12 h). `autoUpdate` is not even in `settings.DEFAULTS`.
- **Violates:** RF-26 (updater deferred to post-v1; v1 "Updates" card = releases link/placeholder),
  RNF-10 (egress only to **user-initiated** third parties; zero telemetry), `docs/03-arquitetura.md`
  §2.1 ("Deferred (post-v1) … **feature disabled until post-v1**") and §4 ("No integration runs at
  startup") — plus RN-05/ADR-0005: the fork must never check the **upstream** repo/key.
- **Fix:** the startup call is disabled in `__main__.py` with a decision note; regression guard
  `tests/test_tv_guards.py::test_updater_not_started_at_boot` fails if an active (non-comment)
  `updater.start(` call returns. Manual `checkNow()` (explicit user action) and the update banner
  remain code-only; the TV "Updates" card becomes a releases link in S4. **Re-enable post-v1 only
  with the fork's repo + Ed25519 key** (ADR-0005).
- **Retest:** guard test green; no active `updater.start(` in `__main__.py`.

### SEC-02 — Pillow 12.2.0 with 67 known vulnerabilities (High)

- **Evidence:** `pip-audit -r requirements.txt` (OSV): **67 vulnerabilities in 1 package**
  (PYSEC-2026-*, CVE-2026-*, GHSA-78g4-xqwv-q3g8), all with fixes ≤ **13.0.0**. All other pins
  (PySide6 6.8.1, python-vlc 3.0.21203, yt-dlp 2026.12.6, jeepney, winrt-*) reported **none**.
- **Exposure:** Pillow parses library media (animated GIF clips — `clips.py`; thumbnails) — files
  that arrive via SAF/library are **untrusted input** (STRIDE Tampering/DoS).
- **Fix:** `requirements.txt` bumped `Pillow==12.2.0 → 13.0.0` (comment records the audit);
  `docs/03-arquitetura.md` §1.1 version table synced.
- **Retest:** `pip-audit -r requirements.txt` → **"No known vulnerabilities found"** (exit 0);
  regression: 52 pytest tests green (Pillow not imported by tests — bump is isolation-safe).
- **Follow-up (stage 8):** wire `pip-audit` into CI so pin rot is caught automatically.

### SEC-03 — `reveal()` builds a Windows command string (Low, desktop-only)

- **Evidence:** `app.py:166` — `subprocess.Popen(f'explorer /select,"{os.path.normpath(path)}"')`
  (string form; the comment explains the Explorer two-argument quirk). A path containing `"` could
  in principle break out of the quotes.
- **Why Low:** the branch only runs on `PLATFORM == "windows"` (the TV build never takes it —
  Android falls to the D-Bus/`QDesktopServices` branch); **Windows forbids `"` in file names**, so
  the breakout is not reachable from real files. All other `subprocess` uses are list-form
  (`vlcpath`, `assoc`, `reopen` — the latter desktop-only, removal tracked).
- **Fix:** none now — `app.py`'s desktop helpers are slated for the desktop-only cleanup
  (step-4 handoff §5.4 / architecture §2.1 Remove list). If any part is kept, use list-form.

### OBS-01 — yt-dlp self-update defaults ON (residual risk — user acceptance)

`__main__.py:275` wires `ytdlp.allowed` to `settings.value("autoUpdate", True)`; the key is not in
`DEFAULTS`, so the switch is **on by default**. The PyPI check fires **only inside a user-initiated
stream play** (`websites.py:75` `check_soon`, ≤1/day; `:80` forced retry after a failure), with
strong mitigations: HTTPS + **PyPI host pinning** (`ytdlp.py:137-145`), SHA-256 wheel verification,
40 MB cap, `yt_dlp/`-only extraction, newer-version check. It matches the architecture §4 contract
(trigger: explicit stream play) — but RNF-10's "user-initiated" wording is arguably stricter (the
user initiated the *stream*, not the *PyPI check*). **Resolved 2026-12-15 (user decision: fix):**
the default is now **OFF** — `ytdlp.allowed` reads `settings.value("autoUpdate", False)`, so the
PyPI check runs only when the user explicitly enables auto-update (the TV "Updates" card, S4, can
expose the toggle). Guard test: `test_ytdlp_self_update_defaults_off`.

### OBS-02 — Environment-variable overrides (residual risk — user acceptance)

`REFRATA_OPENSUBTITLES_URL` / `REFRATA_PYPI_URL` redirect endpoints and relax the HTTPS check
(`subsearch.py:25,114`; `ytdlp.py:50,144`); `REFRATA_UPDATE_PUBKEY` replaces the update key but is
gated by `REFRATA_E2E_TMP` (`updater.py:49-50`). These are test stand-ins; on Android the app
process env is not user-settable. Accepted pattern; keep gated.

### OBS-03 — Desktop-only modules with surface still in the tree (tracked)

`aisubs.py` (Whisper model download, timeout 30 — out of TV scope per A7), `fastlaunch.py`
(AF_UNIX single-instance), `mpris`/`mediakeys`/`assoc`/`reopen`/`hdroutput`/`quicklook`/`tray`:
**partial resolution 2026-12-15** — the desktop-only dependency lines (`jeepney`, `winrt-*`) are
out of `requirements.txt`. The full module/QML removal is the **S0.1/S1 cleanup slice**: those
files (`__main__.py`, `ui/*.qml`) are reworked there anyway and removal is build-verifiable; the
complete worklist (reference graph mapped 2026-12-15) is in `docs/04-backend.md` §5.4. Blind
removal without build verification was rejected as silent-breakage risk (the wiring reaches
`engine.py`/`settings.py`/`app.py` too). Until the slice lands, TV packaging (S0.1) must not
include these modules.

### OBS-04 — Update crypto specifics (tracked — post-v1/S5)

`UPDATE_PUBLIC_KEY` is the **upstream** public key (public material — not a secret); the fork must
ship its **own** key (RN-05/ADR-0005) before any v1+ updater work. `ed25519.py` is not
constant-time — acceptable per its docstring (signing is maintainer-side; the app only verifies),
and `verify()` validates lengths, point decompression and `s < L` before the equation check.
Known-answer vectors now cover it (§7).

## 3. STRIDE mitigation verification (architecture §5)

| STRIDE | Mitigation (claimed) | Verified | Status |
|---|---|---|---|
| **S**poofing | Cast LAN-only + user-initiated; updates Ed25519+SHA-256 before install | Discovery starts only "when looking" (`engine.py:609,743-780`); `updater` verifies signature+SHA-256 before install (docstring/flow) — but **SEC-01 disabled startup egress**; fork key pending (OBS-04) | verified (code) · device: M-10 |
| **T**ampering | Settings `_valid`/`_clean`; history damaged-file set-aside; resolver failures recoverable | Validation tested (step 4/6); `history.py:88-96` set-aside path; `websites.py:78-82` retry-then-raise → error state (RF-23); APK signing = stage 8 | verified |
| **R**epudiation | n/a for v1 (no transactions) | — | n/a (documented) |
| **I**nfo disclosure | No telemetry; app-private storage; keys env/git-ignored; explicit-action egress; cast LAN | Telemetry grep: **0 hits** (§6); `REFRATA_DATA` contract tested; `_keys.py` absent+ignored (§6); egress map §8; **SEC-01 fixed the one non-user-initiated egress** | verified |
| **D**enial of service | RECENT=300, VISIBLE=40, paged history (150), `EXISTS_TTL`, buffering presets | Confirmed: `settings.py:263,310,311` (300/40/120 s); paging in `HistoryPageModel`; size caps: playlist 16 MiB, subtitle 8 MiB, wheel 40 MiB, subparse 16 MiB/200k cues — oversized playlist **tested** (§7) | verified |
| **E**levation of privilege | Android sandbox; minimal permissions; SAF grants | Manifest: `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK` only; **no broad storage permission**; only `TvActivity` exported (launcher requirement); `allowBackup=false` tested | verified |

## 4. OWASP Top 10 (2021) mapping

| Category | Status for this app |
|---|---|
| A01 Broken Access Control | N/A-minimal: no accounts/roles; Android sandbox + SAF user grants; exported surface = `TvActivity` only; `allowBackup=false` (tested) |
| A02 Cryptographic Failures | Outbound TLS enforced (subtitle download link must be HTTPS unless test override; PyPI host-pinned HTTPS; GitHub API https); Ed25519+SHA-256 update path (post-v1); **0 secrets** (§6); keys via env/git-ignored `_keys.py` |
| A03 Injection | SQL: all history queries parameterized (`?`), user text reaches `instr(key, ?)` args only — **hostile payload tested** (§7); no `shell=True` anywhere; subprocess list-form (exception SEC-03, desktop-only, unreachable quote breakout); XSPF **DTD/entities rejected** (tested); subtitle tags stripped at parse (tested); download filename sanitized (`[\\/:*?"<>|]` → `_`) |
| A04 Insecure Design | STRIDE table implemented (§3); explicit-action-only integrations; no inbound surface (§1) |
| A05 Security Misconfiguration | Manifest minimal (§3); test overrides env-gated (OBS-02); **SEC-01** (updater not disabled as documented) — fixed; pins audited (§5) |
| A06 Vulnerable Components | **SEC-02 fixed** (Pillow 13.0.0, pip-audit clean); all pins re-audited clean; CI wiring = stage 8; yt-dlp self-update keeps site resolvers current (OBS-01 default-ON flagged) |
| A07 AuthN Failures | N/A (no authentication in the app) |
| A08 Software & Data Integrity Failures | Update signature+SHA-256 (code verified; post-v1 with fork key); yt-dlp wheel SHA-256 + host pinning (**refusal tested** §7); history/settings validation tested; APK signing = stage 8 |
| A09 Logging & Monitoring Failures | Logs are **local-only** (`trace.py` env-gated file; `nativelog.py` local file; errors → local status/print) — no log egress; personal data (paths) stays on-device (LGPD §7 of requirements) |
| A10 SSRF | N/A: no inbound server; outbound URLs are constants or env-gated test stand-ins; user-controlled URLs are the product's purpose (stream play) and go through the pinned/https-guarded paths |

Skill priorities: **access control** — sandbox/SAF/minimal manifest (verified); **authn/session** —
N/A; **injection** — verified + tested (§3/§7); **configuration** — manifest/settings/keys verified
(SEC-01 fixed); **cryptography** — vectors restored, TLS/host pinning, 0 secrets (§6/§7).

## 5. Dependencies (pip-audit / OSV, 2026-12-14)

| Package | Pin | Result |
|---|---|---|
| PySide6 | 6.8.1 | no known vulnerabilities |
| python-vlc | 3.0.21203 | no known vulnerabilities |
| yt-dlp | 2026.12.6 | no known vulnerabilities |
| jeepney (linux marker) | 0.9.0 | no known vulnerabilities |
| winrt-* (win32 markers) | 4.1.0 / 4!10.0.28000.2957 | no known vulnerabilities |
| **Pillow** | **12.2.0 → 13.0.0** | **67 vulns in 12.2.0 (SEC-02) → clean at 13.0.0** |

Retest evidence: `uv tool run pip-audit -r requirements.txt` → "No known vulnerabilities found"
(exit 0) after the bump. Note: `pip-audit` covers published advisories only; a fresh advisory after
this date is stage-8 CI's job.

## 6. Secrets (RNF-10: 0 in repo or docs)

- **Working tree:** `git grep -I -n -E "BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{16,}|github_pat_|
  AKIA[0-9A-Z]{12,}|sk-[A-Za-z0-9]{20,}|xox[baprs]-…"` over HEAD → **0 hits**.
- **Full history:** `git log --all -G` with the same high-confidence patterns → **0 hits**.
- `_keys.py`: **absent**, git-ignored (`/src/refrata/_keys.py`), untracked (`git ls-files` empty);
  `subsearch.api_key()` reads env `REFRATA_OPENSUBTITLES_KEY` or the ignored file, feature hidden
  without a key. `tools/` (release/sign/update-key scripts) carry no private material.
- The only key-like constant is the **public** upstream Ed25519 key (OBS-04) — public material.
- **Telemetry/analytics/crash-reporting:** grep `telemetry|analytics|sentry|crashreport|bugsnag|
  firebase` over `src/refrata` → **0 hits** (RNF-10 "0 telemetry" verified at code level).
- Limits of the scan: high-confidence patterns, not an entropy analysis; the definitive secret
  hygiene gate (pre-commit + CI) is stage 8.

## 7. Malicious-input testing (authorized local environment)

Executed via the step-4/6 suite — **52 tests green** (2026-12-14), hostile-input coverage:

- XSPF with `<!DOCTYPE`/`<!ENTITY` (billion laughs) → rejected (`test_xspf_rejects_dtd`).
- Oversized playlist (17 MiB > 16 MiB cap) → rejected, not read whole (**new**, `test_tv_guards`).
- SQL injection payload as history title → stored verbatim as data; table intact; searchable
  (**new**, `test_tv_guards`).
- Updater startup guard → no active `updater.start(` (**new**, `test_tv_guards`).
- yt-dlp fetch address rules → non-HTTPS and non-PyPI hosts refused before any network call
  (**new**, `test_tv_guards`).
- Ed25519 **RFC 8032 known-answer vectors** (4 vectors × sign/verify/public-key) + tampering:
  flipped bit, other message, wrong key, bad lengths → all fail verification (**restored** from the
  upstream suite deleted with `tests/` on this branch; upstream e34611e, GPL-3.0 © LucsLabs
  Studios; known-answer matters because a self-consistent bug would pass a round trip).
- Hostile subtitle files: tag/override stripping, size/count bounds, encoding fallbacks
  (`test_subparse`); invalid settings/history rows normalized (`test_settings_validation`);
  UNC/network-path playlist filter (`test_playlists`).

Device-side malicious input (crafted media via SAF, hostile LAN cast devices) → M-10/M-12/M-13 and
stage 6 device runs; not executable here.

## 8. Limits, headers & logs (outbound only)

- **Timeouts:** OpenSubtitles 15 s (search) / 20 s (download); PyPI 30 s; Whisper model 30 s
  (out of TV scope, OBS-03); updater 15 s transfer timeout; `ldconfig` 5 s.
- **Size caps:** playlist 16 MiB; subtitle download 8 MiB (`MAX_SUBTITLE`, read-then-check);
  yt-dlp wheel 40 MiB; subparse 16 MiB / 200k cues; history paging 150; RECENT 300 / VISIBLE 40.
- **Headers/UA:** `Refrata v<version>` (OpenSubtitles), `Refrata/<version> (+repo URL)` (yt-dlp/
  PyPI), `Accept: application/vnd.github+json` (updater). No credentials in URLs; API key only in
  the `Api-Key` header.
- **Rate limiting:** none inbound (no server); outbound self-limits: updater ≤1/12 h, yt-dlp
  check ≤1/day (+1 h retry after failure), subtitle search one-request-at-a-time (`_run` guard).
- **Logs:** local files/console only (`trace.py` behind `REFRATA_TRACE`, `nativelog.py` local);
  error statuses are user-visible strings, not egress. Log content may include media paths
  (personal data) — on-device only, consistent with the LGPD table.

## 9. Residual risks (need user acceptance — exit criterion)

1. ~~OBS-01~~ — **resolved 2026-12-15:** default OFF + guard test (`test_ytdlp_self_update_defaults_off`).
2. **OBS-02** — env-var test overrides — **accepted** (gated, not user-settable on Android).
3. **OBS-03** — desktop-only modules until the S0.1/S1 cleanup slice (worklist:
   `docs/04-backend.md` §5.4); deps already out of `requirements.txt`; TV packaging must exclude
   the modules meanwhile.
4. **OBS-04** — upstream update key until the fork key exists (post-v1, S5; RN-05/ADR-0005).
5. **Deferred verification** — cast LAN behavior, SAF handling, APK signing, on-device malicious
   media, RNF-11 crash-free sessions: pending implementation + toolchain (M-10…M-13, step 6).
6. **AI review ≠ pentest** — professional pentest recommended before public release.

## 10. Exit-criteria mapping (honest)

| Criterion (skill) | Status |
|---|---|
| "Nenhuma falha alta ou crítica aberta; correções retestadas" | **Met for the reviewable scope:** SEC-01 and SEC-02 (both High) fixed and retested (§2); SEC-03 Low open with rationale (desktop-only, unreachable breakout, cleanup tracked); no critical finding. |
| "Riscos restantes aceitos pelo usuário" | OBS-01 fixed; OBS-02 resolved as accepted; OBS-03/04 + deferred device verification (items 4–6 of §9) still need the user's acceptance at step-7 closure. |

- [ ] User acceptance of step 7 (residual risks §9 items 4–6 + SEC-03 disposition via the cleanup
  slice) — pending.
