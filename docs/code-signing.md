# Free code signing (SignPath Foundation)

Without trusted signing, Windows shows the SmartScreen blue warning ("Windows protected your PC")
and browsers distrust the download. **Open source** projects can receive a signing certificate for
free from the [SignPath Foundation](https://signpath.org). The certificate is in the foundation's
name, and the project signs through SignPath's service from the GitHub Actions build.

## Requirements (summary; check the current list at signpath.org)

- OSI-approved license: Refrata uses **GPL-3.0** ([LICENSE](../LICENSE));
- public and maintained code: <https://github.com/LucsLabsStudios/refrata>;
- signed binaries come from an **automated build** of the public code
  ([.github/workflows/build.yml](../.github/workflows/build.yml)), not a personal machine;
- a **signing policy** published on the project site ("Code signing" section at
  <https://refrata.vercel.app/#seguranca>);
- two-factor authentication (2FA) on the GitHub accounts of whoever can publish;
- no malware, adware or extra software installation.

## Step by step

1. Enable 2FA on the GitHub account (Settings › Password and authentication).
2. Fill the form at <https://signpath.org/apply> with:
   - name: Refrata · repository: `https://github.com/LucsLabsStudios/refrata`;
   - site: `https://refrata.vercel.app`;
   - description: media player for Windows built on libVLC;
   - artifacts: `Refrata.exe`, `Refrata-Setup-<version>.exe` (Inno Setup) and the uninstaller.
3. After approval, SignPath sends the organization and project IDs. Install the **SignPath** app on
   the GitHub repository and create the repository secret `SIGNPATH_API_TOKEN` and the variable
   `SIGNPATH_ORGANIZATION_ID`.
4. Uncomment the "Sign with SignPath" step in `.github/workflows/build.yml` (it uses the official
   action `signpath/github-action-submit-signing-request`).
5. From then on, releases use the signed files the workflow produces, instead of locally built ones.

## Meanwhile

- The app works normally; only the warnings on first download and install appear.
- The site explains how to pass the warning ("More info" › "Run anyway").
- Updates made by the app itself check the **SHA-256** published on the release before installing
  anything.