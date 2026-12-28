# Stop a release

In this guide, you keep a commit that is already on trunk from being released, while its CI run is still going. You push one commit, and nobody has to cancel a run. The push counts until the moment Cutter makes the release's tag.

The examples stop the release of `4f2a9c1`, which would go out as `v0.4.0`, in a project whose trunk is `main`. Where a command has `main`, use your trunk's name, or, to stop a release from a release branch, that branch's, such as `release/1.0`.

## Look whether the release is out

```zsh
git fetch --tags origin
git tag --contains 4f2a9c1
```

When git prints a version's tag, such as `v0.4.0`, go to [When the release is out already](#when-the-release-is-out-already). Otherwise, go on.

## Push what stops it

**When you know which commit is at fault,** revert it with `git revert`, and push:

```zsh
git revert 4f2a9c1
git push origin HEAD:main
```

Leave the line `This reverts commit …` in the message as git writes it, since Cutter tells a revert by that line. Revert the whole commit.

**When you don't know yet, or git stops the revert at a conflict,** hold every release of the branch. Cutter may not take a revert whose conflict you resolved by hand for one. In `.config/cutter.yml`, on trunk, add this line, or change it if it is there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
release-without-tag: false
```
<!-- SPDX-SnippetEnd -->

Commit the file, and push it to trunk. The `release-without-tag` input of the release workflow can't stop a run that has started.

> [!WARNING]
> **Settings you give as inputs.** If your `release` job gives `title`, `changelog`, `record-command`, or `packages` under `with:`, put them in the file in the same commit. Once the file has `release-without-tag`, Cutter reads none of those inputs: [The settings file](../reference/release.md#the-settings-file).

A fix that you push on top of the bad commit stops nothing, since the run of the bad commit would still release it. Hold the releases first, and then fix.

## See that it worked

Open the newest CI run on trunk from before your push: the run of the commit you stopped, of one after it, or of Cutter's commit `chore: write v0.4.0 into the version files`. Once its `release` job has ended, the job is green, and the run's summary says what held the release. After a revert:

```text
9d8e7f6 on main reverts 4f2a9c1, so Cutter doesn't release v0.4.0 from 4f2a9c1: the run of 9d8e7f6, or of a later commit, releases the other changes when it passes
```

After a push of the setting:

```text
release-without-tag is false in .config/cutter.yml at 9d8e7f6, the tip of main, so Cutter doesn't release v0.4.0 from 4f2a9c1: once a push to main sets it to true or takes it out, the run of that commit, or of a later one, releases the changes when it passes
```

When the summary says `Published the release v0.4.0` instead, the tag came before your push: [When the release is out already](#when-the-release-is-out-already).

## Let releases go on

**After a revert,** you have nothing to do. The run of the revert, or of the next commit whose run passes, releases the changes that weren't at fault. To bring the reverted change back, revert the revert, or land the change again with its fix.

**After the setting,** revert or fix what was at fault, and then push a commit that takes the line `release-without-tag: false` out. The run of that commit releases the changes.

**When Cutter had already written the version on trunk,** as it does in a project that calls [the version workflow](../reference/version.md), put the version files back too. Look for a commit such as `chore: write v0.5.0 into the version files` after the last release. If the changes that are left call for a lower version, the next run releases nothing and says that a file states a higher version than the one it previews. Revert that commit, and push:

```zsh
git revert 9c8b7a6
git push origin HEAD:main
```

The next run that passes writes the version that the changes left call for.

## When the release is out already

A published release stays out, and reverting its commit only changes what the next release has. Supersede it:

- **It broke code that depends on your project.** Follow [Fix a release that broke compatibility](fix-a-breaking-release.md).
- **It has any other fault.** Revert or fix the commit on trunk, with an entry under `### Fixed` that says what works again. The passing run releases it as the next patch.

## Related

- What counts as a revert, which packages of a repository it holds, and every message: [Stopping a release](../reference/release.md#stopping-a-release).
- To choose each release yourself from now on: [`release-without-tag`](../reference/release.md#release-without-tag).
