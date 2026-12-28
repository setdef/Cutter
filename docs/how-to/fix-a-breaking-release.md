# Fix a release that broke compatibility

In this guide, you put right a release that broke code depending on your project, under a version number meant for compatible changes. For example, `v0.4.1` rounds `invoice total` to cents, where `v0.4.0` kept every digit, and its changelog entry wasn't marked `**Breaking:**`, so Cutter released it as a patch. A project that depends on `~> 0.4.0` gets `0.4.1` at its next `bundle update`, and its code breaks.

A published release can't change, so you supersede it in three steps: release a patch that does again what `0.4.0` did, release the change again as `0.5.0`, and mark `0.4.1` in your changelog. [Semantic Versioning's FAQ](https://semver.org/#what-do-i-do-if-i-accidentally-release-a-backward-incompatible-change-as-a-minor-version) says to do the same.

The guide describes a repository's one project, released from trunk with no tag pushed, as Cutter does by default. Its trunk is `main`: where a command has that name, use your trunk's. [If you push tags yourself](#if-you-push-tags-yourself) and [A package of several](#a-package-of-several) say what changes for those.

## Before you start

- Find the commit that made the change, and the release it went out in. `git log v0.4.0..v0.4.1` lists the release's commits.
- Choose how to undo the change: revert its commit, or keep its code behind an option that stays off unless a user turns it on. A revert is shorter; an option lets users who want the change keep it until `0.5.0`.
- Check that no entry under `## [Unreleased]` in your changelog is marked `**Breaking:**` or sits under `### Removed`. With either, Cutter would make the next release `0.5.0`, and the patch would never exist. Hold such a change back, or revert it, until the patch is out.

## Release a patch that restores the old behavior

1. Revert the commit on trunk, such as `4f2a9c1`:

   ```sh
   git revert 4f2a9c1
   ```

   git stops with a conflict in `CHANGELOG.md`, because Cutter moved the change's entry under `## [0.4.1]` when it recorded the release. Keep the changelog as trunk has it:

   ```sh
   git checkout --ours CHANGELOG.md
   ```

2. Under `## [Unreleased]`, add an entry under `### Fixed` that says what works again, and which release broke it:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```markdown
   ### Fixed

   - `invoice total` keeps every digit again. 0.4.1 rounded it to cents, which broke code that relied on the digits.
   ```
   <!-- SPDX-SnippetEnd -->

   Leave the `## [0.4.1]` section as it is: it is the record of what `0.4.1` published.

3. Finish the revert, and push it to trunk:

   ```sh
   git add CHANGELOG.md
   git revert --continue
   git push origin HEAD:main
   ```

   With an option instead of a revert, commit the option, off unless a user turns it on, with the same entry, and push that.

4. Tag the revert's commit with the patch's version, and push the tag:

   ```sh
   git tag -a v0.4.2 -m "v0.4.2"
   git push origin v0.4.2
   ```

   The CI run for the tag releases `v0.4.2`, whatever happens to the runs for trunk. Without the tag, the change you land next could reach trunk before a run on the revert passes, and the next passing run would release `0.5.0` alone, with no `0.4.2` for projects that depend on `~> 0.4.0`. When your project lists [version files](../reference/release.md#version-files), write `0.4.2` into them in the revert's commit, since Cutter doesn't release a tag whose tree states another version.

## Release the change as breaking

1. Right after you push the tag, revert the revert, such as `9b03b55`:

   ```sh
   git revert 9b03b55
   ```

   If Cutter has recorded `0.4.2` by then, git stops on `CHANGELOG.md` again, since Cutter moved the `### Fixed` entry. Keep the changelog as trunk has it:

   ```sh
   git checkout --ours CHANGELOG.md
   ```

2. Add the change's entry, marked breaking, as the first entry should have been:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```markdown
   ### Changed

   - **Breaking:** `invoice total` rounds to cents, where it kept every digit before.
   ```
   <!-- SPDX-SnippetEnd -->

3. Finish the revert, and push it to trunk:

   ```sh
   git add CHANGELOG.md
   git revert --continue
   git push origin HEAD:main
   ```

   With an option, turn it on for everyone in this commit, with the same entry.

Cutter counts the tag `v0.4.2` as the release before this commit, whether or not its run has published it yet, so it releases the change as `0.5.0`. From 1.0.0 on, Cutter raises the major version for a breaking entry, so a fix of `1.4.1` would release `1.4.2` and then `2.0.0`: [How Cutter picks a version](../explanation/versions.md).

## Mark the broken release

In a separate commit, add `[YANKED]` to the broken release's heading in your changelog, as [Keep a Changelog](https://keepachangelog.com/en/1.1.0/#yanked) writes it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
## [0.4.1] - 2026-11-30 [YANKED]
```
<!-- SPDX-SnippetEnd -->

Change nothing else in the section. Cutter still reads the heading as the record of `0.4.1`, so no run records `0.4.1` again.

Tell the people who depend on your project wherever they hear of your releases, so that anyone who pinned `0.4.1` exactly moves to `0.4.2`. When your project is on npm, have npm warn whoever installs `0.4.1`, with [`npm deprecate`](https://docs.npmjs.com/cli/v11/commands/npm-deprecate):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
npm deprecate invoice@0.4.1 "Rounds totals to cents by mistake. Use 0.4.2."
```
<!-- SPDX-SnippetEnd -->

## If you push tags yourself

With [`release-without-tag`](../reference/release.md#release-without-tag) set to `false`, a run for trunk doesn't release, and you tag each release, as this guide does for `v0.4.2`. Push `v0.5.0` too, on a commit after the change lands again, with its version in your version files if you list any.

## A package of several

For a package of a repository of several [packages](../reference/release.md#packages), follow the same steps with the package's changelog and tags: `invoice/v0.4.2`, then `invoice/v0.5.0`. Cutter releases each package apart from the others, so another package's releases go on as before.

## What this guide doesn't cover

- **A release with a bug that leaves every interface as it was.** That's an ordinary bug: fix it on trunk with a `### Fixed` entry, as [Release a version](release.md) shows.
- **Taking a release back.** Cutter never moves or deletes a tag, and a tag's version is used up once you push it, so keep the broken release and supersede it as this guide does: [Why a release is a tag on a proven commit](../explanation/releases.md).
