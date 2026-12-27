# Release 1.0.0

In this guide, you release 1.0.0 by pushing its tag, once you have set up your repository so that only an admin can push it. You do this once. Every other release, before 1.0.0 and after it, comes from a passing CI run on trunk, or on a release branch, with no tag pushed.

From 1.0.0 on, a breaking change raises the major version: with an entry marked `**Breaking:**`, the release after `1.0.0` is `2.0.0`, where the release after `0.9.2` is `0.10.0`. [1.0.0](../explanation/versions.md#100) shows the version each kind of entry gets before and after, and why Cutter leaves 1.0.0 to you.

You need:

- Admin access to the repository.
- A project that already releases `0.X.Y` versions with Cutter: [Release a version](release.md).

## Let only admins push `v1.0.0`

With a [tag ruleset](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets), GitHub refuses to create a tag whose name matches one of the ruleset's targets unless the account pushing it is on the ruleset's bypass list. Rulesets are available for public repositories on every GitHub plan, and for private ones on GitHub Pro, Team, and Enterprise Cloud.

1. In your repository, open **Settings**. In the sidebar, under **Code, planning, and automation**, open **Rulesets**. Choose **New ruleset**, then **New tag ruleset**.
2. Under **Ruleset name**, type `v1.0.0`. The enforcement status starts as **Disabled**: choose it, and select **Active**.
3. Under **Bypass list**, choose **Add bypass**. Search for the repository admin role, select it, and choose **Add Selected**. Add nothing else.
4. Under **Target tags**, choose **Add a target**, include tags by a pattern, and enter `v1.0.0`.
5. Under **Tag protections**, select **Restrict creations** and **Restrict updates**. **Restrict deletions** is selected already; leave it.
6. Choose **Create**.

The target has no wildcard, so it matches the tag `v1.0.0` and no other. Every other tag, such as `v0.4.0`, `v1.0.1`, or `v1.1.0`, goes on as before, and anyone who may push tags can release it. The target doesn't match any package's tag in a repository of several packages: add a target for each package's 1.0.0 tag, such as `invoice/v1.0.0` ([Release one package of several](release-packages.md#keep-each-packages-100-a-persons)).

With [`tags-without-v`](../reference/release.md#tags-without-v), the tag is `1.0.0`, so the target is `1.0.0`, or `invoice/1.0.0` for a package, and every `v1.0.0` in this guide is `1.0.0`.

> [!WARNING]
> GitHub matches the bypass list by role, not by person. An automated agent whose account has the admin role on the repository can push `v1.0.0` past this ruleset. Give such accounts the maintain or write role instead: [Who may release](../explanation/security.md#who-may-release). Each account's role is in your repository's **Settings**, in the sidebar's **Access** section.

Check it before the repository has any other rule that restricts deleting tags, such as a ruleset that targets `v*` and lets no one bypass it. GitHub applies the rules of every ruleset that targets a tag together ([About rule layering](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets#about-rule-layering)), so with such a ruleset, GitHub would also refuse to delete a `v1.0.0` that got through, and the check is a real push of that tag. Make the `v1.0.0` ruleset, check it, and only then add any ruleset that restricts tag deletions.

> [!WARNING]
> If your repository already has a ruleset that restricts tag deletions with no one allowed to bypass it, don't push `v1.0.0` to check. A `v1.0.0` that a misconfigured ruleset lets through can't be removed by a push, and 1.0.0 is used up on a commit nobody meant to release. Read the ruleset's settings in **Settings** under **Rulesets** instead: its target is `v1.0.0`, its enforcement status is **Active**, its bypass list holds the repository admin role and nothing else, and **Restrict creations** and **Restrict updates** are selected.

From a clone, as an account without the admin role, push `v1.0.0` itself, on a throwaway commit that is on no branch. The commit has the tree of your clone's `HEAD`, and its parent is `HEAD`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
throwaway=$(git commit-tree -p HEAD -m "A check of the v1.0.0 ruleset, not a release" "HEAD^{tree}")
git tag -a v1.0.0 -m "A check of the v1.0.0 ruleset; this push is meant to fail" "$throwaway"
git push origin v1.0.0
git tag -d v1.0.0
```
<!-- SPDX-SnippetEnd -->

GitHub refuses the push, and the last command deletes the tag from your clone. If GitHub accepts it, the ruleset isn't active, or that account can bypass it. Delete the tag from GitHub at once with `git push origin --delete v1.0.0`, and check the ruleset again before you add a ruleset that restricts tag deletions. Meanwhile, the tag's CI run doesn't release it: the commit is on no branch, so the `release` job stops at the check that the tagged commit is on trunk ([What a run does](../reference/release.md#what-a-run-does)).

## Choose the name of `stable`

Once GitHub has published 1.0.0, Cutter keeps a branch at your highest release, and calls it `stable`. To give it another name, such as `production`, add the name to `.config/cutter.yml`, and push the file to trunk before you tag 1.0.0:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
stable: production
```
<!-- SPDX-SnippetEnd -->

Do this when you have a branch called `stable` that you use for something else. Cutter moves a branch only when a tag of your project is on its commit. It would leave yours where it is and file an issue, and your highest release would have no branch.

Where this guide says `stable`, it means the branch you name. Skip this section in a repository of several packages, where Cutter doesn't create the branch.

## Release 1.0.0

1. Write an entry in your changelog. Cutter takes the release notes from `## [Unreleased]`, and releases 1.0.0 only when that section lists something the last release didn't. When you have no other change to list, tell your users what 1.0.0 changes for them:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```markdown
   ## [Unreleased]

   ### Changed

   - From this release on, a breaking change raises the major version.
   ```
   <!-- SPDX-SnippetEnd -->

2. Write `1.0.0` into your version files, if your project has any, whether your settings file lists them or Cutter finds them. Commit them with the changelog. Cutter never lowers a version in them, so no run releases that commit as the next `0.X.Y`: [Release a version you tag yourself](check-version-file.md#release-a-version-you-tag-yourself).
3. As an admin, tag that commit, and push the commit and the tag in one push, so that the tag is on the commit before its run for trunk ends. These commands push only when the tag is on the commit at the tip of your trunk, here `main`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```zsh
   git tag -a v1.0.0 -m "v1.0.0"
   if [ "$(git rev-parse 'v1.0.0^{commit}')" = "$(git rev-parse main)" ]; then
     git push --atomic origin main v1.0.0
   else
     echo "v1.0.0 is not on the tip of main: make the tag again"
   fi
   ```
   <!-- SPDX-SnippetEnd -->

   When GitHub refuses the push because trunk has moved, rebase, and then make the tag again on the rebased commit, with `git tag -f -a v1.0.0 -m "v1.0.0"`, before you run the `if` command again.

   > [!WARNING]
   > A rebase leaves your tag on the commit from before it. Pushed like that, `v1.0.0` is on a commit that is on no branch: the tag's run releases nothing, and where no one can delete the tag, 1.0.0 is used up.

   With `release-without-tag` set to `false`, tag any commit whose run passed instead, as [Release by pushing a tag](release.md#release-by-pushing-a-tag) says.
4. Watch the two CI runs that the push starts. Both build your project as 1.0.0, and either may end first:

   - **The run for the tag** publishes the release from its `release` job.
   - **The run for trunk** leaves the release to the run for the tag. A notice says so, or, when GitHub has published `v1.0.0` already, the run's summary says that.

   If the run for the tag stops, run its `release` job again. Until GitHub has published 1.0.0, runs for trunk release nothing from later commits: [A `v1.0.0` tag with no release](../reference/release.md#a-v100-tag-with-no-release).
5. Check that your repository's **Releases** page has 1.0.0, with the entries from step 1 as its notes. Cutter then moves them under a dated `## [1.0.0]` heading in your changelog on trunk.

## Make `stable` the default branch

`stable` is the branch Cutter keeps at your highest release from 1.0.0 on, so visitors to your repository see the code and documentation of the version they can install. Skip this section in a repository of several packages, where Cutter doesn't create `stable`.

1. Check that the branch `stable` exists. Once 1.0.0 is published and recorded, Cutter creates the branch at the released commit, and the run's summary says so. When a push changed a workflow file before that, so that no branch's tip has the released commit's version of it, GitHub can refuse the run's token that branch. Without a [GitHub App](../reference/release.md#a-github-app), the summary and a warning then say that Cutter didn't create `stable`, and you create it yourself: [Moving `stable`](../reference/release.md#moving-stable).
2. In **Settings**, under **Default branch**, choose the switch icon to the right of the branch's name, select `stable`, choose **Update**, and confirm.

Cutter moves `stable` with each release that is the highest so far, as [Moving `stable`](../reference/release.md#moving-stable) describes. Runs for trunk go on releasing with the run's token, also after a change to a workflow file on trunk that `stable` doesn't have yet. [A GitHub App](../reference/release.md#a-github-app) lists the few steps that GitHub can refuse that token, and how to check a commit for them.

> [!WARNING]
> GitHub runs a scheduled or `workflow_run` workflow, such as the [build cop](build-cop.md), from the newest commit on your default branch. Once `stable` is the default, those workflows run as your newest stable release has them, so a change to them on trunk takes effect with the next stable release.

## Releases after 1.0.0

Go on as before: land each change with its entry, and Cutter releases it once CI passes, with no tag pushed. With version files, a version commit comes first, and its run releases ([Release a version](release.md)). Two things differ:

- **The version.** A breaking entry raises the major version, an addition the minor version, and a fix the patch version. Mark every breaking entry `**Breaking:**`: without the marker, your users' version constraints let the breaking change in.
- **Fixes for older versions.** Cutter carries a fix that releases from trunk onto a branch for the minor version before it too. After 1.1.0, the first such fix goes onto `release/1.0`, and Cutter releases it from there as 1.0.1: [Release a fix for an older version](patch-release.md).

## What this guide doesn't cover

- Releasing a fix for 1.0 from its `release/1.0` branch: [Release a fix for an older version](patch-release.md).
- How Cutter picks each version after 1.0.0: [How Cutter picks a version](../explanation/versions.md).
- Releasing a later major version after its pre-releases, with [`breaking: pre-release`](../reference/release.md#breaking): [Release the major version after pre-releases](release-major-version.md).
- Having Cutter publish elsewhere than on GitHub, 1.0.0 included: [Push your gem to RubyGems.org](push-gems.md), [Publish your packages to npm](publish-to-npm.md), [Publish your wheels to PyPI](publish-to-pypi.md), [Publish your program through Homebrew](publish-to-homebrew.md), [Publish your program through Scoop](publish-to-scoop.md), [Publish your app to WinGet](publish-to-winget.md).
