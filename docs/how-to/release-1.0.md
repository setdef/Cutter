# How to release 1.0.0

This guide shows you how to release 1.0.0. Cutter makes every other release by itself, and leaves this one to you, because it is a promise: from 1.0.0 on, a change that breaks something raises the first number.

You need admin access to the repository, and a project that Cutter already releases.

## Let only admins release it

Cutter releases 1.0.0 when somebody pushes the tag `v1.0.0`. Have GitHub refuse that tag from anyone but an admin:

1. In your repository, open **Settings**, then **Rules**, then **Rulesets**. Choose **New ruleset**, then **New tag ruleset**.
2. Name it `v1.0.0`, and set its enforcement status to **Active**.
3. Under **Bypass list**, add the repository admin role, and nothing else.
4. Under **Target tags**, include by pattern, and enter `v1.0.0`.
5. Under **Tag protections**, select **Restrict creations**, **Restrict updates**, and **Restrict deletions**.
6. Choose **Create**.

In a repository of several packages, add a target for each package's tag, such as `invoice/v1.0.0`.

> [!WARNING]
> **GitHub goes by the account's role.** An automated agent whose account is an admin can push the tag too. Give such accounts the write role.

## Write the release

Every other time, Cutter writes the version number and the dated heading. This time, you do, in one commit:

1. In your changelog, give the entries under `## [Unreleased]` the heading of the release, with today's date, and leave an empty `## [Unreleased]` above it:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```markdown
   ## [Unreleased]

   ## [1.0.0] - 2027-01-15

   ### Changed

   - From this release on, a breaking change raises the major version.
   ```
   <!-- SPDX-SnippetEnd -->

   If you have no other change to list, tell your users what 1.0.0 means for them, as this example does.

2. Write `1.0.0` in each file that states your version number. `cutter lint --places` lists them.
3. Run `cutter lint`, then commit and push:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git commit -am "Release 1.0.0"
   git push
   ```
   <!-- SPDX-SnippetEnd -->

Wait until the run of that commit is green. Its summary says that Cutter waits for the tag. Until you push it, Cutter releases nothing else.

## Push the tag

Tag that commit, by its SHA, and push the tag:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git tag -a v1.0.0 -m "v1.0.0" 5b0c1d2
git push origin v1.0.0
```
<!-- SPDX-SnippetEnd -->

GitHub starts a run for the tag. It tests and builds the commit once more, and publishes the release. If a job of that run fails, run the failed jobs again.

## Choose your default branch

With 1.0.0, Cutter creates the branch `stable`, and keeps it at your highest release from then on. Once it is there, `stable` may take trunk's place as your default branch. GitHub runs the build cop from the default branch, and the build cop reads [the settings](../reference/settings.md) there:

| Default branch | Visitors see | A change to `build-cop.yml` or to the settings reaches the build cop |
| - | - | - |
| Trunk | What you are working on | When you push it |
| `stable` | The code and the documentation of the version they can install | With your next release |

To keep trunk, change nothing. To make `stable` the default:

1. In **Settings**, under **Default branch**, choose the switch icon, select `stable`, and choose **Update**.

If you use a branch called `stable` for something else, give Cutter another name before you push the tag: [`stable`](../reference/settings.md#stable).

## What changes from now on

- A breaking entry raises the first number, an addition the second, and a fix the third.
- Fixes go to older versions too: [Release a fix for an older version](patch-release.md).

You release as before: [Release a version](release.md).
