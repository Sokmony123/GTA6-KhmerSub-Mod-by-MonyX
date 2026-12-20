# Publishing updates

This repository contains mod source and build tools only. Never add the game's archives, extracted dialogue, translation memory, private CSV/TSV files, runtime captures, or logs.

For a source update:

1. Edit the files under `mod/`, `tools/`, or the project documentation.
2. Check the staged file list and diff before committing. Keep generated `khmer_*.tsv` files out of Git.
3. Commit the source change and push the `main` branch after the GitHub remote is configured.

For a new release:

1. Update the version in `mod/KhmerSubs/manifest.ini` and add a matching entry to `CHANGELOG.md`.
2. Rebuild `release-assets/KhmerSubs-v1.0-beta.zip` from `mod/KhmerSubs/`. The ZIP must not contain translation tables or game text.
3. Attach the ZIP to a GitHub release and state the tested launcher/game build in the release notes.
