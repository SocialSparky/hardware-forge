# Releasing

Releases are published automatically from `CHANGELOG.md` by `.github/workflows/release.yml`.

1. Keep adding to the top section while you work. While its heading says `## [vX.Y.Z] - Unreleased`, pushes don't create a release, and `app/VERSION` says `X.Y.Z-dev`.
2. When you're ready, change the heading to a date, for example `## [v1.6.0] - 2026-12-11`, set `app/VERSION` to `1.6.0`, then commit and push.
3. GitHub tags that commit (`v1.6.0`) and publishes it as the **Latest** release, using that section of the changelog as the notes. You can watch it run under the repo's **Actions** tab.
4. For the next round of work, add a new `## [v1.6.1] - Unreleased` (or `v1.7.0`) heading above it, and set `app/VERSION` to `1.6.1-dev`.

`app/VERSION` is the version shown in the page header. `tools/check_version.py` checks that it matches the changelog's top heading; it runs on every pull request and before each release, so a mismatch stops the release.

Only the top version in the changelog is checked, and a version that already has a release is never published twice.

## Docker image

Each release also builds the Docker image and publishes it as `ghcr.io/socialsparky/hardware-forge:<version>` and `:latest` (`.github/workflows/docker.yml`). To publish one by hand, for example the current version: **Actions → Publish Docker image → Run workflow**.

The first time, GitHub makes the package private. Open your GitHub profile → **Packages → hardware-forge → Package settings → Change visibility → Public** so anyone can pull it.
