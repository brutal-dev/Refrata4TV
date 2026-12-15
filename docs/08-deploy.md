# 08 — Deploy / DevOps (Refrata4TV)

> **Status:** step 8 (`sdlc-devops`) — **CLOSED (user approval 2026-12-15).** Pipeline defined and every stage that is
> verifiable in this environment executed green locally; the Android build/publish stages are
> **gated** until the S0.1 toolchain + fork keystore exist (adjusted scope, same pattern as steps
> 4/5/6 — see §10). **No deploy or production action has been performed** (skill step 7); this
> document defines how publishing, reverting and monitoring work.
> **Read before:** `docs/03-arquitetura.md`, `docs/06-testes.md`, `docs/07-seguranca.md`.
> **Language:** documentation prose is English; pt-BR UI literals appear in code spans.

## 1. What "deploy" means for this project

Refrata4TV is an **Android TV app**, not a service:

- **Distribution = sideloaded APK** (RN-07: *no store submission in v1*). There is no app-store
  pipeline, no server, no database, no inbound HTTP surface (architecture §4: "no inbound API").
- Consequently **HTTPS endpoints, CDN/WAF, health-check probes and rate limiting for inbound
  traffic are N/A** — there is nothing listening. Outbound traffic (integrations) is HTTPS-enforced
  inside the app (`docs/07-seguranca.md` §8).
- "Deploy" therefore = **produce a signed APK and make it available to sideload** (manually now,
  via GitHub Releases once the toolchain lands). "Monitoring" = **pipeline/release health**, not
  user telemetry: the app ships **zero telemetry/analytics/crash-reporting** (RNF-10, LGPD; step-7
  §6 grep 0 hits), so user-side monitoring is deliberately absent.

## 2. Pipeline

| Workflow | Trigger | Stages |
|---|---|---|
| `.github/workflows/ci.yml` | push `main`, PR, and `workflow_call` | lint baseline gate → pytest → `pip-audit` → secrets scan |
| `.github/workflows/release.yml` | tag `v*` | CI checks → (gated) signed APK build → GitHub Release + `SHA256SUMS.txt` |

- **CI validates only; it publishes nothing.** Releases are cut by tag and (until S0.1) manually.
- **Gates:** `release.yml` build/publish run only while the repo variable `ANDROID_BUILD_ENABLED`
  is `true`. It stays OFF until S0.1 (Qt for Android / python-for-android, JDK 17, Android SDK,
  Gradle 8.x) and the fork signing keystore secrets exist (`docs/04-backend.md` §5, RN-05). A tag
  before that runs CI validation only.
- Stage commands (all green locally, 2026-12-15): `python tools/lint_gate.py`, `python -m pytest -q`
  (53 tests), `pip-audit -r requirements.txt` (clean), secrets grep (0 hits).

### 2.1 Lint baseline (step-8 decision — `docs/06-testes.md` §7 deferred it here)

`ruff` over `src/` reports **224 legacy findings across 33 files** (upstream debt; the S0.1/S1
cleanup slice reworks or removes most of them). Decision:

- **`tests/` is strict** — zero findings enforced (this fork's own code).
- **`src/` legacy is tolerated up to a per-file budget** committed at `tools/lint_baseline.json`;
  any NEW finding (count grows, new file, new rule) fails the gate (`tools/lint_gate.py`).
- This is the repo's existing **baseline-diff** practice (qmllint, `docs/05-frontend.md` §7):
  compare raw counts to a committed baseline, never raw totals. Legacy QA findings were **not**
  "fixed" by editing tests or source.
- After a cleanup slice pays down debt, regenerate with `python tools/lint_gate.py --write` so the
  budget only ever shrinks.

## 3. Environments, secrets & costs

- **Provider:** GitHub (repo `brutal-dev/Refrata4TV`), GitHub Actions + GitHub Releases.
- **Secrets live in the provider vault (Actions secrets), never in the repo** (RNF-10; step-7 §6
  scanned tree + history = 0 hits). Reserved names for the APK signing stage (RN-05 fork key):
  `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `ANDROID_STORE_PASSWORD`.
  The **upstream** Ed25519 key / keystore is never used or stored (RN-05, ADR-0005).
- **Repo variable gate:** `ANDROID_BUILD_ENABLED` (Actions variables) — OFF until S0.1.
- **API keys** (OpenSubtitles) stay per-user via env / git-ignored `_keys.py` (ADR-0004), not CI.
- **Costs before creating resources (skill step 4):** GitHub Actions free tier (public repo) +
  GitHub Releases artifact storage. **No server, no database, no CDN/WAF, no cloud VM** → marginal
  infra cost ≈ $0. Nothing paid is created by this step; only repo variables/secrets (free) are
  reserved for S0.1.

## 4. Publish

**Now (manual sideload, until S0.1):**
1. Build the APK once the toolchain recipe exists (`docs/04-backend.md` §5): `packaging/android`
   Gradle `assembleRelease`.
2. Sign with the **fork** keystore (secrets above); verify signature; never the upstream key.
3. Sideload: `adb install -r refrata4tv.apk` on the TV/AVD (QA script M-01).
4. Optionally attach the APK + `SHA256SUMS.txt` to a GitHub Release for distribution.

**Automated (once `ANDROID_BUILD_ENABLED=true`):** tag `vX.Y.Z` → `release.yml` runs CI, builds the
signed APK, and publishes a GitHub Release with the APK + checksums. **A human confirms before any
release** (skill step 7); CI never publishes on its own.

## 5. Rollback

- **APK rollback:** reinstall the previous signed APK. Release artifacts (APK + checksums) are
  retained in GitHub Releases; sideloading an older tag's APK restores the prior build.
- **Code rollback:** `git revert` the offending commit(s) on `main` and re-run CI (green required);
  the next tag rebuilds from the reverted state.
- **Rehearsal:** with no APK yet, rollback is a documented procedure + a rehearsal plan executed at
  the first real release (sideload previous tag's APK, confirm install + launch). Honest status:
  rehearsed-once-toolchain-exists (§10).

## 6. Monitoring

- **Pipeline health:** CI runs on every push/PR; **branch protection** on `main` should require the
  `checks` job green before merge (repo setting — recommended, documented here). GitHub workflow
  failure notifications (email/Slack via repo settings) give active alerting on red builds.
- **Release integrity:** published checksums (`SHA256SUMS.txt`) let sideloaders verify the APK.
- **No user-side monitoring by design:** zero telemetry/analytics/crash-reporting (RNF-10, LGPD).
  App logs are local-only (`docs/07-seguranca.md` §8). "Active monitoring" = CI + release checks,
  not device telemetry.

## 7. HTTPS / abuse / logs / backup

- **Inbound HTTPS / WAF / CDN / health check:** N/A (no inbound server, §1).
- **Outbound:** HTTPS enforced in-app (subtitle download link, PyPI host-pin, GitHub API);
  timeouts/size caps per step-7 §8.
- **Logs:** local files/console only; may contain media paths (personal data) — on-device (LGPD).
- **Backup:** the git remote (GitHub) is the source of truth; release artifacts retained in
  Releases. User settings/history live device-local and are **not** backed up by us (LGPD).

## 8. Confirm-before-deploy

No deploy/production action is performed by this step. Cutting a release, flipping
`ANDROID_BUILD_ENABLED`, or adding secrets/variables are **human-confirmed** actions (skill step 7).

## 9. Traceability

| Skill step | Where |
|---|---|
| 1 type-of-project assessment | §1 (TV sideload, no server) |
| 2 pipeline (lint/tests/deps/build/publish) | §2 + workflows |
| 3 environments + secrets vault | §3 |
| 4 simplest infra + costs | §3 (≈$0, free tier) |
| 5 rollback + backup + restore | §5, §7 |
| 6 HTTPS/abuse/logs/health/alerts | §1, §6, §7 |
| 7 confirm before deploy | §8 |

## 10. Exit-criteria mapping (honest — adjusted scope)

| Criterion (skill) | Status here |
|---|---|
| "Deploy repetível a partir do repositório" | **Partially met — gated by necessity.** CI + release pipeline defined in-repo; every verifiable stage executed green locally (lint gate, 53 tests, pip-audit, secrets scan). The Android build/publish stages are a gated template that activates at S0.1 (toolchain + keystore), per `docs/04-backend.md` §5. |
| "rollback testado" | **Procedure + rehearsal plan documented (§5);** an APK rollback cannot be rehearsed until a build exists (S0.1). Code rollback = revert + CI green. |
| "monitoramento ativo" | **CI checks + workflow-failure notifications + release checksums (§6);** branch protection recommended. User-side monitoring intentionally absent (zero telemetry, RNF-10/LGPD). |

- [x] User acceptance of the step-8 adjusted scope (2026-12-15): gated build/publish until S0.1;
  rollback rehearsal at first release; monitoring = pipeline health only.