# How to fix a release that broke compatibility

This guide shows you what to do when a release breaks code that depends on your project, and its version number said that it wouldn't. For example, 0.4.1 rounds totals that 0.4.0 left alone, and its changelog entry wasn't marked `**Breaking:**`. Everyone who allows 0.4.x gets it.

You can't take 0.4.1 back. You release a version that works as 0.4.0 did, and then release the change again under a number that says it breaks something. [Semantic Versioning](https://semver.org/#what-do-i-do-if-i-accidentally-release-a-backward-incompatible-change-as-a-minor-version) recommends the same.

## Release a version that works as before

1. Revert the commit that made the change:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git pull
   git revert 4f2a9c1
   ```
   <!-- SPDX-SnippetEnd -->

   git stops at `CHANGELOG.md`, because Cutter has moved the entry since. Keep the changelog as it is on trunk:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git checkout --ours CHANGELOG.md
   ```
   <!-- SPDX-SnippetEnd -->

2. Add an entry that says what works again:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```markdown
   ## [Unreleased]

   ### Fixed

   - `Invoice.total` keeps every digit again. 0.4.1 rounded it to cents, which broke code that relied on the digits.
   ```
   <!-- SPDX-SnippetEnd -->

3. Finish the revert, and push:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git add CHANGELOG.md
   git revert --continue
   git push
   ```
   <!-- SPDX-SnippetEnd -->

Wait until 0.4.2 is out. If you land the breaking change before that, both go out as one version, and nobody gets the repair by itself.

## Release the change again

1. Revert your revert, and keep the changelog as it is on trunk again:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git pull
   git revert 9b03b55
   git checkout --ours CHANGELOG.md
   ```
   <!-- SPDX-SnippetEnd -->

2. Add the entry, marked as it should have been:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```markdown
   ## [Unreleased]

   ### Changed

   - **Breaking:** `Invoice.total` rounds to cents, where it kept every digit before.
   ```
   <!-- SPDX-SnippetEnd -->

3. Finish the revert, and push, as before. Cutter releases 0.5.0. From 1.0.0 on, it would be the next major version.

## Tell people

Add `[YANKED]` to the broken version's heading, in a separate commit, and change nothing else in that section:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
## [0.4.1] - 2026-11-30 [YANKED]
```
<!-- SPDX-SnippetEnd -->

If your project is on a package registry, mark the version there as well, such as with `gem yank invoice -v 0.4.1`, or with `npm deprecate invoice@0.4.1 "Rounds totals by mistake. Use 0.4.2."`
