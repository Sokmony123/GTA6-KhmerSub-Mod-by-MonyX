# Publishing updates

This repository contains mod source and build tools only. Never add the game's archives, extracted dialogue, translation memory, private CSV/TSV files, runtime captures, or logs.

For every source update, keep GitHub as the checkpoint before local edits:

1. Check that the working tree is clean and `main` is synchronized with `origin/main`. Push any existing local commits first; do not start another code change while the previous one is still only local.
2. Edit the files under `mod/`, `tools/`, or the project documentation.
3. Review the changed file list and diff. Keep generated `khmer_*.tsv` files out of Git.
4. Commit the reviewed change and push `main` before beginning another update.

For a new release:

1. Update the version in `mod/KhmerSubs/manifest.ini` and add a matching entry to `CHANGELOG.md`.
2. Rebuild `release-assets/KhmerSubs-vX.Y.Z.zip` from `mod/KhmerSubs/`. The ZIP must not contain translation tables or game text.
3. Push the release commit, create and push a matching version tag, then publish the GitHub release with installation steps and the tested launcher/game build.
4. Attach the install ZIP to the release when the GitHub upload control is available. Until it is attached, point users to GitHub's source ZIP and make the folder-copy steps explicit.
