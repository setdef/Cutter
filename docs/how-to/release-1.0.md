# How to release 1.0.0

This guide shows you how to release 1.0.0. Cutter makes every other release by itself, and leaves this one to you, because it is a promise: from 1.0.0 on, a change that breaks something raises the first number.

You write the version number and the dated heading in one commit, tag that commit, and push both at once. Cutter tests it and publishes it. Until that push, leave 1.0.0 out of your version files and your changelog, and Cutter goes on releasing 0.x versions. If you're still deciding, read [1.0.0 is yours](../explanation/versions.md#100-is-yours) first.

You need admin access to the repository, the right to push to trunk, and a project that Cutter already releases.

## Check your workflow and your branches

Do this on any day before the release:

1. In the workflow that has Cutter's jobs, look for the line `tags:` under `on:`. Without it, GitHub doesn't start a run for your tag, and nothing is published:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   on:
     push:
       branches: [main, "release/**"]
       tags: [v1.0.0]
   ```
   <!-- SPDX-SnippetEnd -->

   In a repository of several packages, the line is `tags: ["*/v1.0.0"]`. If it's missing, add it, and push.
2. With 1.0.0, Cutter creates the branch `stable`, and keeps it at your highest release from then on, whatever is on it. If you use a branch of that name for something else, give Cutter another name: [`stable`](../reference/settings.md#stable).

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

You don't have to wait for a quiet moment. Others can go on pushing, and Cutter may be testing a version below yours, such as 0.9.4, which comes out by itself. Wait only for the build cop, when it has something to take back:

- **Trunk is red.** The newest finished run for trunk, in the **Actions** tab, has failed. 1.0.0 would fail the same tests, so begin once the revert or a fix is on trunk.
- **Cutter's last version didn't come out.** Pull, and look at the last commit about one:

  <!--
  SPDX-SnippetBegin
  SPDX-License-Identifier: MIT-0
  SPDX-SnippetCopyrightText: 2026 setdef
  -->
  ```sh
  git log -1 --grep 'chore: release'
  ```
  <!-- SPDX-SnippetEnd -->

  If it has a tag beside it, or is a revert, go ahead. Otherwise, open the run that its message links. While that run goes on, go ahead too. If it has ended, begin once the build cop has reverted the commit. With yours on top, the revert would conflict.

Every other time, Cutter writes the version number and the dated heading. This time, you do, in one commit. The examples follow 0.9.3:

1. In your changelog, add the heading of the release, with today's date, below `## [Unreleased]`. Move any entries that are waiting there under it. If you have no other change to list, tell your users what 1.0.0 means for them, as this example does:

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

2. If your changelog ends with a link for each version, add one for this release, and have the link of `[Unreleased]` start from it:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```markdown
   [Unreleased]: https://github.com/acme/invoice/compare/v1.0.0...HEAD
   [1.0.0]: https://github.com/acme/invoice/releases/tag/v1.0.0
   ```
   <!-- SPDX-SnippetEnd -->

3. Write `1.0.0` in each file that states your version number.
4. If your settings have a [`record-command`](../reference/settings.md#record-command), run it, with the variables that Cutter would give it. Cutter doesn't run it for this release.
5. See that every line shows 1.0.0:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   cutter lint --places
   ```
   <!-- SPDX-SnippetEnd -->

   ```text
   lib/invoice/version.rb:2:14: 1.0.0
   Gemfile.lock:4:14: 1.0.0
   No problems in .config/cutter.yml, CHANGELOG.md, .github/workflows/release.yml.
   ```

   `cutter lint` doesn't report a number that you forgot to change, so read each one. If one isn't 1.0.0, Cutter doesn't publish the release.
6. Commit, and don't push yet:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git commit -am "Release 1.0.0"
   ```
   <!-- SPDX-SnippetEnd -->

In a repository of several packages, change only the changelog and the version number of the package that you release.

## Push the commit and its tag

Tag the commit, and push both, with your trunk's name in place of `main`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git tag -a v1.0.0 -m "v1.0.0"
git push --atomic origin main v1.0.0
```
<!-- SPDX-SnippetEnd -->

For a package, the tag has its prefix, such as `invoice/v1.0.0`.

> [!WARNING]
> **Keep `--atomic`.** With it, GitHub takes both or neither. Without it, when somebody else has pushed in the meantime, GitHub refuses your commit and still takes the tag. The tag is then on a commit that isn't on trunk, and Cutter doesn't release it.

GitHub starts two runs for the commit, one for trunk and one for the tag. The one for the tag, which the **Actions** tab shows with `v1.0.0` beside it, publishes the release. Its summary says:

```text
Published the release v1.0.0 of 5b0c1d2e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c.
```

The one for trunk tests the same commit, and releases nothing. What others push meanwhile waits, and Cutter releases it right after 1.0.0.

### If GitHub refuses the push

When somebody has pushed before you, GitHub has neither your commit nor your tag. Put your commit on top of what came. That makes another commit of it, so delete the tag first:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git tag -d v1.0.0
git pull --rebase
```
<!-- SPDX-SnippetEnd -->

If git stops at a conflict, Cutter has begun another version, or somebody has added an entry. Keep the version's section, below the one for 1.0.0, move the entry into the one for 1.0.0, and keep `1.0.0` as the version number. Run `cutter lint --places` once more, and then tag the commit and push both, as before.

When a rule of your repository is in the way, the message says which. A rule that asks for a pull request on trunk has to let you past it for this push.

## If 1.0.0 doesn't come out

Open the tag's run to see why. If there is none, your workflow lacks [the line `tags:`](#check-your-workflow-and-your-branches). If a test failed that passes most of the time, or GitHub had an outage, run the failed jobs again there, since the build cop doesn't do that for a tag's run. When they pass, 1.0.0 is out.

Otherwise, take 1.0.0 back, and start again once you've put things right. As long as the tag is there, Cutter releases nothing else from trunk.

> [!WARNING]
> **Take 1.0.0 back only if it isn't out.** If your repository's **Releases** page has it, people may have it too. Fix it with the next version instead: [If it's out already](stop-a-release.md#if-its-out-already).

1. Delete the tag, on GitHub and in your clone:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git push origin --delete v1.0.0
   git tag -d v1.0.0
   ```
   <!-- SPDX-SnippetEnd -->

   Nothing was published, so the number is still free. Anyone else who has fetched the tag has to run the second command too, or their clone keeps the old one.
2. Pull, and see whether the build cop has reverted your commit already, as it does with a commit that breaks trunk. If it hasn't, revert it, by its SHA:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git pull
   git log --oneline --grep 'Release 1.0.0'
   git revert --no-edit 5b0c1d2
   git push
   ```
   <!-- SPDX-SnippetEnd -->

   If git stops at the changelog, somebody has added an entry since. Keep theirs under `## [Unreleased]`, take out the section of 1.0.0, and run `git add CHANGELOG.md` and `git revert --continue` before you push.
3. Put right what failed, as you would any other change. Cutter releases 0.x versions again, and its next one has whatever waited.
4. Start again at [Write the release](#write-the-release). The tag has the same name as before.

## If the version below 1.0.0 doesn't come out

This is rare: 1.0.0 is out, and the version that Cutter was testing below it isn't, as when somebody canceled its run. Cutter releases nothing after 1.0.0 until that is settled. The build cop files the issue ``The build cop can't put `main` right``, which says which commit and which run it is about.

Run that version's run again. When it passes, the version comes out, and Cutter goes on. `stable` stays at 1.0.0.

If it can't pass, leave the version out. Its changes went out with 1.0.0, so there is nothing to undo. Say so in an empty commit, with the SHA of Cutter's commit in place of `9c8b7a6`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git commit --allow-empty -m 'Revert "chore: release v0.9.4"' -m "This reverts commit $(git rev-parse 9c8b7a6)."
git push
```
<!-- SPDX-SnippetEnd -->

Cutter goes by the second line, and needs the full SHA there, which `git rev-parse` gives.

## Choose your default branch

Once 1.0.0 is out, the branch `stable` is there, at your highest release. If it isn't, the run for the tag has a warning that says what stopped Cutter. Run the `release` job of that run again, or let your next release make the branch.

`stable` may take trunk's place as your default branch. GitHub runs the build cop from the default branch, and the build cop reads [the settings](../reference/settings.md) there:

| Default branch | Visitors see | A change to `build-cop.yml` or to the settings reaches the build cop |
| - | - | - |
| Trunk | What you are working on | When you push it |
| `stable` | The code and the documentation of the version they can install | With your next release |

To keep trunk, change nothing. To make `stable` the default:

1. In **Settings**, under **Default branch**, choose the switch icon, select `stable`, and choose **Update**.

In a repository of several packages, there is no such branch, so keep trunk.

## What changes from now on

- A breaking entry raises the first number, an addition the second, and a fix the third.
- Fixes go to older versions too: [Release a fix for an older version](patch-release.md).

You release as before: [Release a version](release.md).
