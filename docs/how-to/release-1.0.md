# Release 1.0.0

In this guide, you set up your repository so that only a person can release 1.0.0, and then you release 1.0.0. Every other release, before 1.0.0 and after it, comes from a passing CI run on trunk, or on a release branch, with no tag pushed. 1.0.0 is a one-time promise that the public interface is stable, and a person settles what goes with it, such as your gem's name on a registry: [Who may release](../explanation/security.md#who-may-release).

You need admin access to the repository, and a project that already releases `0.X.Y` versions with Cutter: [Release a version](release.md).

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

GitHub refuses the push, and the last command deletes the tag from your clone. If GitHub accepts it, the ruleset isn't active, or that account can bypass it. Delete the tag from GitHub at once with `git push origin --delete v1.0.0`, and check the ruleset again before you add a ruleset that restricts tag deletions. Meanwhile, the tag's CI run doesn't release it: the commit is on no branch, so the `release` job stops at the check that the tagged commit is on `trunk` ([What a run does](../reference/release.md#what-a-run-does)).

## Release 1.0.0

1. Make a commit whose changelog's `## [Unreleased]` section lists something the last release didn't, such as that the public interface is stable from here on. Cutter takes the release notes from it. Write `1.0.0` into your version files in the same commit, whether your settings file lists them or Cutter finds them: Cutter never lowers a version in them, so their runs release nothing as the next `0.X.Y` ([Release a version you tag yourself](check-version-file.md#release-a-version-you-tag-yourself)).
2. As an admin, tag that commit, and push the commit and the tag in one push, so that the tag is on the commit before its run for trunk ends. These commands push only when the tag is on the commit at the tip of your `trunk`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```zsh
   git tag -a v1.0.0 -m "v1.0.0"
   if [ "$(git rev-parse 'v1.0.0^{commit}')" = "$(git rev-parse trunk)" ]; then
     git push --atomic origin trunk v1.0.0
   else
     echo "v1.0.0 is not on the tip of trunk: make the tag again"
   fi
   ```
   <!-- SPDX-SnippetEnd -->

   When GitHub refuses the push because trunk has moved, rebase, and then make the tag again on the rebased commit, with `git tag -f -a v1.0.0 -m "v1.0.0"`, before you run the `if` command again.

   > [!WARNING]
   > A rebase leaves your tag on the commit from before it. Pushed like that, `v1.0.0` is on a commit that is on no branch: the tag's run releases nothing, and where no one can delete the tag, 1.0.0 is used up.

   The run for trunk finds the tag on its commit, builds your project as 1.0.0, and leaves the release to the run for the tag. When it ends first, a notice says that the run for the tag releases the commit. When the run for the tag ends first, its summary says that GitHub has published `v1.0.0`. Not in v0.10.21 or earlier: [setdef/Cutter#181](https://github.com/setdef/Cutter/issues/181). Without the tag on it, that run would release the commit as the next `0.X.Y`: Cutter never picks 1.0.0. The run for the tag builds your project as 1.0.0, since the version job outputs the tag's version, and its `release` job publishes the release. Until GitHub has published it, runs for trunk release nothing from later commits, so when the tag's run stops, run its `release` job again: [A `v1.0.0` tag with no release](../reference/release.md#a-v100-tag-with-no-release). With `release-without-tag` set to `false`, tag any commit whose run passed instead, as [Release by pushing a tag](release.md#release-by-pushing-a-tag) says.
3. Once it is published and recorded, Cutter creates the branch `stable` at the released commit, and the run's summary says so. When the released commit's workflow files differ from those on trunk, GitHub doesn't let the run's token create that branch, so Cutter creates it only with a [GitHub App](../reference/release.md#a-github-app); without one, the summary and a warning say that it didn't create `stable`, and you create it yourself: [Moving `stable`](../reference/release.md#moving-stable). Make `stable` your repository's default branch: in **Settings**, under **Default branch**, choose the switch icon to the right of the branch's name, select `stable`, choose **Update**, and confirm. Give the release workflow a [GitHub App](../reference/release.md#a-github-app) before you do: once `stable` is the default branch, every commit on trunk after a change to a workflow file has workflow files that differ from it, GitHub doesn't let the run's token create a tag at such a commit, and no run for trunk releases its commit without the App.

From then on, Cutter works out each version from the changelog by the rules for 1.0.0 and later, and each passing run releases it as before 1.0.0: [Release a version](release.md).

Cutter moves `stable` with each release that is the highest so far, as [Moving `stable`](../reference/release.md#moving-stable) describes.

> [!WARNING]
> GitHub runs a scheduled or `workflow_run` workflow, such as the [build cop](build-cop.md), from the newest commit on your default branch. Once `stable` is the default, those workflows run as your newest stable release has them, so a change to them on trunk takes effect with the next stable release.

## What this guide doesn't cover

- Releasing a fix for 1.0 from its `release/1.0` branch: [Release a fix for an older version](patch-release.md).
- How Cutter picks each version after 1.0.0: [How Cutter picks a version](../explanation/versions.md).
- Releasing a later major version after its pre-releases, with [`breaking: pre-release`](../reference/release.md#breaking): [Release the major version after pre-releases](release-major-version.md).
- Pushing your gem's 1.0.0 to RubyGems.org, and having Cutter push each release after it: [Push your gem to RubyGems.org](push-gems.md).
