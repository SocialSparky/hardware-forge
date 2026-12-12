# Notes for AI assistants working on Hardware Forge

Read CONTRIBUTING.md first: it covers the generator format, the echo tags the app reads, the 2D drawings and the checker. These are the extras for working sessions with the maintainer.

- **Tools:** use the OpenSCAD nightly pinned in the Dockerfile (OPENSCAD_TAG) and the pinned BOSL2_REF. Never trust results from an older OpenSCAD (2021.01 renders some parts differently).
- **If the nightly can't be installed** (cloud sandboxes often can't reach files.openscad.org or Docker Hub), use GitHub Actions instead: push your work to a branch, open a pull request, and read the "Check generators" run (`gh run list`, then `gh run view <id> --log`). It renders every generator in the real Docker image. Merge to main only after it passes. A local older OpenSCAD is fine for quick syntax checks and screenshots, but not for deciding a part is correct.
- **Checks:** run `tools/check_generators.py --only <file> --overhangs` on everything you change. Also check how the part works (screw access, fit, how it hangs or assembles), not only that it renders.
- **Changelog:** every change goes in CHANGELOG.md under the top heading. Dating that heading and pushing publishes a GitHub release and the Docker image (RELEASING.md). Patch versions are for fixes, minor versions for features. Keep `app/VERSION` in step (`X.Y.Z-dev` while Unreleased, `X.Y.Z` once dated); `tools/check_version.py` enforces it.
- **Browser cache:** bump the `?v=` on box_designer.js in index.html whenever that file changes.
- **Conventions:** metric first, inch sizes always included (the maintainer uses 1/4-20 a lot). No supports. Split & fold bolts with a washer for printed screws. A 2D drawing for every generator. Text, icons and logos wherever there's text. Never shadow BOSL2 names.
- **Working style:** keep replies short. Batch the changes and deliver once per session. Screenshots only for new or changed drawings.
- **Privacy:** keep personal paths out of the repo (.env, output/ and library/ are git-ignored).
