# How to release a fix for an older version

This guide shows you how to get a fix to people who are still on an older version, such as 1.0 when you're at 1.2. You fix the bug on trunk. Cutter does the rest.

## Fix it on trunk

Make the bug happen on trunk, and fix it there, in one commit with a test and an entry under `### Fixed` or `### Security`. Push it.

Keep everything else out of that commit. A commit that also adds or changes something stays on trunk, since an older version takes fixes alone.

Cutter releases the fix from trunk, and then cherry-picks it onto the older version's branch, such as `release/1.1`. If the branch isn't there, Cutter makes it from that version's newest tag. Your tests run there too. Once they pass, 1.1.1 is out, and the run on trunk that released the fix has said so in its summary:

```text
Backported 7c1e5ab to release/1.1 in 3d9e0f2.
```

## Choose which versions take fixes

Out of the box, from 1.0 on:

- a fix goes to the newest version below trunk's;
- a security fix goes to the newest version of each of your two newest major versions.

To go back further, say so in `.config/cutter.yml`. This sends each fix to the two newest versions below trunk's, and security fixes also to every version from the last two years:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  fixed:
    - newest-minors: 2
  security:
    - newest-minors: 2
    - released-within-days: 730
```
<!-- SPDX-SnippetEnd -->

[Backports](../reference/backports.md) has every rule.

## If your project is below 1.0.0

Fixes go to older versions only from 1.0 on, unless you ask. If your project stays below 1.0.0 for years, and people depend on 0.11 while you're at 0.12, turn it on:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  before-1.0: true
```
<!-- SPDX-SnippetEnd -->

## If a fix doesn't fit the older version

**When the cherry-pick conflicts,** Cutter leaves the fix out and files an issue. Bring it over yourself, with `-x`, so that Cutter finds the fix there. If there is no `release/1.0` yet, make it at that version's newest tag, such as with `git switch -c release/1.0 v1.0.2` in place of the second command:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git fetch origin
git switch release/1.0
git cherry-pick -x 7c1e5ab
# Resolve the conflicts. In the changelog, keep only the fix's entry
# under ## [Unreleased]. Then:
git add --all
git cherry-pick --continue
git push origin release/1.0
```
<!-- SPDX-SnippetEnd -->

**When the tests fail there,** the build cop reverts the fix on that branch, and Cutter doesn't bring it back. If the version needs the fix, write one that works there, and push it to the branch.

**When trunk doesn't have the bug at all,** fix it on the release branch, with a test and an entry, and push. This is the one case that doesn't start on trunk.

> [!WARNING]
> **Cherry-pick between trunk and a release branch, and never merge.** A merge brings everything else with it.

## When a version has had its last fix

Give it a last day:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  end-of-life:
    release/1.0: "2027-06-30"
```
<!-- SPDX-SnippetEnd -->

After that day, you can delete the branch. Its tags stay.
