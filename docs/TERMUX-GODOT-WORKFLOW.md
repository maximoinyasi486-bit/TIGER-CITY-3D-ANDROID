# TIGER CITY: Termux and Godot validation workflow

## Device constraints

The Android Termux device is ARM64 (aarch64), running Android 17 with Debian 13
(Trixie) under PRoot. The Debian repositories available in this environment
provide Godot 3 packages, not the project's required Godot 4.4.1 package.
Do not install Godot 3 for this project and do not download an x86_64 binary
onto the ARM64 device.

The phone currently has limited free storage and memory. Do not compile Godot
from source or download large unverified binaries on-device.

## Supported division of work

### Termux (local device)

- Edit project files and run lightweight Python/shell checks.
- Use Git on the isolated `termux/tiger-city-sync` branch.
- Let `scripts/tiger-city-auto-sync.sh` fetch and push changes on that branch.
- Keep generated logs, Godot cache, exports, and secrets out of Git.
- Never push directly to `main`.

### GitHub Actions (Godot 4.4.1 validation)

The workflow `.github/workflows/game-validation.yml` installs Godot 4.4.1
on a compatible GitHub-hosted Linux runner. It then runs resource-path checks,
GLB audits, regression tests, project import, gameplay smoke test, screenshot
capture, and screenshot integrity analysis.

The workflow is triggered by pushes to `main`, `feature/**`,
`autonomous/**`, and `termux/**`, and by pull requests targeting `main`.

## Verification status

Run 1277 (commit `065b590e0d4f4ba2c957b48556afd0db14d2a38a`) completed
successfully on 2026-12-14. All 20 steps in the validation job completed
successfully, including Godot 4.4.1 installation, project import, gameplay
smoke test, and visual audit artifact upload.

Run evidence:
https://github.com/maximoinyasi486-bit/TIGER-CITY-3D-ANDROID/actions/runs/49222030631

This verifies the tested commit on GitHub Actions. It does not mean Godot
4.4.1 is installed locally in Termux, does not verify the game on the Android
device, and does not constitute an Android APK export or device test.

## Safe operating procedure

1. Make changes in the local project on `termux/tiger-city-sync`.
2. Review `git status` and `git diff --check`.
3. Allow Auto-Sync to push the branch.
4. Wait for the GitHub Actions workflow to finish.
5. Inspect failed step logs and visual-audit artifacts before treating a
   change as verified.
6. Promote changes toward `main` only through a reviewed pull request after
   required validation succeeds.
