# The release workflow

`setdef/Cutter/.github/workflows/release.yml` is a reusable workflow. The `release` job of your CI workflow calls it with `uses:`. In a run for trunk or a `release/X.Y` branch, it shows the version the commit would release as. When the changelog lists something new, it then releases that version, from the files that the run built, with no tag pushed, as [Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed) describes. What it tags is the run's commit when each [version file](#version-files) there states the version, or a commit that [the cut workflow](cut.md) made on it in the same run, with the version written into those files. With [`tag-tested-commits-only: false`](#tag-tested-commits-only) in your settings, and releases with [no artifact](#artifact), the release job makes that commit itself. In any other run whose version files state an older version, it writes the version on the branch instead, and the run of that commit releases it. In a run for a version tag you push, such as `v1.0.0`, it releases what that run built. Such a run also records a release that GitHub published before its commit and that your changelog has no record of yet, and from 1.0.0 on moves `stable` to it. A run for any other branch succeeds with a notice that it previews nothing there.

The job also carries each fix that releases from trunk onto each release line, such as `release/1.0` or `release/0.11`, that your backport policy keeps living, and cuts a line's branch when the line first takes a fix, as [Carrying fixes to release lines](#carrying-fixes-to-release-lines) describes.

Trunk and `stable` are the branches you name in your [settings](#trunk-and-stable), and the messages on this page are of a project that keeps the default names.

The steps to release are in [Release a version](../how-to/release.md), and the reasons behind its rules in [Why a release is a tag on a proven commit](../explanation/releases.md).

## Calling it

Call it from a job of the workflow that tests and builds your project, with every other job that builds or tests in its `needs:`. Those jobs include one that calls [the cut workflow](cut.md), whose `commit` output your build jobs check out, as this example does:


<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.3
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says.

A project whose version isn't in any file of its tree calls [the version workflow](version.md) in place of the cut workflow, and builds with its `version` output. A project whose releases have [no artifact](#artifact) may call either. One whose CI has to test each commit it tags sets [`tag-tested-commits-only`](#tag-tested-commits-only).

With every other job that builds or tests in its `needs:`, the `release` job starts once they have ended, and [step 4](#what-a-run-does) checks that each of them passed. A job that needs `release`, such as one that publishes the release's files to a package registry, starts after `release` has ended, so it isn't one of the jobs checked.

The line `if: ${{ !cancelled() }}` makes GitHub start the job when a job in its `needs:` failed or was skipped, which Cutter needs, since only a job that starts can check the run. Without the line, GitHub skips a job whose `needs:` holds a job that failed or was skipped, unless the job's `if:` says otherwise ([`jobs.<job_id>.needs`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#jobsjob_idneeds)), so Cutter's check would never run. In a run for a tag, that leaves a tag that never released and no issue to tell you ([Issues for a person](#issues-for-a-person)). With the line, Cutter's check finds the job that didn't pass and stops the release: a run for a tag files its issue, and a run for a branch holds its release with a warning. The job succeeds in both cases, so it adds no red job to a run that is already red.

`!cancelled()` is false in a run someone canceled, so a canceled run skips the job. `always()` is true in a canceled run too, and GitHub recommends `!cancelled()` for a job that should run whether or not the jobs before it succeeded ([Status check functions](https://docs.github.com/en/actions/reference/workflows-and-actions/expressions#status-check-functions)). A job's `if:` that starts with `!` goes in `${{ }}`, since YAML reserves `!` ([`jobs.<job_id>.if`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#jobsjob_idif)), and a job that calls a reusable workflow may have an `if:` ([Supported keywords for jobs that call a reusable workflow](https://docs.github.com/en/actions/reference/workflows-and-actions/reusing-workflow-configurations#supported-keywords-for-jobs-that-call-a-reusable-workflow)). Cutter counts a skipped job as one that didn't pass, so a job in the `release` job's `needs:` that GitHub skips because an `if:` of yours is false stops the release.

The workflow that calls it runs for pushes to trunk, to `release/**`, and of `v*` tags, and for `workflow_dispatch`. With the [`packages`](#packages) input, it also runs for pushes to each package's release branches, which `*/release/*` matches for `invoice/`, and `*/*/release/*` for `gems/invoice/`, since `*` doesn't match a slash in GitHub's filter. [Getting started](../getting-started.md) shows such a workflow in full. The calling workflow may run for other branches too, as when it runs on every branch, or on the `bisect/` branches that the [build cop](build-cop.md) makes: the release job then passes with a notice and does nothing, so it doesn't turn such a run red.

It may run for `pull_request` too. In a pull request's run, the release job passes with the notice `Cutter does nothing in a run for a pull request.`, without reading your repository, publishing anything, or naming the `app-environment`.

## What a run does

| The run is for | What the job does |
| - | - |
| A push to, or `workflow_dispatch` on, trunk or a `release/X.Y` branch | It works out the version the commit would release as, and writes it in the run's summary and its outputs, as [The summary of a run on a branch](#the-summary-of-a-run-on-a-branch) shows. For a commit that `v1.0.0` is on, that version is 1.0.0, whether the run for that tag has published it or not. When a tag of that version on the commit couldn't release it, it says so and why, and doesn't write a version. It releases nothing while [a `v1.0.0` tag has no release](#a-v100-tag-with-no-release). With the [`packages`](#packages) input, it does so for each package, and releases each package that has a version. With that input, a package's release branch, such as `invoice/release/1.0`, is the same kind of run, for that package alone. When it has a version, it tags the commit and releases it, as [Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed) describes, unless you set [`release-without-tag`](#release-without-tag) to `false`. When a file that states the version, as [Version files](#version-files) lists them, states another, it releases a commit with the version written, or writes the version on the branch and doesn't release it: [The version commit](#the-version-commit). Otherwise it doesn't publish or push anything, unless a release published before the commit isn't recorded on trunk, or `stable` lags behind it. It then records the release, or moves `stable`, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes. It checks that every other job of the run passed only before it releases the commit it is for. |
| A push to, or `workflow_dispatch` on, any other branch | It succeeds. It writes a notice and a line of the run's summary that say it previews nothing on the branch, and which branches it previews, as [A run for another branch](#a-run-for-another-branch) shows. Its `published` and `record` outputs are `false`, and it has no other output. It asks GitHub only for [the settings file](#the-settings-file) and, but on a `bisect/` branch, whether trunk is there. It reads the file first, with the [`packages`](#packages) input, so a file or an input it can't use still stops the run. |
| A push of a tag | It releases the tagged commit, in the steps below. When Cutter made the tag in a run for a branch, and GitHub started this run for it, as it does for a tag made with a GitHub App's token, the run ends with a notice before step 2, since the release is published and recorded. |
| A tag by any event but `push`, or any event but `push` and `workflow_dispatch` | It stops with an error and doesn't change anything. |

A release goes through these steps in order, and stops at the first one that fails, with the message [Why a run stops](#why-a-run-stops) gives. A run for a tag doesn't always go through them all: when the tag is named as step 1 says, GitHub has published its release, and the release's record is finished, as step 6 says, the run ends before step 2 with the notice `GitHub has a release v0.4.0 already, and its record is finished, so this run has nothing left to do`, and succeeds, whatever the other jobs of the run did.

1. The tag is an annotated tag named `v` plus a version, such as `v0.4.0` or `v1.0.1`: three numbers, none with a leading zero. With [`breaking: pre-release`](#breaking), the version may also be a pre-release of the form Cutter makes, three numbers, `-beta.`, and a number, such as `v2.0.0-beta.1`, though step 5 stops a tag of a pre-release that you push. With the [`packages`](#packages) input, it is named a package's tag prefix, `v`, and a version, such as `invoice/v0.4.0`, and each step after this one concerns that package alone: its tags, its changelog, and its release. With [`tags-without-v`](#tags-without-v), the name has no `v`: `0.4.0`, or `invoice/0.4.0`.
2. The tag still points at the commit this run built.
3. The tagged commit is on trunk. A tag of a patch release, whose version has no prerelease part, may instead be on the branch `release/X.Y` of its major and minor numbers: `v1.0.1` on `release/1.0`, or `v0.11.2` on `release/0.11`. A package's tag of such a patch may instead be on the package's release branch, its tag prefix and then `release/X.Y`: `invoice/v1.0.1` on `invoice/release/1.0`. A package's tag of any other version must be on trunk.
4. Every other job of this run succeeded, on its latest attempt. A skipped job counts as failed.
5. The tag's version is the one the changelog at the tagged commit calls for, by the rules in [How Cutter picks a version](../explanation/versions.md), or it is `1.0.0` after a `0.X.Y` release. The changelog lists something the release before it didn't. For the version, the release before it is the highest version tagged on a commit that comes before the tagged commit, whether or not GitHub has a release of it. For a tag of a patch on a commit of its release branch, such as `v0.11.2` on `release/0.11`, whether or not trunk has the commit too, only the entries new since the newest earlier tag [whose version could have what it listed](../explanation/versions.md#the-release-before-it) call for the version, and so they do in a run for that branch. For what's new, it is the highest such version that GitHub has a published release of. When the changelog at the tagged commit has a `## [X.Y.Z]` heading for that version, with or without a date, every entry under its `## [Unreleased]` is new. Otherwise, the new entries are those under `## [Unreleased]` that are left after taking away, one for one, the entries under `## [Unreleased]` at that release's commit, and the entries of that release that only commits of documentation reworded since, unless the rewording raised the entry's change, as [How Cutter picks a version](../explanation/versions.md#the-release-before-it) says. An entry that a commit since that release added [under a dated section](../explanation/versions.md#an-entry-added-under-a-dated-section) together with a change to more than documentation is new too. With [`breaking: pre-release`](#breaking), no tag of a pre-release is the release before a tag of a version without a prerelease part, for the version or for what's new: for `v2.0.0` after `v2.0.0-beta.3`, the changelog calls for 2.0.0 after `v1.4.0`, and every entry since `v1.4.0` is new. The version the changelog calls for is never that of a tag of a pre-release you push, since a pre-release's number counts every tag of the project, that tag included, so this step stops such a tag.
6. GitHub has no published release for the tag, or has one that isn't finished yet. A published release is recorded when trunk's changelog has a `## [X.Y.Z]` heading for its version, with or without a date. When a release is published and not recorded, the run publishes nothing and goes on to step 9, so a record that stopped is made by running the job again. The next run for the branch the tag is on records it too, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes. The run also goes on to step 9, publishing nothing, for a published and recorded release that step 10 would move `stable` to and that `stable` doesn't point at yet, so a move that stopped is made by running the job again. A draft release for the tag, which an earlier run left when it failed in the middle of step 8, doesn't stop the run: step 8 deletes it.
7. Each file that states the project's version in the tagged tree, as [Version files](#version-files) lists them, states the tag's version. This run uploaded the artifact you name, and it holds at least one file. With no `artifact` input, the artifact passes: there is nothing to publish.
8. Cutter deletes each draft release of the tag, and says on standard error that it did, with the draft's ID. Then it creates the GitHub release from the existing tag as a draft, titled with your title and the version. For a version with a prerelease part, such as `2.0.0-beta.1`, that request marks the release as a prerelease, so GitHub never makes it your repository's latest release. Its notes are the changelog's entries that are new since the published release before it, as step 5 counts them, each under its `###` heading. Its files are every file in the artifact, and a `SHA256SUMS` file that Cutter writes for them and uploads last. With no `artifact` input, it has no files, and no `SHA256SUMS` either. GitHub renames a file whose name has special characters or a leading or trailing period, so `SHA256SUMS` lists each file under the name GitHub stored it by, and `sha256sum --check SHA256SUMS` works on the files as people download them. Once every file is up, it publishes the draft, as your repository's latest release when its version is the highest released, as [GitHub's latest release](#githubs-latest-release) says. When an upload or the publishing fails, Cutter deletes its draft, as far as it can, and stops with a message that says whether the release was published.
9. Cutter records the release, as [The record commit](#the-record-commit) describes.
10. From 1.0.0 on, when the version is higher than that of every other release GitHub has published, Cutter moves the branch `stable` to the tagged commit, and creates it at the first stable release, as [Moving `stable`](#moving-stable) describes. It does so only once step 9 has recorded the release on every branch, and doesn't move `stable` for a package.

A run that stops before step 8 publishes nothing, and so does a run that stops in step 8 with a message that says the release was not published. A run that stops after it has published the release leaves it published. A later run for the same tag goes on to step 9 when trunk's changelog has no heading for the release, and otherwise ends before step 2 with the notice that it has nothing left to do. It also goes on to step 9 when step 10 would move `stable` and `stable` doesn't point at the tagged commit. A run that goes on to step 9 first passes steps 1 to 5, so a run records only a release that its tag and commit would have released.

Cutter doesn't check who pushed a tag. GitHub lets only the accounts that your [tag ruleset](../how-to/release-1.0.md) allows push the tag `v1.0.0`, and refuses that push from anyone else. Anyone who may push tags can push every other tag.

## Releasing a commit with no tag pushed

A run for trunk or a `release/X.Y` branch whose summary says `4f2a9c1 would release as v0.4.0` releases that commit itself, once every other job of the run has passed, from the files that run built, when each [version file](#version-files) states that version. With [the cut workflow](cut.md), it releases the commit which that one made on `4f2a9c1` in this run, with the version written, whatever the version files at `4f2a9c1` state. For a release with [no artifact](#artifact), in a project that sets [`tag-tested-commits-only`](#tag-tested-commits-only) to `false`, the release job makes such a commit, once every other job has passed. Nobody pushes a tag, and there is no second CI run before the release. With the [`packages`](#packages) input, a run for trunk releases each package whose line of the summary has a version, as [Several packages from one run](#several-packages-from-one-run) describes, and a run for one package's release branch, such as `invoice/release/1.0`, releases that package the same way. Cutter never picks 1.0.0, so such a run never makes it: `v1.0.0` is a tag you push, as [Release 1.0.0](../how-to/release-1.0.md) says. With [`breaking: pre-release`](#breaking), such a run releases a pre-release, such as `v2.0.0-beta.1`, in place of a new major version, and never the major version itself.

While [`release-without-tag`](#release-without-tag) is `true`, Cutter releases each commit on trunk or a release branch whose run passes and whose changelog lists something new. To keep a commit that has landed from its release, revert it, or hold the branch's releases, before its run makes the tag: [Stopping a release](#stopping-a-release). To hold changes back before you release them, land them without changelog entries, or behind a flag that is off, until they are ready. To choose each release yourself, set `release-without-tag` to `false`, and push a tag on each commit you release. A run that holds its release, for any cause this section lists, doesn't hold back the commit's changes: Cutter releases them with the next commit it releases.

The run goes through these steps in order. A step that holds the release back writes why, as a notice or a warning and in the summary, doesn't publish anything, and the job succeeds, since nobody asked for this release. First, when a file that states the version, as [Version files](#version-files) lists them, states another, and the run is one that [writes the version on the branch](#the-version-commit), it does so in a commit and doesn't release that version: the run of that commit does. In a run with a cut, "the commit" in these steps is the one that was cut, and history, the changelog, and the settings are those of the run's commit.

1. When GitHub has a published release of the tag already, as after you run the job again, the run records it, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes, or, when it is recorded, has nothing left to do, and says `GitHub has published v0.4.0, and its record is finished.` A tag on the commit that GitHub has published is the commit's release, whatever the changelog calls for: a pre-release that an earlier run released, or a tag you pushed, such as `v1.0.0`, once the run for it has published it, and so is a tag on the [version commit](#the-version-commit) that Cutter put on the commit. The run names that tag in its summary and outputs, the version workflow outputs its version, and the run goes on from this step with it, whatever version its build carries. A run names `v1.0.0` for the commit it is on before GitHub has published it too.
2. No tag of the project is on a commit that comes after this one, and no other tag of the project that GitHub has no published release of is on this commit. Runs end out of order, so a run for an older commit that ends after a newer commit's release releases nothing, and a tag you pushed on the commit, such as `v1.0.0`, is released by the run for that tag. Even when `v1.0.0` is the version this run names, it leaves that release to the run for the tag. When that run stops, the tag's version is used up, and a later commit's run releases the commit's changes, unless the tag is [`v1.0.0`](#a-v100-tag-with-no-release). With [`breaking: pre-release`](#breaking), a tag of a pre-release that GitHub has no published release of doesn't count, since no run releases it.
3. Your CI workflow has a job that calls [the cut workflow](cut.md), or [the version workflow](version.md), at the same commit of Cutter as the release workflow and with the same changelog and packages, and that job output the version this run would release. This holds for a release with no artifact too. Your build jobs built the commit it cut, or built with its `version` output, so the files carry that version. A cut commit has one parent, the run's commit, and changes nothing but the lines that state a version in the version files, each from a lower one: Cutter compares the two trees before it tags the commit.
4. Every other job of this run succeeded, on its latest attempt, and this run uploaded the artifact you name, with at least one file, as steps 4 and 7 of a run for a tag check.
5. Nothing on the branch, as it stands at that moment, holds the release back: no later commit reverts a change that this commit contains, and the settings file at the branch's tip doesn't turn releases off, as [Stopping a release](#stopping-a-release) describes. Cutter asks right before it makes the tag. When the tag is on the commit already, as after an earlier try of this run, Cutter doesn't ask, and finishes the release.
6. Cutter tags the commit with an annotated tag of the version, such as `v0.4.0`, whose message is its name, as `github-actions[bot]`, with the run's token. GitHub takes that tag when the tips of your branches have each of the commit's workflow files, as the tip of the run's branch does until a later push changes one. Where GitHub refuses it for the workflow files, Cutter tags with the token of your [GitHub App](#a-github-app), and without one it holds the release, and a later commit's run releases the changes. For your default branch, the run then writes a notice, and for any other branch, such as a release branch, or trunk once `stable` is your default branch, it also files an issue: [Issues for a person](#issues-for-a-person). When the tag is on the commit already, as after an earlier try of this run, Cutter doesn't make one.
7. Cutter publishes the release, as step 8 of a run for a tag does: the same title, the notes from your changelog, the artifact's files, and `SHA256SUMS`.
8. Cutter records the release and moves `stable`, as steps 9 and 10 of a run for a tag do.

The release looks as one from a pushed tag does: the tag's name and annotation, the release's title, notes, and files, its record commit, and the outputs, with `true` for `published` and `record`. The summary says `Published the release v0.4.0 of 4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.`

A tag made with the run's token doesn't start a workflow run. A tag made with a GitHub App's token starts the workflows that run on a push of it, so your CI runs for the tag, and its `release` job ends with a notice that it has nothing left to do, before step 2.

What a run writes when it holds the release:

| Message | Kind | Cause |
| - | - | - |
| `4f2a9c1 would release as v0.4.0, but this run has no record of what its build was given, so its files may carry another version, and Cutter releases nothing: add a job that calls setdef/Cutter/.github/workflows/cut.yml, have your build jobs check out its commit output, and put the job in the needs of your build jobs and your release job` | notice | The run has no job that calls the cut workflow or the version workflow. [Publish what your CI builds](../how-to/publish-ci-artifacts.md) shows one. |
| `the artifact cutter-version, which says what this run's build was given, could not be downloaded, so Cutter releases nothing from 4f2a9c1: run the release job again, or a later commit's run releases its changes` | warning | The run has the record of the cut or version workflow, and downloading it failed. Cutter doesn't write a [version commit](#the-version-commit) on the branch either, since the run may have cut one. |
| `the version workflow ran Cutter at c0ffee0, and the release workflow at 1a2b3c4, so Cutter releases nothing: pin both at one commit` | warning | The two `uses:` lines pin different releases or commits of Cutter. |
| `the version workflow's changelog input differs from the release workflow's, so Cutter releases nothing: give both the same changelog input` | warning | The two workflows read different changelogs. The same holds for the `packages` input. |
| `the version workflow named no v0.4.0 for this run's build, so its files may carry another version, and Cutter releases nothing: a later commit's run releases 4f2a9c1's changes` | warning | The version workflow output another version, or none, as when a tag was pushed between the two jobs, or GitHub failed it. |
| `the version workflow's record in this run is no JSON object, so Cutter releases nothing` | warning | The artifact `cutter-version` holds something other than the version workflow's record: text that isn't JSON, or JSON that isn't an object, such as an array. |
| `the cut workflow cut no v0.4.0 in this run, as the summary of its job says, so Cutter releases nothing: a later commit's run releases 4f2a9c1's changes` | warning | Something [held the cut back](cut.md#what-holds-a-cut-back), a request to GitHub failed there, or a tag was pushed after the cut, so that this run calls for another version. |
| `the release workflow has a changelog input, which the cut workflow doesn't read, so Cutter releases nothing: move changelog into .config/cutter.yml, which both read` | warning | The cut workflow takes its settings from the file alone. The same holds for the `packages` input. |
| `7c6b5a4 isn't 4f2a9c1 with nothing but versions written into its version files: it changes README.md, where a commit that writes versions changes only the version files' lines that state them, from lower ones, so Cutter releases nothing from it` | warning | The commit that the cut's record gives isn't one that the cut workflow makes, as when a job of yours uploads an artifact named `cutter-version`. What is wrong with it stands after the colon. |
| `the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 0.3.2, and lib/invoice/version.rb is a symbolic link, or is in a folder that is one, so Cutter can't write 0.4.0 into them in a commit that no branch holds, and releases nothing: put the version-files setting right` | warning | The cut can't write the file. For one under `.github/workflows/`, the message says that the run's token can't change it. Cutter files the release's issue. |
| `v0.4.1 is on 5b0c1d2, which comes after 4f2a9c1, so Cutter doesn't release v0.4.0 from 4f2a9c1: no release comes after a newer one` | notice | A newer commit's run released, or a tag is on a newer commit. |
| `v0.5.0 points at 4f2a9c1 already, so the run for that tag releases it, unless that run stops, and then a later commit's run releases 4f2a9c1's changes` | notice | You pushed another tag on the commit, and GitHub has no release of it yet. |
| `v0.4.0 points at 9c8b7a6, which this run didn't build, so it leaves the release to the run that does: when that one stops, a later commit's run releases the changes` | notice | You ran the job again for a commit whose [version commit](#the-version-commit), here `9c8b7a6`, has the tag already, and GitHub has no release of the tag yet. Another run built that commit, or an earlier cut of this one did. Or, in a run with a [cut](cut.md), you pushed the tag on the run's commit, whose version files state another version, and the run for that tag [says so](#a-run-for-a-tag-you-push). |
| `v1.0.0 points at 4f2a9c1 already, so the run for that tag releases it, and until GitHub publishes that release, Cutter releases no later commit` | notice | You pushed `v1.0.0` on the commit, and GitHub has no release of it yet. |
| `v1.0.0 has no published release, so Cutter releases nothing from 4f2a9c1 until GitHub publishes one: if the run for v1.0.0 stopped, run its release job again` | notice | [A `v1.0.0` tag with no release](#a-v100-tag-with-no-release) is on an earlier commit. |
| `GitHub has no branch trunk, which Cutter takes for your mainline branch, so Cutter releases nothing: give that branch's name as trunk in .config/cutter.yml, such as trunk: main` | warning | GitHub has no branch of trunk's name: [A trunk that GitHub doesn't have](#a-trunk-that-github-doesnt-have). Cutter files an issue. |
| `test did not pass in this run, so v0.4.0 is not released` | warning | A job of the run failed or was skipped, or is still running. |
| `9d8e7f6 on trunk reverts 5b0c1d2, which 4f2a9c1 contains, so Cutter doesn't release v0.4.0 from 4f2a9c1: the run of 9d8e7f6, or of a later commit, releases the other changes when it passes` | notice | A later commit on the branch reverts a change that the run's commit contains, or the run's commit itself, and then the message leaves out `which 4f2a9c1 contains`: [Stopping a release](#stopping-a-release). |
| `release-without-tag is false in .config/cutter.yml at 9d8e7f6, the tip of trunk, so Cutter doesn't release v0.4.0 from 4f2a9c1: once a push to trunk sets it to true or takes it out, the run of that commit, or of a later one, releases the changes when it passes` | notice | The settings file at the branch's tip holds the branch's releases: [Stopping a release](#stopping-a-release). |
| `Cutter can't use .config/cutter.yml at 9d8e7f6: title is not a string; Cutter can't tell whether trunk holds its releases, so Cutter doesn't release v0.4.0 from 4f2a9c1: put the file right, and the run of that commit, or of a later one, releases the changes when it passes` | warning | Cutter [can't use](#the-settings-file) the settings file at the branch's tip. |
| `GitHub allows this repository's runs 61 more requests until 17:05 UTC, too few to release v0.4.0 from 4f2a9c1 and record it beside this run's other releases and your other workflows, so Cutter leaves it to a later run` | notice | Too few of the requests that GitHub allows your repository's runs in an hour are left: [Many packages in one run](#many-packages-in-one-run). |
| `GitHub has no branch release/1.0 any more, so Cutter doesn't release v1.0.1 from 4f2a9c1` | notice | Someone deleted the branch while the run was going. |
| `this run uploaded no artifact named release` | warning | The artifact is missing, or holds a file the release can't publish, with the messages [Why a run stops](#why-a-run-stops) gives for a run for a tag. |
| `GitHub refused the run's token a tag at 4f2a9c1, whose workflow files differ from those on the default branch, so Cutter releases nothing from 4f2a9c1: trunk is the default branch, so the next commit's run releases its changes` | notice | GitHub refused the run's token the tag, you didn't give an App, and the run is for your default branch, here `trunk`. A later push to trunk changed a workflow file before this run ended, so that push's run releases the changes, and Cutter files no issue. |
| `GitHub refused the run's token a tag at 4f2a9c1, whose workflow files differ from those on the default branch, so Cutter releases nothing from 4f2a9c1: a later commit's run releases its changes, or give the release workflow a GitHub App with the app-id input and the app-private-key secret` | notice | GitHub refused the run's token the tag, you didn't give an App, and the run is for another branch than your default branch, as when a later push to that branch changed a workflow file before this run ended. Cutter files an issue. |
| `the app-id input is set, but the release step got no app-private-key secret` | warning | GitHub refused the run's token the tag, and the App has a problem, with the messages [Why a run stops](#why-a-run-stops) gives for the record step. |

With two or more packages, a run for trunk writes these for each package it holds back. A message that isn't about one package, such as the one for a tag that GitHub refuses for the workflow files, it writes once.

A run that holds its release then finishes an older release, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes. When GitHub fails a request before the release is published, the run succeeds and leaves the release, as [When GitHub fails a run for a branch](#when-github-fails-a-run-for-a-branch) describes.

### Stopping a release

Until a run makes its tag, a push to the branch stops its release, however far the run has got. The steps are in [Stop a release](../how-to/stop-a-release.md). It takes the right to push to the branch, and nobody has to cancel a run, delete a tag, or change a setting on GitHub.

| What you push to the branch | What it holds back | What ends the hold |
| - | - | - |
| A revert of a commit | The release of every commit that contains the reverted one. A person's revert and the build cop's count alike. | A revert of the revert. |
| `release-without-tag: false` in [the settings file](#the-settings-file) | Every release of a run for the branch, the runs of commits whose settings file has `true` included. | A push that takes the line out, or sets `true`. |

Right before it makes the tag, Cutter reads the branch's newest commit from GitHub. When it finds a hold, it doesn't tag the commit or publish anything, and says in a notice and in the summary which revert or which setting holds the release. The job succeeds, so the build cop doesn't blame a commit for it, and the version isn't used up.

The changes that are left come out by themselves, with the first commit after the revert, or after the hold ends, whose run passes, under the version that their entries call for. When nothing is left to release, Cutter releases nothing.

- **What counts as a revert.** Cutter goes by [the build cop's rule](build-cop.md#how-the-build-cop-tells-a-revert): the commit's message has the line `This reverts commit SHA.`, and its files are exactly what a revert of the other commit makes. A fix pushed on top of the bad commit, a revert of part of it, and a commit that only mentions its SHA hold nothing. Use the setting in those cases.
- **Release branches.** A push holds the releases of the branch it is pushed to. To hold a release line, push the revert or the setting to its branch, such as `release/1.0`.
- **Several packages.** In a repository of several [packages](#packages), a revert holds each package whose files the reverted commit changed, and releases of the others go on. A package's files are its changelog and what is in the changelog's folder, apart from the folders of packages further in. A file outside the folder of every package counts as every package's, as does a commit whose list of files is at GitHub's limit of 3,000. The setting holds every package.
- **A commit whose settings file has `false`.** Its run releases nothing, whatever the branch's newest commit has.
- **The version commit.** A run doesn't write a version for a change that the branch has reverted since. The setting doesn't hold the version commit back, as [The version commit](#the-version-commit) says. When Cutter wrote the version before the revert landed, the files may state a higher version than the changes that are left call for, and releases wait until you put the files back: [A version higher than the preview](#a-version-higher-than-the-preview).
- **After the tag.** A push that lands once Cutter has made the tag doesn't stop that release, and Cutter finishes it. A commit reverted after its release is a matter for the next release.
- **A tag you push.** Cutter releases it whatever the branch holds.
- **When Cutter can't tell.** When a request to GitHub or a git fetch fails, or Cutter can't use the settings file at the branch's tip, the run releases nothing and warns, and a later run releases the changes.
- **The `release-without-tag` input.** Only the key in the settings file counts at the branch's tip, since GitHub gives a run the inputs of the commit it is for.

### When GitHub fails a run for a branch

No commit makes a request to GitHub fail, and [the build cop](build-cop.md) reverts a commit for a job that fails twice on a branch and passes at the commit before. So a run for a branch doesn't fail when a request to GitHub or a git command fails: the job succeeds, with `false` for `published` and `record`, and writes a warning and a line of the summary. What becomes of the release depends on the failure:

| What failed | What the run writes | What releases the changes |
| - | - | - |
| A request that may succeed later, as after a status of 5xx, 408, or 429, a 403 that GitHub gives for a rate limit, whether its headers or only its message say so, a dropped connection, a TLS error, or no answer that Cutter can read; or a git command | `GitHub answered 500 to GET /repos/acme/invoice/actions/runs/7/jobs; a later run for trunk releases what this one left` | The next run for the branch, or this run's job, when you run it again. |
| A request that GitHub refuses with any other status of 4xx, or a git fetch it refuses with 401, 403, or 404, as it does for a token without the permission or a tag that a rule forbids | `GitHub answered 403 to POST /repos/acme/invoice/git/refs; no run for trunk gets past this until you put the cause right`, and an issue | The next run after you put the cause right. |
| Any request after the run tagged the commit, before GitHub published the release | `GitHub answered 500 to POST /repos/acme/invoice/releases; run the release job again`, and an issue | This run's job, when you run it again before a later commit is released: it goes on from the tag. Otherwise a later commit's run releases the changes under a higher version, and the tag stays without a release. |
| The download of Cutter or its Ruby, before Cutter starts | `Cutter or its Ruby could not be downloaded; a later run of the release job releases what this one left` | The next run for the branch, or this run's job, when you run it again. |

With two or more packages, a request that fails for one package's release, or for its version files, doesn't hold back the others.

A run for a branch still fails for what a commit can put right: a [settings file](#the-settings-file) or a `packages` input that Cutter can't use, or an event it doesn't run for. [Why a run stops](#why-a-run-stops) lists their messages.

### A `v1.0.0` tag with no release

Only the run for the tag releases 1.0.0, so a later commit released while that run waits, or after it stopped, would take what 1.0.0 lists under another version. A run for a branch therefore releases nothing, and doesn't write a [version commit](#the-version-commit), when the highest version tag on the commits before the run's commit is `v1.0.0` and GitHub has no published release of it. It writes the notice `v1.0.0 has no published release, so Cutter releases nothing from 4f2a9c1 until GitHub publishes one: if the run for v1.0.0 stopped, run its release job again`, and succeeds. Its `commit`, `version`, and `tag` outputs are empty, and so are the outputs of [the version workflow](version.md). It does the same with [`release-without-tag`](#release-without-tag) set to `false`. With [`packages`](#packages), a package's `v1.0.0` tag, such as `invoice/v1.0.0`, holds back that package alone.

Releases go on once GitHub has published the release: when the tag's run stopped, run its `release` job again. To go on without releasing 1.0.0, delete the tag from GitHub, or push a later version's tag on a later commit.

These tags hold nothing back:

- A tag on a commit that is on no branch Cutter releases from, such as one a rebase left behind.
- A `v1.0.0` with a higher version's tag after it, as in a project that tagged its versions before it used Cutter.

A project whose highest tag is a `v1.0.0` from before it used Cutter has to publish a GitHub release of that tag once.

### Several packages from one run

With two or more [packages](#packages), a passing run for trunk releases each package whose line of the summary has a version, all from the commit the run is for. Each package goes through [the steps of a release](#releasing-a-commit-with-no-tag-pushed) apart from the others, so a step that holds one package back, such as a later commit with a tag of that package, doesn't hold back any other. A run that releases any package finishes no older release.

In a run that [writes versions on the branch](#the-version-commit), some packages' version files may state the version to release, and others' an older one. The run releases the first, and then writes the versions of the others in one [version commit](#the-version-commit), whose run releases them. What holds back the writing of one package's version, such as a file that is gone from the branch's tip, holds back no other package's version or release. When the run stops after its releases and before the version commit, the next run for trunk writes those versions.

Each package's release publishes the files of the artifact whose path starts with the package's tag prefix: for `invoice/`, the files in the artifact's folder `invoice/`, and for `gems/invoice/`, those in `gems/invoice/`. A file goes to the package with the longest prefix its path starts with, as a tag does. Each file is published under its file name, as for one project, and the folders of packages that release nothing in the run are left out. A build that puts each package's files in a folder of `release/` named by its tag prefix, and uploads that folder, lays the artifact out so:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: release/
```
<!-- SPDX-SnippetEnd -->

| Message | Kind | Cause |
| - | - | - |
| `the artifact release holds README.txt, which is under no package's tag prefix: put each package's files in a folder of the artifact named by its tag prefix` | warning | A file's path doesn't start with any package's tag prefix, so Cutter can't tell whose release it belongs in. The run doesn't release any package. |
| `the artifact release holds no file under receipt/` | warning | The artifact holds files, and none of them is the package's. The run releases the other packages. |

The summary has a line for each release, such as `Published the release invoice/v0.4.0 of 4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.`, and the [`releases`](#outputs) output holds each one, while `commit`, `version`, and `tag` stay empty. The record step records each release in a separate commit, such as `chore: record invoice/v0.4.0 in the changelog`, and starts your CI workflow on trunk after each. The carry step carries each package's fixes onto that package's lines.

A run for a package's tag, or for a package's release branch, releases that package alone, and publishes every file of the artifact, as for a repository of one project.

#### Many packages in one run

GitHub allows all runs of your repository 1,000 API requests an hour together, and a run that releases many packages can use them up: [Cost](#cost). A tag uses its version up, so Cutter makes one only when enough requests are left to publish its release and record it. It looks at what GitHub says is left before each package, and again right before the tag, and leaves some to your other workflows.

When too few are left, the run doesn't release the package, and its summary says which package it leaves, how many requests are left, and until when. The same holds in a repository of one project. The changes aren't lost, and no version is used up: the next run for the branch releases them. Cutter starts your CI on trunk after it records a release, so a run that released any package brings the next one about. A run that released none doesn't start another, and then the changes wait for the next push, or for you to run the job again once the hour is over.

GitHub may refuse requests for a short time too, as when many come at once. When it does so between the tag and the published release, Cutter waits as long as GitHub asks, up to 5 minutes in a run, and repeats the request. When GitHub asks for longer, [the release waits for the job to run again](#when-github-fails-a-run-for-a-branch).

## Version files

Cutter keeps the files that state your project's version, such as a gem's `version.rb` or a crate's `Cargo.toml`, in step with the version it releases, so that the tree of each tag states the version it is tagged as. A project that people install from its git tag needs that: [Keep the version files of a project installed from its tag in step](../how-to/check-version-file.md). When you don't list files, Cutter finds them: [Files Cutter finds](#files-cutter-finds). To choose them yourself, list them in [the settings file](#the-settings-file), under `version-files`. Cutter doesn't run any of your code to read or write them: each file's entry, its declaration, says where the version stands on one line, and Cutter rewrites the version there and leaves every other byte of the file as it was, line endings included.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - path: README.md
    below: "## Install"
    before: 'tag: "v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

### Files Cutter finds

When the settings file has no `version-files` for a project, or there is no settings file, Cutter finds the project's version files in the tree of the run's commit and in that of the release before it, through GitHub's API, each time a run would write or check them. It looks at the files of the kinds in [Declarations](#declarations), by their names:

| File | Its lockfile |
| - | - |
| `version.rb` | `Gemfile.lock` at the gem's root, for a `version.rb` at `lib/NAME/version.rb` below that root, with each `/` after `lib/` a `-` of the gem's name, as `bundle gem` lays a gem out, and each other `Gemfile.lock` in the repository whose `PATH` section locks the gem from its folder, as one at the root of a repository of several gems does. |
| A file whose name ends in `.gemspec` | `Gemfile.lock` beside it, for the gem named as the file is, and each other one that locks the gem from its folder. |
| `package.json` | `package-lock.json` beside it. |
| `Cargo.toml` | `Cargo.lock` in its folder or the nearest folder above it, for the `name` below `[package]`. |
| `pyproject.toml` | `uv.lock` in its folder or the nearest folder above it, for the `name` below `[project]`. |

A file counts when every line its kind describes states the version of the project's release before the run's commit, in the tree that release's tag points at or at the run's commit, and a lockfile's line counts when it states that version there too. Cutter then reads each such file at the run's commit, as it reads a file you list, and leaves out one that is gone from the commit, or whose line it no longer finds there. So Cutter leaves alone a test fixture, an example, or a vendored package that states another version, and a file that keeps a placeholder version because your build stamps the version in. Before your project's first release, Cutter finds nothing; list your files meanwhile if you want them kept.

A file you raise by hand above the release before, such as to `1.0.0`, stays found, since it stated that release's version in its tree, and a run treats it as a file you list that states a higher version: it doesn't write anything, and doesn't release the commit as the version it previews ([A version higher than the preview](#a-version-higher-than-the-preview)). A release whose tagged tree doesn't state its version, as one tagged before Cutter wrote your version files, has nothing for Cutter to find there, so a file you raise before your next release isn't found: push the tag with the commit that raises it, as [Release 1.0.0](../how-to/release-1.0.md) does, or list your files.

In a repository of several [packages](#packages), Cutter finds each package's files under the folder of its changelog alone, so no package takes another's. A lockfile above that folder still counts for a package whose manifest it locks, as a Cargo or uv workspace keeps one lockfile at its root, and so does a `Gemfile.lock` in any folder that locks a package's gem by its path.

`cutter lint --places` lists the lines Cutter finds: [Places Cutter keeps in step](cli.md#places-cutter-keeps-in-step).

What you list replaces what Cutter finds, and with an empty list, Cutter keeps no file in step:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files: []
```
<!-- SPDX-SnippetEnd -->

Cutter doesn't find a file that is a symbolic link, since it doesn't write through one. It doesn't find anything in a tree that GitHub lists only in part, past 100,000 entries or 7 MB, or in a project's folder that holds more than 100 files of these names: list your files there. In a repository of more than 100 files named `Gemfile.lock`, it finds only the one at the gem's root.

### The version commit

A version commit writes a version into your version files and changes nothing else. Cutter makes one in one of two places:

| Your project | The version commit is | It is released by |
| - | - | - |
| Calls [the cut workflow](cut.md) | On the run's commit, and on no branch. The [record commit](#the-record-commit) brings the version to the branch once the release is out. | The run that made it. |
| Calls [the version workflow](version.md), gives the release workflow no [`artifact`](#artifact), and sets [`tag-tested-commits-only`](#tag-tested-commits-only) to `false` | The same. The release job makes it. | The run that made it. |
| Calls the version workflow otherwise | On the branch. | The CI run of that commit, or of a later one. |
| Calls neither, sets `tag-tested-commits-only` to `true`, or sets [`release-without-tag`](#release-without-tag) to `false` | On the branch. | The CI run of that commit, or of a later one, in a project that calls one of the two. Otherwise the run for a tag you push. |

The release job makes a version commit on no branch only once every other job of the run has passed, and only for what [nothing holds back](#releasing-a-commit-with-no-tag-pushed), so with several [packages](#packages), a package that is held back stays out of it. Where the job's token can't write a version file that way, as in a tree that GitHub lists only in part, past 100,000 entries or 7 MB, it writes the version on the branch.

The rest of this section is about a version commit on the branch.

A passing run for trunk or a release branch that would release a version, as [The summary of a run on a branch](#the-summary-of-a-run-on-a-branch) shows it, reads each version file at its commit, declared or found, through GitHub's API. When every file states that version, the run releases it as [Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed) describes. When one states a lower version, the run doesn't release the version, and writes it in a commit on the branch's tip. In a repository of several [packages](#packages), the run does the one or the other for each package: [Several packages from one run](#several-packages-from-one-run). When one states a higher version, it doesn't write, as [A version higher than the preview](#a-version-higher-than-the-preview) describes.

1. Nothing holds the commit back: no later commit on the branch [reverts](#stopping-a-release) a change of the project that the run's commit contains, each file holds the line its declaration describes and states a version Cutter reads, such as `0.3.2`, as [A version higher than the preview](#a-version-higher-than-the-preview) lists them, no tag of the project is on a later commit, or another on this one, and every other job of the run succeeded, as for a release. When [the cut workflow](cut.md) gave your build no commit, as in a run of a project that [tags only tested commits](#tag-tested-commits-only), a job that GitHub skipped counts as one that succeeded. With several packages, what holds one package's version back leaves the others in the commit.
2. Cutter fetches the branch's tip with git, writes the version into each file, and commits, as `github-actions[bot]`, with the message `chore: write v0.4.0 into the version files`. It doesn't write for a project whose files at the tip state another version than at the run's commit: a later commit changed them, and that commit's run decides.
3. It pushes without force, with the run's token. A version commit doesn't change a workflow file, so GitHub takes the push whether or not the branch's workflow files differ from your default branch's. If GitHub refuses it on a branch where they differ, Cutter pushes with your [GitHub App](#a-github-app)'s token, and without an App, the run doesn't write, says so in a notice, and files an issue.
4. After a push with the run's token, it starts your CI workflow on the branch with `workflow_dispatch`, since GitHub doesn't start a workflow for that push. After a push with the App's token, GitHub starts the workflows that run on a push. When you have a per-push workflow, it starts that too, as [The per-push workflow](#the-per-push-workflow) describes.
5. When another push lands first, it starts again from the branch's new tip, up to three tries in all.
6. When it has nothing to write because every file at the branch's tip states the version, and your CI workflow has no run for a push or a `workflow_dispatch` of the tip, it starts your CI workflow on the branch. GitHub can create a run that Cutter asks for on a branch at the commit before one just pushed there, so this is how the commit that states the version gets its run. When you have a per-push workflow, and it has no such run of the tip either, Cutter starts that too.

The run of the version commit, or of any later commit, finds the files stating the version and releases it. So each new version costs one more CI run, and its release waits for that run, which [the cut workflow](cut.md) saves a project with an artifact. A job that calls [the proven-commit workflow](proven.md) lets that run skip the work the parent's run did. The version commit is written whether or not [`release-without-tag`](#release-without-tag) is `true`, and with two or more [packages](#packages) one commit writes every package's version, so a tag you push on it or after it states its version too.

In the version commit, Cutter changes the version on each line you declare, each place an entry with `paths` covers, and each [pin in a lockfile](#pins-in-a-lockfile), and nothing else. Cutter doesn't run a generator or any other command of yours to make it, and doesn't put anything the run built into it, such as a package or a `SHA256SUMS` file. A file you keep in step with the version in another way, such as one a generator writes from it, stays as you last committed it.

### A version higher than the preview

Cutter never lowers a version that you declared. When a declared file states a version higher than the one the run previews for the project, the run doesn't write anything for that project and doesn't release the commit as that version, and a notice lists each such file, what it states, and the version the run previews. It doesn't file an issue, since the files are ahead because you chose that. The versions are compared number by number, so `0.10.0` is higher than `0.4.0`. With two or more [packages](#packages), a package whose files are higher is left alone, and the version commit writes the others.

So raising the files by hand is how you choose a version Cutter never picks, such as 1.0.0: write it into the files, in the commit you tag or an earlier one, and no run writes it back, whether or not the tag is pushed yet. Once the version the run previews is higher than the files state, as after you release 1.0.0 and a fix calls for 1.0.1, the next run writes it ([Release 1.0.0](../how-to/release-1.0.md)).

Cutter reads a version of three numbers, none with a leading zero, and a pre-release of the form it makes, in the file's spelling ([Declarations](#declarations)), whatever your [`breaking`](#breaking) setting. A file that states any other version, such as `1.0.0-rc.1`, `1.02.0`, or `2.0.0-beta.1` in a `version.rb`, can't be compared with the preview, so the run doesn't release and files the release's issue, as for a file with no line its declaration describes.

### A run for a tag you push

A run for a tag reads each version file in the tagged tree, declared or found, after it checks the tag's version against the changelog, and doesn't release when one doesn't state the tag's version. It stops with a message that lists each such file and what it states, and files the release's issue, as for any stop of a run for a tag: [Why a run stops](#why-a-run-stops). A tag's version is used up once it is pushed, so write the next version into the files, and release that one.

### Declarations

Each entry of `version-files` has a `path`, from your repository's root, by the rules of `changelog`, and either a `kind` or the texts around the version on its line. An entry with `paths` in place of `path` covers every place in many files: [Places in many files](#places-in-many-files).

| Key | Value |
| - | - |
| `path` | The file's path, such as `lib/invoice/version.rb`. Cutter doesn't write a file through a symbolic link. |
| `paths` | In place of `path`, a pattern of paths, such as `docs/**/*.md`: [Places in many files](#places-in-many-files). |
| `kind` | One of the kinds in the table that follows, whose line Cutter knows. |
| `name` | For the kinds `Gemfile.lock`, `Cargo.lock`, and `uv.lock` alone, which state the versions of many packages, and only for them: the name of your package, such as `invoice`, as its gemspec, `Cargo.toml`, or `pyproject.toml` states it. |
| `before` | The text right before the version on its line, such as `VERSION = "`. Empty means the version starts its line. |
| `after` | The text right after the version, such as `"`. Empty means the version ends its line. |
| `below` | Optional: the text a line starts with, after the spaces and tabs that indent it, after which Cutter looks, such as `[package]`. Cutter looks up to the next line, indented as that line is, that starts with this text's first character, so below `[package]` it stops at the next TOML table, below `## Install` at the next heading, and below `"": {` in a JSON file at the next key of the object that holds it. |

Every text is literal, compared byte for byte, and never a regular expression. The version's line is the first line, below the `below` line when there is one, that holds `before`, then a version, then `after`. A version is a digit, then letters, digits, `.`, `+`, and `-`, up to 256 bytes. A declaration has a `path` or `paths`, never both. With a `path`, it has `before` and `after` both, with `below` or without, or a `kind` alone, with a `name` where the kind takes one. With `paths`, it has `before` and `after` both, with `below` or without. No text may hold a line break, and `below` and `name` may not be empty.

Cutter writes a version of three numbers, such as `2.0.0`, alike in every file. It writes a pre-release of [`breaking: pre-release`](#breaking) as each kind's tool writes it, and reads a pre-release in that spelling alone, whatever your `breaking` setting:

| Files | Cutter writes and reads `2.0.0-beta.1` as |
| - | - |
| `version.rb`, `gemspec`, and `Gemfile.lock` | `2.0.0.pre.beta.1`, as RubyGems writes it. Bundler refuses a frozen install when `Gemfile.lock` states `2.0.0-beta.1`. |
| `pyproject.toml` and `uv.lock` | `2.0.0b1`, as uv writes it. |
| `package.json`, `package-lock.json`, `Cargo.toml`, and `Cargo.lock` | `2.0.0-beta.1`. |
| A file you declare with `before` and `after` | `2.0.0-beta.1`. |

| `kind` | The line Cutter finds |
| - | - |
| `version.rb` | `VERSION = "0.4.0"`, as `bundle gem` writes `lib/NAME/version.rb`. |
| `gemspec` | `.version = '0.4.0'`, as in `spec.version = '0.4.0'`. A gemspec that reads `VERSION` from `version.rb`, as `bundle gem` writes it, needs no entry. |
| `package.json` | `"version": "0.4.0"`. |
| `Cargo.toml` | `version = "0.4.0"`, below `[package]`. Cutter finds no version's line in a `Cargo.toml` whose `[package]` has `version.workspace = true`: declare the workspace's root, below `[workspace.package]`. |
| `pyproject.toml` | `version = "0.4.0"`, below `[project]`. |
| `Gemfile.lock` | Two lines: `    invoice (0.4.0)`, your gem's line under `PATH`, and `  invoice (0.4.0)` under `CHECKSUMS`, for the `name` `invoice`. In a `Gemfile.lock` with no `CHECKSUMS` section, as an older Bundler writes one, it finds the line under `PATH` alone. It also covers each line where another gem in the lockfile requires yours at exactly its version, such as `      invoice (= 0.4.0)`: [Pins in a lockfile](#pins-in-a-lockfile). |
| `Cargo.lock` | `version = "0.4.0"`, below `name = "invoice"`, for the `name` `invoice`. |
| `uv.lock` | `version = "0.4.0"`, below `name = "invoice-tools"`, for the `name` `Invoice_Tools` or `invoice-tools`: uv writes a project's name in lowercase, with `-` for each run of `-`, `_`, and `.`, and Cutter writes the `name` so before it looks for it. |
| `package-lock.json` | Two lines: `"version": "0.4.0"`, the first in the file, and `"version": "0.4.0"` below `"": {`, your package's entry in `packages`, however the file is indented. It doesn't take a `name`. |

[`cutter lint`](cli.md#cutter-lint) reports a tracked `Gemfile.lock` that a gem's `version-files` leaves out, a file or a line your entries describe that isn't there, and a line that states a version Cutter can't read. `cutter lint --places` lists every place Cutter keeps in step.

Bundler, Cargo, and uv refuse a locked install whose lockfile states another version of your package than its manifest: `BUNDLE_FROZEN=true bundle install`, `cargo build --locked`, and `uv sync --locked` fail. npm's `npm ci` passes, and `npm install` writes both lines again. So declare a lockfile beside the manifest it locks, and Cutter writes both in one version commit.

Each kind is a declaration Cutter ships, or two for a kind of two lines, so a kind it lacks is one you write yourself, as the `README.md` entry in the example does. A file that states the version on several lines needs one declaration for each line that a `before`, an `after`, and a `below` can tell apart; one that states it across several lines, or on a line no such texts tell apart, can't be declared.

A repository of one project gives `version-files` at the top level of the file. A repository of several packages gives each package's in its entry of `packages`, and at the top level, beside `packages`, those that [every package shares](#entries-every-package-shares):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
packages:
  - prefix: invoice/
    changelog: gems/invoice/CHANGELOG.md
    version-files:
      - path: gems/invoice/lib/invoice/version.rb
        kind: version.rb
```
<!-- SPDX-SnippetEnd -->

Like `backports`, the top-level `version-files` is read whichever of the file and the inputs holds the other settings, so when a file holds only `version-files`, the five settings come from the inputs. With a [`packages`](#packages) input that lists packages, Cutter refuses the top-level key: move the packages into the file.

Leave the files you declare out of your [`record-command`](#record-command). The record step runs it on the branch as it stands after the release, where a later version commit may have written a higher version.

### Places in many files

An entry with `paths` keeps every place in step that states your version between the same two texts, however many files hold one, such as the install line in each page of your documentation:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - paths: docs/**/*.md
    before: 'tag: "v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

The two forms differ:

| | An entry with `path` | An entry with `paths` |
| - | - | - |
| Files | The one at the path | Every file git tracks that the pattern matches, but no symbolic link |
| Places | The first line that holds `before`, a version, and `after` | Every such place, of which a line may hold several |
| Versions | Whichever version the line states | The version of the release before the run's commit, or the one your version files state there |

`paths` is a pattern from your repository's root. `*` stands for any text within the name of one file or folder, and `**` for any number of folders, so `docs/*.md` matches `docs/install.md` alone, and `docs/**/*.md` matches `docs/how-to/install.md` too. A pattern that ends in `**` matches every file below. Every other character stands for itself, `?`, `[`, and `{` included, and `*` matches a name that starts with a period as any other.

With `below`, Cutter looks in each file below the first line that starts with that text, as for a `path`, and in a file with no such line, it finds nothing.

Cutter changes a place only when it states one of two versions, compared as versions of the form it reads: that of your project's release before the run's commit, or one that your version files state at that commit, those you list with a `path` or that Cutter finds. The second is what they state once Cutter wrote a version that isn't released yet. So a place you set to another version on purpose, such as `tag: "v0.1.0"` in a page about upgrading, stays as it is. When no file with a `path` states your version, Cutter also takes a place that states a version higher than the release before, in an entry of which no place states that release. Before your project's first release, Cutter changes only a place that states the same version as your version files.

> [!WARNING]
> Write texts that only your project's places hold. With `before: "v"`, a page's `v0.4.0` of another project is a place of yours whenever your release before is 0.4.0 too, and Cutter writes your next version there.

A place on a line that an entry with `path` declares is that entry's alone. An entry with `paths` doesn't take a `kind`, and writes a pre-release as `2.0.0-beta.1`.

An entry that covers no place is a problem, as a line that isn't in its file is: a run for a branch doesn't release that version and files the release's issue, and a run for a tag stops. A run for a tag you push also stops when a place still states the release before, and the message gives the file and the line.

Before you release, [`cutter lint`](cli.md#places-cutter-keeps-in-step) says how many places each entry covers, and `cutter lint --places` lists them.

The files that all of your entries with `paths` match may be at most 200 together, a file that two entries match counted once. Cutter reads each with one request to GitHub, once in a run, and GitHub allows your repository's runs 1,000 requests an hour together. With more, Cutter writes nothing and releases nothing, and says how many files the entries match.

### Entries every package shares

In a repository of several [packages](#packages), each entry of `version-files` at the top level of the file, beside `packages`, applies to every package. In its `path`, `paths`, `before`, `after`, and `below`, `{package}` stands for the package's tag prefix without its slash, such as `invoice` for `invoice/`, or `gems/invoice` for `gems/invoice/`. With this file, Cutter keeps in step each line of each `needs.yml` that pins a package of the repository, such as `invoice: "0.4.0"`, and the install line in each package's README:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
packages:
  - prefix: invoice/
    changelog: gems/invoice/CHANGELOG.md
  - prefix: receipt/
    changelog: gems/receipt/CHANGELOG.md
version-files:
  - paths: gems/*/needs.yml
    before: '{package}: "'
    after: '"'
  - paths: gems/*/README.md
    before: 'tag: "{package}/v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

When you add a package, or a pin between two, these entries cover it. Quote a value that starts with `{package}`, since YAML reads a `{` there as the start of a mapping.

- **Beside each package's files.** The entries add to the package's `version-files`, or, when it has none, to the [files Cutter finds](#files-cutter-finds). A place that one of the package's entries with a `path` declares is that entry's alone.
- **Each package's versions.** Cutter compares a place with the release before of the package whose name it holds, and with what that package's files state, as [Places in many files](#places-in-many-files) says. An entry with a `path` covers one line for each package, whichever version the line states.
- **The whole name.** Where a text starts or ends with `{package}`, the name may not go on: `{package}: "` finds `invoice: "` for `invoice`, and not in `pdf-invoice: "0.4.0"`, since a letter, a digit, `_`, or `-` before or after the name makes it another's.
- **A package with no such place** is no problem, as one that no other requires. An entry of which no package has a place that states a version stops each release, with the message `version-files[0], whose paths are gems/*/needs.yml, covers no place that states a version of any package`.
- **`{package}` is required.** Cutter refuses a file with an entry here that has none, since two packages would write their versions in one place. An entry in one package's `version-files` is that package's alone, and there, as in a repository of one project, `{package}` stands for itself.

### Pins in a lockfile

When one gem of your repository requires another at exactly its version, `Gemfile.lock` states that version again under the gem that requires it, as `      invoice (= 0.4.0)` under `    receipt (1.2.0)`. In each `Gemfile.lock` you list with its kind or Cutter finds, Cutter writes the version there too, in the same commit, so `BUNDLE_FROZEN=true bundle install` keeps working. You don't list these lines.

Cutter changes such a line only when it states the version of the release before, or the version your version files state at that commit, as they do when Cutter wrote one that isn't released yet. A gem that requires another version of yours, such as `invoice (= 0.2.0)` or `invoice (~> 0.4)`, keeps it. When you list such a line yourself, with its `before` and `after`, Cutter goes by that entry alone.

The gem that requires yours also states the version in its gemspec, and Cutter doesn't look for it there: have the gemspec read the version, or list its line.

### What a run says

| Message | Kind | Cause |
| - | - | - |
| `the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 0.3.2, so Cutter doesn't release v0.4.0 from 4f2a9c1: it wrote v0.4.0 into them in 9c8b7a6 on trunk, and started ci.yml there` | notice | Cutter pushed the version commit with the run's token. After a push with the App's token, the message ends `where the push starts your workflows`. |
| `the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb has no line its declaration describes, so Cutter can't write 0.4.0 into them, and doesn't release v0.4.0 from 4f2a9c1: put the version-files setting right` | warning | A declared file holds no line its declaration describes, or isn't a file at the commit. Cutter files the release's issue. |
| `the version files at 4f2a9c1 don't all state 0.4.0: version-files[1], whose paths are docs/**/*.md, covers no place that states 0.3.2, so Cutter can't write 0.4.0 into them, and doesn't release v0.4.0 from 4f2a9c1: put the version-files setting right` | warning | An entry with `paths` covers no place: [Places in many files](#places-in-many-files). The number counts the entries from 0. Cutter files the release's issue. |
| `the version files at 4f2a9c1 don't all state 0.4.0: the paths of version-files match 312 files, and Cutter reads at most 200 in one run, so Cutter can't write 0.4.0 into them, and doesn't release v0.4.0 from 4f2a9c1: put the version-files setting right` | warning | Your entries with `paths` match too many files. For a tree that GitHub lists only in part, past 100,000 entries or 7 MB, the message says that Cutter can't match the paths. Cutter files the release's issue. |
| `lib/invoice/version.rb states 1.0.0, higher than 0.4.0, which this run previews as v0.4.0, so Cutter writes nothing into the version files at 4f2a9c1 and releases nothing from 4f2a9c1 as v0.4.0: it never lowers a version` | notice | A declared file states a version higher than the one the run previews: [A version higher than the preview](#a-version-higher-than-the-preview). With several files, the message lists each such file before `higher than`, such as `lib/invoice/version.rb states 1.0.0, VERSION states 0.5.0, higher than 0.4.0`. Cutter doesn't file an issue. |
| `the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 1.02.0, and Cutter reads a version only as three numbers, none with a leading zero, or as a pre-release of the form it makes, in the file's spelling, so it can't tell whether 1.02.0 is higher than 0.4.0, and doesn't release v0.4.0 from 4f2a9c1: write a version it reads, such as 0.4.0, into the files that state one` | warning | A declared file states a version Cutter doesn't read, such as `1.02.0` or `1.0.0-rc.1`: [A version higher than the preview](#a-version-higher-than-the-preview). With several such files, the message gives each version they state, such as `whether 1.02.0 or 1.0.0-rc.1 is higher`. Cutter files the release's issue. |
| `…, and a later commit on trunk changed them, so Cutter doesn't release v0.4.0 from 4f2a9c1: that commit's run decides` | notice | The files on the branch's tip state another version than at the run's commit. When they state the version the run previews, your CI workflow has a run for the tip. |
| `…, but 9c8b7a6, the tip of trunk, states it, with no run of ci.yml, so Cutter doesn't release v0.4.0 from 4f2a9c1, and started ci.yml there` | notice | Every file at the branch's tip states the version, and GitHub lists no run of your CI workflow for a push or a `workflow_dispatch` of the tip. |
| `…, and trunk moved under every try to write them, so Cutter doesn't release v0.4.0 from 4f2a9c1: a later run writes them` | notice | Three pushes lost races. |
| `…, and git push failed, so Cutter doesn't release v0.4.0 from 4f2a9c1: a later run writes them` | warning | git failed to push, and GitHub gave no refusal. |
| `…, and GitHub refused the push to trunk: [remote rejected] (protected branch hook declined), so Cutter doesn't release v0.4.0 from 4f2a9c1` | warning | GitHub refused the push, as for a rule of the branch's, or a declared file isn't a file at the tip, or is a workflow file, which the run's token can't change. Cutter files the release's issue. |
| `…, and ci.yml did not start there: GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/ci.yml/dispatches; the next run on trunk tests 9c8b7a6` | warning | The commit that states the version is on the branch, and GitHub didn't start your CI workflow there, or, for a tip with no run, didn't list its runs. |
| ``GitHub refused the push to release/1.0: [remote rejected] (refusing to allow a GitHub App to create or update workflow `.github/workflows/ci.yml` without `workflows` permission), and the workflow files there differ from those on the default branch, so Cutter can't write the version files there: give the release workflow a GitHub App with the app-id input and the app-private-key secret`` | notice | GitHub refused the run's token the push, and you gave no App. Cutter files an issue: [Issues for a person](#issues-for-a-person). |

`…` stands for the start of the first message, up to `0.3.2`. A run for a branch that can't fetch the branch with git warns `git fetch failed; a later run for trunk releases what this one left`, or gives GitHub's refusal of the fetch and files an issue, as [When GitHub fails a run for a branch](#when-github-fails-a-run-for-a-branch) describes.

## Carrying fixes to release lines

Each fix that releases from trunk reaches the people who use an older minor version too, on the lines your backport policy keeps living. Cutter cherry-picks it onto each such line, the line's CI tests it, and a passing run of the line releases the patch, as [Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed) describes. Nobody cuts a branch, cherry-picks, or pushes a tag.

- **A fix** is a commit on trunk that adds entries under `### Fixed` or `### Security` in `## [Unreleased]`, and none under another heading or marked `**Breaking:**`. A commit that adds a feature with its fix isn't carried, since a line releases patches alone. A commit that only rewords an entry adds none, so it isn't carried. Cutter compares the entries of a commit's changelog with its first parent's by where they stand, so an entry reworded where it stood isn't an added one, whatever else the commit changes, and neither is one added in the same stretch of lines that rewords another, where Cutter can't tell which is new. Cherry-pick such a fix onto the line yourself, with `git cherry-pick -x`. A fix that adds entries under `### Security` alone is a security fix, one that adds entries under `### Fixed` alone is a fixed one, and one that adds entries under both goes to the lines that either kind's rules cover.
- **A release line** is a minor version, such as 1.0 or 0.11, below the minor version of trunk's newest release, that has a tag, whether or not GitHub has a release of the tag. Its branch is `release/1.0`, or for a package of the [`packages`](#packages) input, the package's tag prefix and then `release/1.0`, such as `invoice/release/1.0`. A package's lines are judged among that package's tags alone.
- **A living line** is one that your backport policy covers for at least one kind of fix: [The backport policy](#the-backport-policy).

### The backport policy

The `backports` setting of [the settings file](#the-settings-file) says which lines live, for each kind of fix apart, since a project may carry security fixes further back than other fixes. This policy carries a fixed fix onto the newest line, and a security fix onto the newest line of each of the two newest major versions and onto every line released within the last year, and ends `release/1.0` after June 30, 2027:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  fixed:
    - newest-minors: 1
  security:
    - newest-majors: 2
    - released-within-days: 365
  end-of-life:
    release/1.0: "2027-06-30"
```
<!-- SPDX-SnippetEnd -->

| Key | What it holds |
| - | - |
| `fixed` | The rules for the lines a fixed fix goes to: a list of mappings, each of one rule. A line lives for the kind when any rule covers it. When left out, it takes [the default](#the-default-policy). When empty, `[]`, Cutter carries fixed fixes nowhere. |
| `security` | The same, for security fixes. |
| `end-of-life` | For each line, by its branch, such as `release/1.0` or `invoice/release/1.0`, the last day on which it takes a fix of either kind, written `YYYY-MM-DD` in quotes, in UTC. From the next day on, the line doesn't take a fix, whatever the rules cover. An entry for a branch that isn't a line of your project caps nothing. |

Each rule takes a whole number above 0 as its N:

| Rule | The lines it covers |
| - | - |
| `newest-minors: N` | The newest N lines. With trunk's newest release at 2.3.0, and lines 2.2, 2.1, 2.0, 1.4, and 1.3, `newest-minors: 2` covers 2.2 and 2.1. |
| `newest-majors: N` | The newest line of each of the newest N major versions. With the same lines, `newest-majors: 2` covers 2.2 and 1.4. Every version below 1.0.0 is of major version 0, so with trunk at 1.1.0, and lines 1.0, 0.12, and 0.11, it covers 1.0 and 0.12. |
| `released-within-days: N` | Each line whose first version, X.Y.0, GitHub published a release of within N days of the run. A line whose X.Y.0 has no published release, as when its run stopped, is covered by no such rule. |

Cutter works out which lines live from the policy and your tags in each run that carries, and doesn't store anything.

#### The default policy

With no `backports` setting, or no settings file, Cutter follows the default policy, which has no end-of-life date:

| Your lines | A fixed fix goes to | A security fix goes to |
| - | - | - |
| One or more from 1.0 on, such as 2.2, 2.1, 1.4, 1.3, and 0.9 | The newest line, here 2.2. | The newest line of each of the two newest major versions from 1 on, here 2.2 and 1.4. |
| All below 1.0, such as 0.11 and 0.10 | No line. | The newest line, here 0.11. |

From 1.0 on, that is this policy:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  fixed:
    - newest-minors: 1
  security:
    - newest-majors: 2
```
<!-- SPDX-SnippetEnd -->

Once you write these rules in your settings file, they cover a line below 1.0 as they do any other. With trunk at 0.12, this policy also carries fixed fixes onto 0.11.

Other lines take fixes only where your `backports` setting covers them. That includes your last line below 1.0, such as 0.12, once 1.1.0 is out: until then, it is your newest line, and takes security fixes. A fix still reaches a line only where it applies and the line's CI passes.

When a `backports` setting has no `fixed` or `security`, Cutter uses the default rules for that kind, so a file that holds only `end-of-life`, or only `security`, keeps the default for the kind it lacks, and `end-of-life` caps the default rules as it caps yours. To carry a kind nowhere, give it an empty list. This turns carrying off:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
backports:
  fixed: []
  security: []
```
<!-- SPDX-SnippetEnd -->

There is no other way to turn it off.

### When a line begins and ends

A line's branch is cut when the line first takes a fix. When a run publishes a release from trunk, and a living line with no branch lacks a fix of a kind it takes, Cutter cherry-picks the fixes onto the line's newest tag, such as `v1.1.2`, and pushes them as the new branch `release/1.1`, then starts your CI workflow there. The newest tag counts even when you deleted its release on GitHub. The line releases the patch once that CI passes. Where Cutter writes your versions on the branch, a [version commit](#the-version-commit) on the line comes first. A living line that has every fix it takes doesn't get a branch. A branch that exists already, as one you cut yourself, is the line's, as it is.

The policy retires a line: once no rule covers it, or after its end-of-life date, Cutter doesn't carry anything more onto it, whether or not its branch exists, and closes the line's open issue, such as one that 0.6.2 filed titled `` `release/1.1` was not cut, and fixes for it wait for you ``. For a retired line whose branch exists, the summary says `release/1.0 takes no fix, since the backport policy keeps it living for neither kind.` A branch with no tag of its minor version, such as `release/1.5` with no `v1.5.0` or later patch, isn't a line, since lines come from your tags: Cutter doesn't carry anything onto it, doesn't mention it, and closes an open issue for it. Deleting a branch doesn't retire a line: a line the policy keeps living gets its branch back, cut from its newest tag, when it next takes a fix. Delete a retired line's branch when nobody needs it; its tags stay.

### Which runs carry

Two kinds of run of the `release` job carry fixes, after the record step:

| The run | What it carries |
| - | - |
| One that published a release from trunk, whether for a tag you pushed or with no tag pushed | That release's fixes, onto every living line below it, each of a kind the line takes, cutting the branch of a line that has none. |
| A run for a line's branch, on the line's tip, whose other jobs each passed or were skipped | Every fix the line lacks of trunk's newest release, of a kind it takes, onto that line, while the policy keeps it living. |

A line lacks each fix on trunk since its branch began, or since its newest tag when it has no branch, up to trunk's newest release, whose SHA is in no line `(cherry picked from commit SHA)` of a commit on the line, as `git cherry-pick -x` writes it. A fix that a person cherry-picked onto the line with `-x` counts as carried, and so does one the build cop reverted there. A fix that trunk itself reverted before the release isn't carried, since trunk's release no longer has its change. The fix's SHA is in a line `This reverts commit SHA.` in the message of a commit of the release. When trunk applies the fix again, as by reverting the revert, the commit that does so is the fix.

For each line with a branch, the run looks at the CI run on the line's tip first. A line with no branch has no such run, so Cutter carries onto its newest tag as onto a tip that passed:

| The CI run on the line's tip | What Cutter does |
| - | - |
| Passed | Carries every fix the line lacks, oldest first, in one push. |
| Hasn't ended | Nothing. That run carries once it passes. |
| None | Starts your CI workflow on the line, whose run carries once it passes, and your [per-push workflow](#the-per-push-workflow) when that has no run of the tip either. |
| Failed, and the tip is a fix Cutter carried | Nothing more. It waits for the build cop to revert that fix, as the next section describes. |
| Failed, and the tip reverts a fix Cutter carried, with another fix Cutter carried left above the line's last passing run | Nothing. The build cop reverts the fix that is left, and the next CI run on the tip tells. |
| Failed for any other cause, or the tip reverts a fix Cutter carried and no other is left above the line's last passing run | Nothing, and doesn't start a CI run there: the line is broken. |

In a run for the line's branch, another job of the run that failed or was canceled means the tip failed. Cutter doesn't carry anything or file an issue, and the summary says `release/1.0 carries nothing from its CI run on 3d9e0f2, whose other jobs didn't pass.` The build cop reverts a red line's fix, and a red line's issue is a separate matter: [A broken line](#a-broken-line).

### What a carried fix looks like

Each fix is a commit on the line with the fix's message and a last line `(cherry picked from commit SHA)` that holds the SHA of the commit on trunk. Its author is the fix's, and `github-actions[bot]` commits it. Its changelog is the line's, with the fix's entries added under their headings in `## [Unreleased]`, and every other section as it was. The line's CI run then calls for a patch, such as `v1.0.4`, which its passing run releases, or, where Cutter writes your versions on the branch, the passing run of the [version commit](#the-version-commit).

Cutter skips a fix on a line, and says so in the summary, when its cherry-pick conflicts in a file other than the changelog, when the line has its change already, or when the line's changelog has no `## [Unreleased]` heading, isn't a file, or isn't UTF-8. Each later run that carries onto the line tries the fix again. To keep a fix off a line for good, cherry-pick it there with `-x` and revert it.

### When a carried fix fails the line's CI

Cutter pushes carried fixes onto the line itself, and the line's CI tests them. When that run fails, the [build cop](build-cop.md) handles it as any red run: it runs the failed jobs again, finds the fix that fails, and reverts it. The reverted fix keeps its `(cherry picked from commit SHA)` line on the branch, so Cutter doesn't carry it there again, and the next fixes follow once the line's CI passes.

That needs the build cop to guard the line with `revert: true`. Its `branches` input guards `release/*` by default, and a package's lines need their pattern in it, such as `invoice/release/*`. On a line that the build cop doesn't guard, a failed fix stays on the tip, Cutter doesn't carry anything more there, and an issue titled `` `release/1.0` waits for a revert of a fix `` says to revert it with `git revert`.

### A broken line

A line whose tip's CI run failed for a cause other than a carried fix, such as a tool its build downloads that is gone, doesn't get a fix, and Cutter doesn't spend a CI run on it. So does a line whose tip reverts a fix Cutter carried and whose CI run on that tip failed, when no fix Cutter carried is left above the line's last passing run for the build cop to revert: the revert put the line back as it was, and it still fails. An issue titled `` `release/1.0` is red, and fixes wait for it `` says so. Put the line right with a commit of yours: its passing run carries every fix the line lacks, in order, and closes the issue. Or retire the line, with an end-of-life date in the [backport policy](#the-backport-policy).

### When GitHub refuses the push

GitHub refuses the push of carried fixes in every run when a rule on `release/*` applies to `github-actions[bot]` with no bypass, when the token may not push, or when the GitHub App isn't installed on your repository. When GitHub refuses the push in one of these ways, or refuses to make the App's token, Cutter doesn't carry anything more onto the line, and files an issue titled `` `release/1.0` can't take carried fixes, and they wait for you ``, which gives GitHub's answer. Put what GitHub refused right: the line's next passing run carries every fix it lacks, in order, and closes the issue. A push that fails for a cause a later run may not meet, as another push that came first, a failed connection, or a 5xx status, only warns, as does a rate limit on making the App's token, and a later run carries the fixes.

### When GitHub refuses the fetch

Cutter fetches trunk's commits that a line lacks with git. When GitHub refuses that fetch with a status of 401, 403, or 404, as it does for a token that may not read your repository, as when the permissions of the job that calls the release workflow lack `contents`, every run is refused the same way. Cutter doesn't carry anything onto the line, and files an issue titled `` `release/1.0` can't be read, and fixes wait for you ``, which gives GitHub's answer. Put what GitHub refused right: the line's next passing run carries every fix it lacks, in order, and closes the issue. A fetch that fails for another cause, such as a 5xx status, a timeout, or a failed connection, only warns, and a later run carries the fixes.

Git tells Cutter the status of a fetch and nothing else of GitHub's answer, so Cutter can't tell a 403 that is a rate limit from a refusal of your setup. A fetch that GitHub answers with such a 403 files the issue too, and the line's next passing run, once its fetch gets past, closes it. The record step's fetch is read the same way, and files the release's issue.

### Workflow files that differ

A line's workflow files differ from your default branch's once trunk changes one after the line began. Once the line has a branch, GitHub still takes Cutter's push of carried fixes from the run's token, since the branch's tip has the line's workflow files. Without a [GitHub App](#a-github-app), GitHub can refuse two pushes:

- **The push that cuts the line's branch,** when a workflow file of the line's newest tag is at no branch's tip.
- **The push of a fix that changes a workflow file,** when no branch's tip has the file as the line would then have it.

Where GitHub refuses the run's token and the workflow files differ, Cutter pushes with the App's token, after which GitHub starts the workflows that run on a push. Without an App, it doesn't carry anything onto the line, and says so in a notice and in an issue titled `` `release/1.0` needs a GitHub App, and fixes wait for it ``.

You can put either right without an App, as an account that may push workflow changes. For a line with no branch, cut the branch at the line's newest tag. The line's next passing run, or the next release from trunk, carries the fixes. When you know that a version will need fixes, cut its branch before trunk changes a workflow file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git push origin 'v1.0.3^{commit}:refs/heads/release/1.0'
```
<!-- SPDX-SnippetEnd -->

For a fix that changes a workflow file, cherry-pick it onto the line with `git cherry-pick -x`.

### The release of Cutter that a line pins

GitHub runs a line's CI from the workflows on the line's branch, which Cutter cuts at the line's newest tag. The release of Cutter that runs there is the one those workflows pin, and not the one on trunk. Cutter v2.8.0 and earlier release nothing from a line below 1.0: once the line's CI passes, the summary says `3d9e0f2 can't release as v0.11.2: it is on no branch Cutter releases from.`

To have such a line release, change the pins on its branch, as an account that may push workflow changes: [Fix a version below 1.0.0](../how-to/patch-release.md#fix-a-version-below-100). Do so on every line that still takes fixes before you put a line below 1.0 under `end-of-life`. A run for a line also reads the settings file on your default branch, and an earlier release of Cutter than the one these pages describe may stop at such a key.

### What the summary says

Each line the run looks at gets a line of the summary, such as:

```text
Carried 7c1e5ab and 9d2f3b1 onto release/1.2 in 3d9e0f2, and started ci.yml there.
Cutter skipped on release/1.1 7c1e5ab, since its cherry-pick conflicts in lib/invoice/total.rb.
release/1.1 lacks no fix of the kinds it takes, up to v1.3.0.
Cut release/2.0 from v2.0.4 with 9d2f3b1 carried onto it in 4e1a7c3, and started ci.yml there.
release/1.0 takes no fix, since the backport policy keeps it living for neither kind.
```

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `artifact` | string | empty | The name of the artifact that the calling run uploads with the files a release publishes. Empty means no files and no `SHA256SUMS`: [`artifact`](#artifact). |
| `title` | string | your repository's name | The start of each release's title. The release of `v0.4.0` is titled `TITLE 0.4.0`. A package's release is titled with its tag prefix instead: [`packages`](#packages). Deprecated: give `title` in [the settings file](#the-settings-file) instead. |
| `changelog` | string | `CHANGELOG.md` | The path of your changelog, from the repository's root. With the `packages` input, each package's line holds its changelog instead. Deprecated: give `changelog` in [the settings file](#the-settings-file) instead. |
| `record-command` | string | empty | A shell command that the record step runs after it dates the changelog, to raise the version in your version files. Empty means no command runs. Deprecated: [`version-files`](#version-files) keeps your version files in step before the tag. |
| `packages` | string | empty | The packages of a repository that holds several, each released apart from the others, one line each: [`packages`](#packages). Empty releases the repository as one project. Deprecated: give `packages` in [the settings file](#the-settings-file) instead. |
| `release-without-tag` | boolean | `true` | Whether a run for trunk or a release branch releases the commit it is for: [`release-without-tag`](#release-without-tag). Deprecated: give `release-without-tag` in [the settings file](#the-settings-file) instead. |
| `app-id` | string | empty | The ID, or client ID, of the GitHub App that tags a commit, or moves `stable`, when the run's token can't, as [A GitHub App](#a-github-app) describes. Empty means no App. |
| `app-environment` | string | empty | The name of the environment of your repository that holds the `app-private-key` secret, which the release job references, as [A GitHub App](#a-github-app) describes. Empty means none. |

The workflow takes one secret, `app-private-key`, which may be left out: the private key of the App whose ID `app-id` holds, as [A GitHub App](#a-github-app) describes.

When your repository has the file `.config/cutter.yml`, and the file holds at least one of `title`, `changelog`, `record-command`, `packages`, and `release-without-tag`, the run reads those five settings from it, and none of those five inputs: [The settings file](#the-settings-file). The five inputs, and `record-command` wherever it is given, are deprecated: [Deprecated settings](#deprecated-settings).

### The settings file

`.config/cutter.yml`, at your repository's root, holds five of the inputs in one place that the release workflow reads, and the [cut](cut.md) or [version workflow](version.md) too, so you don't give any of them twice. Its keys are the inputs' names: `changelog`, `packages`, `record-command`, `title`, and `release-without-tag`. Each key takes what its input takes, by the input's rules, except `packages`, which is a list of mappings, each with the keys `prefix` and `changelog`, in place of the input's lines. The settings of the example in [`packages`](#packages) are:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
packages:
  - prefix: invoice/
    changelog: gems/invoice/CHANGELOG.md
  - prefix: receipt/
    changelog: gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

Each step of each run reads the file through GitHub's API, at the commit the run is for, before anything else it asks GitHub. Right before a run for a branch makes a tag, it also reads `release-without-tag` at the branch's tip: [Stopping a release](#stopping-a-release). When the commit has the file, and the file holds at least one of the five keys:

- Cutter takes all five settings from the file, and ignores those five inputs, whatever you give them. GitHub hands a called workflow an input's default when the caller gives none, so Cutter can't tell an input you gave from its default, and says nothing of one.
- A key the file lacks gets the default in [Inputs](#inputs), not the input's value. With a file that holds only `title: Invoice`, Cutter releases the repository as one project, with `CHANGELOG.md`, no record command, the title `Invoice`, and `release-without-tag` `true`.
- The cut or version workflow's record holds the file's changelog and packages, so the release job compares what the two read as it compares their inputs.

Without the file, or with a file that holds none of the five keys, such as one that holds only a `build-cop` key, the five inputs work as [Inputs](#inputs) says. Cutter can't tell an input you gave from its default for one key, but a file with none of the five keys says nothing of these workflows, so Cutter takes the inputs then, and a project that moved only its build cop settings into the file keeps reading the `changelog` and `packages` it gave in `with:`. `artifact`, `app-id`, `app-environment`, and the secret stay inputs, since GitHub reads them before any step runs.

The file takes these keys too, which no input of these workflows has. Cutter reads them from the file whether the five settings come from the file or from the inputs, so with a file that holds only keys of this table, the five come from the inputs:

| Key | What it holds |
| - | - |
| `trunk` and `stable` | The names of your branches: [`trunk` and `stable`](#trunk-and-stable). |
| `version-files` | The files that state your project's version: [Version files](#version-files). |
| `backports` | Which older versions take fixes: [The backport policy](#the-backport-policy). |
| `tags-without-v` | Whether your tags have a `v`: [`tags-without-v`](#tags-without-v). |
| `tag-tested-commits-only` | Which commits Cutter may tag: [`tag-tested-commits-only`](#tag-tested-commits-only). |
| `breaking` | What a breaking entry releases from 1.0.0 on: [`breaking`](#breaking). |
| `winget` | Which package on WinGet your releases go to, and which GitHub account proposes them: [Settings](winget.md#settings). |
| `build-cop` | The [build cop's](build-cop.md#the-settings-file) settings. The release workflow reads one of them, `per-push-workflow`: [The per-push workflow](#the-per-push-workflow). The version workflow doesn't read any. Both refuse a `build-cop` key that the build cop couldn't use. |

Cutter can't use a file:

- over 512 KiB, which it refuses before it parses it;
- that isn't YAML, such as one with a syntax error;
- that Ruby's YAML reader, Psych, refuses when it loads it safely: an alias, a value it would make an object of, such as the date `2027-06-30` or the symbol `:invoice` (put the value in quotes to make it a string), or nesting too deep for it;
- whose document isn't a mapping, as an empty file's isn't, or with a key that isn't a setting, a value of the wrong type, a changelog path that is empty or has an empty part, `.`, or `..`, a tag prefix the `packages` input would refuse, or two packages with one prefix;
- with a version file that has neither a `path` nor `paths`, or both, or `paths` with a `kind`, a `kind` Cutter doesn't know, a `kind` together with a `before`, `after`, or `below`, neither a `kind` nor a `before` or `after`, a text with a line break, or an empty `below`, or with an entry of the top-level `version-files` beside packages that has no `{package}`: [Entries every package shares](#entries-every-package-shares);
- with a `winget` that [the WinGet workflow](winget.md#settings) can't use;
- with a `trunk` or `stable` whose name Cutter refuses: [`trunk` and `stable`](#trunk-and-stable);
- with a backport rule that isn't a mapping of exactly one of `newest-minors`, `newest-majors`, and `released-within-days`, a rule's N that isn't a whole number above 0, an `end-of-life` key that isn't a line's branch, such as `release/1.0` or `invoice/release/0.11`, or an end-of-life date that isn't a real day written `YYYY-MM-DD`.

Cutter stops every run for such a file, a run for a branch it previews nothing on included, as it does for a `packages` input it can't read, and doesn't file an issue. The message gives the key's path, or Psych's words for what it found, with a line and a column for a syntax error, such as `Cutter can't use .config/cutter.yml at 4f2a9c1: packages[0].prefix has no letter or digit to title its releases with`. For a key longer than 64 characters, which no setting has, the message gives its first 64, in quotes and followed by `...`.

> [!NOTE]
> Cutter reads the file as Psych reads YAML, which follows YAML 1.1, and an editor that checks it against the schema follows YAML 1.2, so the two read some plain values differently, such as `yes`, `no`, `on`, `off`, and `1:30` (`true`, `false`, and 5400 in YAML 1.1, strings in YAML 1.2) and `0o17` and `1e3` (strings in YAML 1.1, numbers in YAML 1.2): put such a value in quotes to give both the same string. Cutter takes what Psych returns, so for a file with several documents it uses the first, for a key given twice it uses the last value, and a merge key `<<` merges.

Cutter publishes a JSON Schema of the file, `schema/cutter.schema.json`, JSON Schema draft 2020-12, beside its workflows, so that an editor completes and checks the file. Point your editor at the schema of the release of Cutter you pin, whose raw address is `https://raw.githubusercontent.com/setdef/Cutter/`, the release's tag, and `/schema/cutter.schema.json`. If you pin a commit, its full SHA goes in the tag's place. The schema can't say that two packages may not share a prefix or an identifier on WinGet, or that [`trunk` and `stable`](#trunk-and-stable) may not clash with each other or with a package's release branches, so only Cutter refuses those.

### Deprecated settings

A later major version of Cutter will remove two ways to configure the release and version workflows. Until then, both work as they did, and a run says so in a notice.

| Deprecated | Replaced by |
| - | - |
| The `changelog`, `packages`, `record-command`, `title`, and `release-without-tag` inputs of the release workflow, and the `changelog` and `packages` inputs of the [version workflow](version.md) | The key of the same name in [the settings file](#the-settings-file), which both workflows read, so you give each setting once. `cutter init` writes the file from your workflows' inputs, and lists the inputs to delete: [Set up a project with `cutter init`](../how-to/cutter-init.md). |
| `record-command`, as an input or as a key of the settings file | `version-files` in the settings file, with which Cutter writes your project's version into the files that state it, in a commit before the tag, with no command to run: [Version files](#version-files). |

The release step writes the notices, in a run for a tag and in a run for a branch alike, once it has read the settings, and writes them to the summary and to the log, as [The log of a run](#the-log-of-a-run) says. The version, record, and carry steps write none, so a run says each once, whatever workflows it calls.

| Message | Kind | Cause |
| - | - | - |
| ``The changelog, packages, record-command, title, and release-without-tag inputs are deprecated, and a later major version of Cutter will remove them. `cutter init` moves them into .config/cutter.yml, which the release and version workflows both read: https://github.com/setdef/Cutter/blob/trunk/docs/reference/release.md#the-settings-file`` | notice | The settings come from the inputs, and you gave at least one of the five a value other than its default. |
| `record-command is deprecated, and a later major version of Cutter will remove it. version-files in .config/cutter.yml keeps your version files in step before the tag: https://github.com/setdef/Cutter/blob/trunk/docs/reference/release.md#version-files` | notice | The record command isn't empty, whether it comes from the input or from the settings file. |

GitHub hands a called workflow an input's default when the caller gives none, so Cutter can't tell an input you gave from its default, and a default gets no notice: `release-without-tag: true`, `changelog: CHANGELOG.md`, and an empty `title`, `packages`, or `record-command`. When the settings file holds any of the five keys, Cutter ignores the inputs and doesn't give a notice for them. A run that gives both notices writes the notice for the inputs first, then the one for `record-command`.

The notices change nothing else. A run with a deprecated setting releases what it released before, and neither notice is a warning or a failure.

### `artifact`

With the input left out, or empty, Cutter publishes each release with its notes and no files, and doesn't write `SHA256SUMS`, since a file of the checksums of no files would list nothing. The release job doesn't download an artifact, so your CI workflow needs no job that uploads one, and no step of Cutter checks for one. Leave it out for a project that people install straight from its git tag, which builds nothing to publish: GitHub attaches the tagged tree to every release as its source code archives. The setting [`tag-tested-commits-only: false`](#tag-tested-commits-only) has the release job write the version into your version files itself, in a commit that it tags in the same run. Every other step goes as it does with an artifact.

Naming an artifact that this run didn't upload, or that holds no file, still stops the run, since naming an artifact and uploading nothing is a mistake: `this run uploaded no artifact named release`. To publish no files, leave the input out.

Neither is a way to mark a commit as one not to release. With the input left out, a passing run for a branch releases its commit with its notes alone. When you name an artifact and a run for a branch uploads none, the run holds its release with a warning, as it does when another job fails, and Cutter releases the commit's changes with the next commit it releases: [Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed). In a run for a branch that calls for no version, where the `versions` output of the [cut](cut.md) or [version workflow](version.md) is `{}`, your build can skip the upload, and Cutter doesn't report a missing artifact.

With an artifact named, every file in the artifact is published under its file name, whether it sits at the artifact's top level or in a folder. A run for trunk with two or more packages publishes each package's folder in that package's release: [Several packages from one run](#several-packages-from-one-run). Two files with one name in different folders stop the run, and so does a name with a newline or a backslash. A file named `SHA256SUMS` in the artifact stops the run too, since Cutter writes that one. So does a symbolic link, since it could point outside the artifact's folder: upload the file itself.

The calling run uploads the artifact with [`actions/upload-artifact`](https://github.com/actions/upload-artifact), in a job the `release` job needs. That job builds the commit that the [cut workflow](cut.md) gives, or builds with the version that the [version workflow](version.md) outputs, which on a tag run are the tag's: [Publish what your CI builds](../how-to/publish-ci-artifacts.md).

### `record-command`

Deprecated: a later major version of Cutter will remove `record-command`, as an input and as a key of the settings file. [`version-files`](#version-files) keeps your version files in step before the tag, with no command, and a run that has a record command says so in a notice: [Deprecated settings](#deprecated-settings). A value that exists only after a release, such as the released commit, is in the `release` job's [outputs](#outputs), which a later job of yours reads as `needs.release.outputs.commit`: [Use the release's outputs in a later job](#use-the-releases-outputs-in-a-later-job).

The command runs with `bash`, in a checkout of the branch the release is recorded on, with these variables set:

| Variable | Holds |
| - | - |
| `CUTTER_VERSION` | The released version, such as `0.4.0`. |
| `CUTTER_PREVIOUS_VERSION` | The version of the release before it on that branch, or empty for the first release. |
| `CUTTER_CHANGELOG` | The path of the changelog the release is recorded in. For a repository's one project, the `changelog` input's path, such as `CHANGELOG.md`. For a package, the path its line holds, such as `gems/invoice/CHANGELOG.md`. |
| `CUTTER_TAG_PREFIX` | For a package's release, its tag prefix, such as `invoice/`. Not set for a repository's one project. |

Any other variable whose name starts with `CUTTER_` is internal to Cutter, and may change in any release.

The command also sees the environment that GitHub gives the record step, such as `GITHUB_REF_NAME` and `GITHUB_SHA`. In a run for a branch that [finishes a release](#finishing-a-release-on-a-later-run), those hold the run's branch and commit, not the release's tag and its commit, so read the release's version from `CUTTER_VERSION`. Neither the run's token nor a GitHub App's key is in it: Cutter reads both from standard input, and leaves them out of the environment.

The first `ruby`, `gem`, and `bundle` on the command's `PATH` are those of the Ruby that Cutter runs on, Ruby 4.1.

Whatever files the command changes go into the record commit with the changelog. A command that exits with a status other than 0 stops the record, and the release stays published. The record step then warns and succeeds, and a later run runs the command again, as [Why a run stops](#why-a-run-stops) says. For a gem whose version lives in `lib/invoice/version.rb` and `Gemfile.lock`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      artifact: release
      record-command: |
        sed -i "s/VERSION = \".*\"/VERSION = \"$CUTTER_VERSION\"/" lib/invoice/version.rb
        sed -i "s/^    invoice ([^)]*)/    invoice ($CUTTER_VERSION)/" Gemfile.lock
```
<!-- SPDX-SnippetEnd -->

The command runs on the record step's runner. It's your code, in your repository: write it as you would any other step.

### `release-without-tag`

Deprecated as an input: give `release-without-tag` in [the settings file](#the-settings-file). The key takes `true` or `false` as the input does.

With `true`, the default, a run for trunk or a release branch releases the commit it is for when its changelog lists something new, as [Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed) describes. With `false`, such a run only previews, and you release by pushing a tag. In the settings file, the branch's newest commit counts too: once it has `false`, no run for the branch makes a tag, whatever the commit it is for has, so a push of `false` holds releases that are on their way: [Stopping a release](#stopping-a-release). A tag you push releases through the run for that tag either way.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      artifact: release
      release-without-tag: false
```
<!-- SPDX-SnippetEnd -->

### `trunk` and `stable`

Two keys of [the settings file](#the-settings-file), which no input has. Each takes the name of a branch of your repository, and you may give either, both, or neither:

| Key | The branch whose name it holds | Default |
| - | - | - |
| `trunk` | The one that everyone commits to. Cutter releases from it, and the [build cop](build-cop.md) guards it by default. | `trunk` |
| `stable` | The one that Cutter keeps at your highest release from 1.0.0 on: [Moving `stable`](#moving-stable). | `stable` |

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
stable: production
```
<!-- SPDX-SnippetEnd -->

With this file:

- Everything these pages say of trunk holds for `main`. Cutter does nothing on a branch called `trunk`: a run there is [a run for another branch](#a-run-for-another-branch).
- Everything they say of `stable` holds for `production`. Cutter leaves a branch called `stable` as it is.
- Messages, summaries, and issues have the names `main` and `production`.

Give the name in these places too, since GitHub or the build cop reads it there:

- **`on:` in your workflows,** such as `branches: [main, "release/**"]`. GitHub doesn't run CI for a push to a branch that `on:` leaves out.
- **The build cop's `branches`,** when you list them. The build cop guards the branches in the list and no others: [Inputs](build-cop.md#inputs).
- **The branch rules of an environment** that a job of Cutter's references, as with [`app-environment`](#a-github-app).

A run takes the names from the settings file at the commit it is for, with one exception: a run for a release branch, such as `release/1.0`, or for the tag of a patch on one, takes them from the newest commit on your default branch. It takes every other setting from its own commit, and [`tag-tested-commits-only: true`](#tag-tested-commits-only) from either. So you don't have to change the settings file of a release branch cut before you gave a name. The branch's workflows have to pin a release of Cutter that reads the keys, though: an earlier one works only with branches called `trunk` and `stable`.

A key takes any name that git takes for a branch, one with a slash or a dot included, except those that Cutter needs for something else. `trunk: trunk` and `stable: stable` do the same as leaving the key out. Cutter stops every run for a file with a name it refuses, as [The settings file](#the-settings-file) describes, and [`cutter lint`](cli.md#cutter-lint) reports the name. The message starts with the key at fault, here one of the two:

| The name | The message ends |
| - | - |
| One that git refuses, such as `a..b` | `trunk is not a name that git takes for a branch` |
| `bisect`, or one under `bisect/` | `stable is a name that the build cop needs for the bisect/ branches it tries commits on` |
| `release` alone, one that ends in `release/X.Y`, or one under that. `release/next` is accepted. | `trunk is a name that Cutter needs for the branches of release lines, such as release/1.0` |
| One whose last part is a version, such as `v1.0.0`, `invoice/1.0.0`, or `v1.0.0-rc.1`. `v2.x` is accepted, and so is `1.0` in quotes. | `trunk is a name that a version's tag may have, such as v1.0.0, and GitHub could take one for the other` |
| One that YAML doesn't read as text, such as `1.0` without quotes | `trunk is not a string` |
| The same name for both, whether the file holds both or one is the default | `stable is trunk's name too, and one branch can't be both; trunk is called trunk when the file has no such key` |
| One under the other, such as `main` and `main/stable` | `stable can't be a branch beside trunk's, since git keeps no branch under another branch's name` |
| A folder of a package's release branches, such as `gems` with the prefix `gems/invoice/`, for the packages in the settings file | `trunk is a folder of a package's release branches, such as invoice/release/1.0, and git keeps no branch under another branch's name` |

For a file on your default branch, which a run for a release branch reads the names from, the message says so: `Cutter can't use .config/cutter.yml on production, the default branch: trunk is not a string`.

To change a name later, follow [Rename trunk or `stable`](../how-to/rename-a-branch.md).

#### A trunk that GitHub doesn't have

When GitHub has no branch of the name you gave trunk, or, without the key, no branch called `trunk`, Cutter releases and records nothing. A run for any branch but a `bisect/` one succeeds, and warns:

```text
GitHub has no branch trunk, which Cutter takes for your mainline branch, so Cutter releases nothing: give that branch's name as trunk in .config/cutter.yml, such as trunk: main
```

When the branch that GitHub doesn't have is `main`, the message ends at `.config/cutter.yml`, without the example.

For a release branch, the warning goes on with `; a run for a release branch reads the name on the default branch, stable`, where the last word is your default branch. The run files [an issue](#issues-for-a-person). A run for a tag whose commit isn't on trunk stops with the same message. The build cop stops too, unless you list the branches it guards: [The settings file](build-cop.md#the-settings-file). A run for a pull request doesn't look.

### `tags-without-v`

A key of [the settings file](#the-settings-file), which no input has. It takes `true` or `false`, and the default is `false`.

With `true`, each tag of your project is the version alone, such as `0.4.0`, and each tag of a [package](#packages) is its tag prefix and the version, such as `invoice/0.4.0`. With `false`, or without the key, each is `v` and the version, such as `v0.4.0` or `invoice/v0.4.0`, as everywhere else on this page.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
tags-without-v: true
```
<!-- SPDX-SnippetEnd -->

Cutter reads and makes tags of that one form, for the repository's one project and for every package. With `true`:

- A run for a branch tags the commit it releases `0.4.0`, and the `tag` output of the cut or version workflow is `0.4.0`.
- Cutter releases a tag you push when its name is the version alone, such as `1.0.0`. It stops the run for a tag named `v1.0.0`, as it stops a run for any tag whose name isn't a version: `v1.0.0 is not a version such as 0.4.0`.
- Cutter doesn't count a `v` tag as a release of the project, so such a tag is never the release before a commit.
- The record commit's message is `chore: record 0.4.0 in the changelog`, and the version commit's is `chore: write 0.4.0 into the version files`.

Run your CI workflow for pushes of tags of that form: in its `on.push.tags`, give `'[0-9]*'` in place of `'v*'`, and for a package `'invoice/[0-9]*'`. In [Release 1.0.0](../how-to/release-1.0.md), the tag ruleset's target is `1.0.0`, not `v1.0.0`.

> [!WARNING]
> **Set it before your first release.** Cutter doesn't read any of the other form's tags, so in a project with `v` tags, turning it on leaves Cutter with no release before the next commit: it calls for 0.1.0, as for a first release, and lists every entry under `## [Unreleased]` as new. Turning it off in a project with tags without the `v` does the same.

### `tag-tested-commits-only`

A key of [the settings file](#the-settings-file), which no input gives. It takes `true` or `false`, and leaving it out is a third answer. It says which commits Cutter may tag, in a repository of one project and for each package of several.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
tag-tested-commits-only: true
```
<!-- SPDX-SnippetEnd -->

| What a passing run for trunk or a release branch releases when your version files state an older version | Left out | `false` | `true` |
| - | - | - | - |
| A job calls [the cut workflow](cut.md) | The commit that job made. | The commit that job made. | Nothing. |
| A job calls [the version workflow](version.md), and the release has no [`artifact`](#artifact) | Nothing. | A commit that the release job makes. | Nothing. |
| A job calls the version workflow, and the release has an `artifact` | Nothing. | Nothing. | Nothing. |

A commit that Cutter makes in the run is the run's commit with nothing but the version written. No CI run has tested it as a whole, and it may be [beside your branch](#the-record-commit). Where the table says nothing, the run writes the version in a [commit on the branch](#the-version-commit) and starts your CI there, and the run of that commit releases it.

**Set it to `true`** when something in your CI has to see the very commit that gets the tag, such as a check that signs what it tested. Each new version then costs one more CI run, and its release waits for that run and may take in what others pushed meanwhile. [The proven-commit workflow](proven.md) then lets no run of Cutter's commits skip your tests, those of the record commits included.

**Set it to `false`** when your releases have no artifact, such as those of a plugin that people install from its git tag, and one CI run for each release is enough.

> [!WARNING]
> **With `false`, no job may build or publish anything from the run's own files.** Those state the version before. A job that packs an npm package before the release, or runs `gem push` after it from a plain checkout, would publish the old version under the new release, and Cutter can't see that. A job that comes after the release checks out the commit that was released, `needs.release.outputs.commit`: [Use the release's outputs in a later job](#use-the-releases-outputs-in-a-later-job). When a job before the release has to build, call [the cut workflow](cut.md) instead, and build its commit.

With `true`, a job that calls [the cut workflow](cut.md) may stay. It gives your build the run's commit once the version files there state the version, and no commit before, so that nothing is built that no release will have. In a repository of several [packages](#packages), it gives the commit as soon as one package's files state its version, and `versions` has those packages alone. On the build cop's `bisect/` branches, it goes on giving a commit with a higher version.

A run goes by the setting at the commit it is for. A run for a release branch also goes by the one on your default branch: once that is `true`, no release branch tags a commit that wasn't tested, also one that you cut before you set the key. A tag you push is released the same way with either value.

### `breaking`

A key of [the settings file](#the-settings-file), which no input gives. It takes `auto-release`, the default, or `pre-release`, and holds for the repository's one project and every package.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
breaking: pre-release
```
<!-- SPDX-SnippetEnd -->

| From 1.0.0 on, a passing run for trunk whose changelog calls for a new major version | `auto-release` | `pre-release` |
| - | - | - |
| Releases | The major version, such as `v2.0.0`. | Its next pre-release, such as `v2.0.0-beta.1`, then `v2.0.0-beta.2` for the next run with new entries, numbered from your tags. |
| The release's notes | The entries new since the release before. | Every entry since your last release without a prerelease part, such as `v1.4.0`. |
| Records the release, and moves `stable` | Yes, as [The record commit](#the-record-commit) and [Moving `stable`](#moving-stable) describe. | No: the entries stay under `## [Unreleased]`, and `stable` stays at your last release without a prerelease part. |
| Carries the release's fixes onto your release lines | Yes. | Yes. The first pre-release makes your newest minor version before it, such as 1.4, a release line, as a release of 2.0.0 would, and no pre-release starts a line. |

Before 1.0.0, both raise the minor number for a breaking entry, as [How Cutter picks a version](../explanation/versions.md#before-100) says.

With `pre-release`:

- Cutter creates each pre-release's release as a prerelease, so GitHub never makes it your repository's latest release.
- A run has something to release when the changelog lists something new since the last pre-release, and releases nothing otherwise.
- Each pre-release gets a [version commit](#the-version-commit), as any new version does, so that its tagged tree states its version, in the spelling each file takes: [Declarations](#declarations). A pre-release from [a cut](cut.md) has no record commit to bring its version to trunk, so the record step writes it there in a commit of its own, `chore: write v2.0.0-beta.1 into the version files`, or pushes the released commit when trunk hasn't gone on, and starts your CI workflow. When it can't, the run warns, and the next release writes its version there.
- [The RubyGems workflow](rubygems.md) pushes each pre-release's gems, which `gem build` names as RubyGems spells the version, such as `invoice-2.0.0.pre.beta.1.gem`.
- [The npm workflow](npm.md#dist-tags) publishes each pre-release under the dist-tag `beta`, so `npm install` doesn't take it.
- [The PyPI action](pypi.md) uploads each pre-release's wheels, whose version Python spells `2.0.0b1`, and `pip install` doesn't take it while the project has another version.
- You release the major version by pushing its tag, `v2.0.0`, on a commit whose version files state `2.0.0`, as for [1.0.0](../how-to/release-1.0.md). Its notes list every entry since your last release without a prerelease part, and it is recorded and moves `stable` as any release does: [Release the major version after pre-releases](../how-to/release-major-version.md).
- Cutter doesn't release a tag of a pre-release that you push, such as `v2.0.0-beta.1`: its run stops with `CHANGELOG.md at 4f2a9c1 calls for 2.0.0-beta.2, not 2.0.0-beta.1`. The tag uses its number up. GitHub has no release of it, so no run for trunk holds its release back for the tag, and the run for trunk at its commit releases `v2.0.0-beta.2`.

> [!WARNING]
> **Switching back to `auto-release` releases the major version from trunk.** With `auto-release`, Cutter reads no tag of a pre-release, so after a pre-release such as `v2.0.0-beta.3`, the next passing run for trunk calls for 2.0.0, and Cutter releases `v2.0.0` from trunk, with notes since your last release without a prerelease part, after a [version commit](#the-version-commit) that writes 2.0.0 over the pre-release's version in your version files.

### `packages`

Deprecated as an input: give `packages` in [the settings file](#the-settings-file), as a list of mappings with the keys `prefix` and `changelog`, and each package's `version-files` beside them. The lines below are the input's form.

Each line describes one package: its tag prefix, one or more spaces, and the path of its changelog from the repository's root. Blank lines, and spaces at the start and end of a line, don't count. A tag prefix holds letters, digits, `.`, `_`, `-`, and `@`, in parts between slashes, none of which starts with a period, such as `invoice/`, `invoice-`, or `gems/invoice/`, and at least one of them is a letter or a digit, since each of the package's releases is titled with its prefix. A changelog's path may hold spaces.

For a repository of two gems, `gems/invoice/` and `gems/receipt/`, each with its changelog and its version file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      artifact: release
      packages: |
        invoice/ gems/invoice/CHANGELOG.md
        receipt/ gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

With the input set, each release is of one package, the one whose tag prefix the tag starts with, and the longest such prefix when several match. Cutter passes over another package's tags when it looks for a package's releases: `receipt/v1.2.0` isn't a release of `invoice`, so two packages at one commit can release different versions, or one can release and the other not.

| What | A package's release | A repository's one project |
| - | - | - |
| The tag | The prefix, `v`, and a version: `invoice/v0.4.0` | `v` and a version: `v0.4.0` |
| The version | From the package's changelog and its last tag | From `changelog` and the last `v` tag |
| The title | The prefix without the characters at its end that aren't letters or digits, and the version: `invoice 0.4.0` | `title`, or the repository's name, and the version |
| The changelog that the notes come from and the record dates | The one its line holds | `changelog` |
| The branches it releases from | Trunk, and for a patch, the package's release branch: `invoice/release/X.Y` | Trunk, and for a patch, `release/X.Y` |
| The `record-command`'s `CUTTER_VERSION`, `CUTTER_PREVIOUS_VERSION`, and `CUTTER_CHANGELOG` | The package's versions, and the path its line holds | The versions, and the `changelog` input's path |
| The `record-command`'s `CUTTER_TAG_PREFIX` | The package's tag prefix | Not set |

A tag that doesn't start with any package's prefix, such as `v0.4.0`, stops the run, and so does an input that has a prefix twice, a line without a changelog, or a prefix without a letter or digit, on every run. With the input set, Cutter reads neither `title` nor `changelog`.

One job calls the release workflow for every package, so the run has one release job, whichever package its tag is of, and the check that every other job passed works as for one project. Your CI workflow runs for each package's tags, and on a tag run builds the package whose prefix the tag starts with: [Release one package of several](../how-to/release-packages.md).

### A GitHub App

Cutter asks GitHub for every tag, branch, and push with the run's token. In a public repository, GitHub takes one when each workflow file at its commit, each file in `.github/workflows`, is at the tip of some branch, with the same path and content. The files may be on several branches, and a file that the commit lacks doesn't matter. GitHub refuses one at a commit with a workflow file that no branch's tip has, even when a tag's commit has it. So a release branch whose workflow files differ from trunk's releases without an App, and so does trunk once `stable` is your default branch.

These are the steps that GitHub can refuse the run's token, and what becomes of each without an App:

| The step | GitHub can refuse it when | Without an App |
| - | - | - |
| Tagging a commit for a [release with no tag pushed](#releasing-a-commit-with-no-tag-pushed) | A later push changed a workflow file before the commit's run ended. | A later commit's run releases the changes. |
| Moving [`stable`](#moving-stable) to a release | A later push changed a workflow file before the release was recorded. | `stable` stays until a later release moves it, or you do. |
| [Cutting a release line's branch](#workflow-files-that-differ) | Trunk changed a workflow file since the line's newest tag, and no other branch has the tag's version of it. | The line's fixes wait until you cut the branch. |
| [Carrying a fix](#workflow-files-that-differ) that changes a workflow file | No branch's tip has the file as the line would then have it. | The line's fixes wait until you cherry-pick that one. |

In a private repository, Cutter asks GitHub in the same way. If GitHub refuses, the run says so, as in a public one.

To see whether a commit needs an App, list its workflow files that no branch's tip has. In zsh or bash, for the commit of `v1.0.3`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git fetch --prune --tags origin
git ls-tree -r v1.0.3 .github/workflows/ | grep -vxFf <(
  git for-each-ref --format='%(refname)' refs/remotes/origin |
    while read -r branch; do git ls-tree -r "$branch" .github/workflows/; done
)
```
<!-- SPDX-SnippetEnd -->

When the last command prints nothing, the commit needs no App. When it prints a file, GitHub refuses the run's token a tag or a branch at the commit.

To have Cutter take these steps too, give the release workflow a [GitHub App](https://docs.github.com/en/apps/creating-github-apps/about-creating-github-apps/about-creating-github-apps) installed on your repository, with the repository permissions Contents and Workflows, both read and write. It can be the App you give the [build cop](build-cop.md#github-app).

| Name | Kind | What it is |
| - | - | - |
| `app-id` | input, string | The App's ID, or its client ID. Empty, the default, means no App. |
| `app-private-key` | secret | The App's private key: the whole PEM file GitHub gave you for it. |
| `app-environment` | input, string | The name of the environment that holds the key, which the release job references. Empty, the default, means none. |

Cutter turns to the App only once GitHub has refused the run's token a step, at a commit whose workflow files differ from your default branch's. Where they don't differ, GitHub refused the step for another cause, such as a rule or a missing permission, and Cutter reports that and leaves the App alone. The record step reads the key, and mints a token from the App only for a move of `stable` that GitHub refused: one token, for your repository alone, with Contents and Workflows write. The release step reads the key too, and mints such a token only for a tag or a version commit's push that GitHub refused; it makes the tag's object with the run's token and its reference with the App's. As soon as either step mints the token, it writes the workflow command `::add-mask::` and the token to standard output, so that GitHub's runner hides the token in the rest of the job's log. The token expires an hour after it is minted. Every other request and push of the release uses the run's token, and a run that needs no such tag or move mints nothing.

The carry step reads the key too, and mints such a token only when GitHub refused its push of fixes onto a release line, or the push that cuts a line's branch: [Workflow files that differ](#workflow-files-that-differ).

When the move needs the App, the record step doesn't move `stable` and says why, once the release is recorded, if you gave `app-id` without `app-private-key`, `app-private-key` without `app-id`, or a key that isn't an RSA private key in PEM form. When GitHub refuses to mint the token, as it does for an App that isn't installed on your repository, the move stops with GitHub's status and the request GitHub refused. Either way, `stable` stays where it is, and the release stays published and recorded.

With the key in an environment, only the jobs that reference that environment can read it. The release job references the environment that `app-environment` holds in every run but a pull request's, with the option `deployment: false`, as the build cop's job does, so GitHub doesn't create a deployment for it. Pass the secret by name, which works even when the secret exists only in that environment:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      artifact: release
      app-id: ${{ vars.RELEASE_APP_ID }}
      app-environment: release
    secrets:
      app-private-key: ${{ secrets.RELEASE_APP_PRIVATE_KEY }}
```
<!-- SPDX-SnippetEnd -->

The environment's rules apply to every run of the release job, a run for a branch included, as [Keep the key in an environment](build-cop.md#keep-the-key-in-an-environment) describes for the build cop. With a required reviewer or a wait timer, each run of the job waits, so leave both off. A deployment branch or tag rule is matched against the ref of the run, so it has to allow trunk, your `release/X.Y` branches, and your version tags. A custom deployment protection rule fails the job.

With the App's key, anyone who obtains it can push to your repository and change its workflows: [Tokens and permissions](../explanation/security.md#a-github-app).

## Outputs

| Output | Holds |
| - | - |
| `commit` | The full SHA of the commit the run released, or would release. When the run released a commit that Cutter made in it, as with [a cut](cut.md), it is that commit, which no branch may have. A later job that builds or publishes what was released checks it out: [Use the release's outputs in a later job](#use-the-releases-outputs-in-a-later-job). |
| `version` | The version, such as `0.4.0`, or a pre-release's, such as `2.0.0-beta.1`. |
| `tag` | `v` plus the version, or a package's tag prefix, `v`, and the version, such as `invoice/v0.4.0`. |
| `published` | `true` when this run published a release, whether for a tag you pushed or for a commit it tagged, and `false` otherwise, as for a run that only records a release published before it. |
| `record` | `true` when the run goes on to record a release, whether this run published it or found it published and not recorded, and `false` otherwise. Also `true` when the run found the release published and recorded, and goes on only to move `stable` to it. Also `true` when a run for a branch goes on to [finish a release published before its commit](#finishing-a-release-on-a-later-run). `false` for a pre-release that this run published from a commit of the branch, since Cutter doesn't record one, and `true` for one from [a cut](cut.md), whose version the record step brings to the branch: [`breaking`](#breaking). |
| `releases` | A JSON object that maps the tag prefix of each release this run published to an object of its `tag`, `version`, and `commit`, or `{}` when the run published none. A repository of one project has the empty prefix: `{"":{"tag":"v0.4.0","version":"0.4.0","commit":"4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09"}}`. |

A run on a branch whose changelog lists nothing new, or can't be read, or calls for a version that [a tag on the commit couldn't release](#the-summary-of-a-run-on-a-branch), has empty `commit`, `version`, and `tag` outputs. So does a run for a branch that [Cutter previews nothing on](#a-run-for-another-branch), which has no output but `published` and `record`, so a job that reads the other three gets empty strings. So does a run on a branch with two or more packages in the [`packages`](#packages) input, since one output can't hold the release of each, and `releases` holds each release the run published; with one package, they hold its release. On a package's release branch, they hold that package's release.

A run for a branch that goes on to finish a release published before its commit still outputs the `commit`, `version`, and `tag` that the run's commit would release as, not that release's. A run for a branch that releases the commit it is for outputs that release's.

### The summary of a run on a branch

The run's summary has one line, in one of five forms:

| The changelog | The summary says |
| - | - |
| Lists something new, for a version a tag on the commit can release | `4f2a9c1 would release as v0.4.0: CHANGELOG.md lists 3 new entries under Unreleased, one of them under Added, one under Changed, and one under Fixed.` With one entry, it says `CHANGELOG.md lists 1 new entry under Unreleased, under Added.` With every entry under one heading, `2 new entries under Unreleased, both under Fixed`, or `3 new entries under Unreleased, all under Fixed`. |
| Lists something new, for a version a tag on the commit can't release | `4f2a9c1 can't release as v1.1.0: it is on no branch Cutter releases from.` The reason is one of three. `the tag v1.0.1 exists already` says that the repository has a tag of that version on another commit. `it is on no branch Cutter releases from` says that the commit is on no branch that [step 3](#what-a-run-does) lets a tag of that version be released from. For a package, that reason is `it is on neither trunk nor invoice/release/1.0` for a patch, and `it is not on trunk, and Cutter releases a package's tag from a release branch only for a patch` for any other version. `a run for release/0.11 releases only patches of 0.11` says that the changelog calls for another version than a patch of the branch's, at a commit that trunk has too: trunk's run releases that one. The run doesn't fail or write a warning, and its `commit`, `version`, and `tag` outputs are empty. |
| Lists nothing new | `Nothing to release: CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2.` With no release before it, `lists nothing under ## [Unreleased]` ends the line. |
| Lists an entry of the release before that only commits of documentation reworded | The line for something new that a tag can release, or for nothing new, followed in the same line by `Cutter counts "Update every dependency." in CHANGELOG.md at 4f2a9c1 as v0.3.2's, since only commits that change documentation alone reworded it`. |
| Lists an entry [under a dated section](../explanation/versions.md#an-entry-added-under-a-dated-section) that a commit since the release before added with a change to more than documentation | The line for something new, with a sentence for each such entry: `4f2a9c1 would release as v0.4.1: CHANGELOG.md lists no new entry under Unreleased. Cutter counts "Retry a send." under ## [0.4.0] in CHANGELOG.md at 4f2a9c1 as new, since v0.4.0 didn't list it and a commit that changed more than documentation added it.` |
| Lists an entry under a dated section that only commits of documentation added | The line for the rest of the changelog, and a line of its own, also written as a warning: `CHANGELOG.md lists "Retry a send." under ## [0.4.0], which v0.4.0 didn't list, and no commit that changed more than documentation added it, so Cutter releases nothing for it.` The run files [an issue](#issues-for-a-person). |
| Lists something new, while [a `v1.0.0` tag has no release](#a-v100-tag-with-no-release) | `v1.0.0 has no published release, so Cutter releases nothing from 4f2a9c1 until GitHub publishes one: if the run for v1.0.0 stopped, run its release job again`, also written as a notice, with empty `commit`, `version`, and `tag` outputs. |
| Can't be read | `Cutter can't tell what 4f2a9c1 would release as: CHANGELOG.md at 4f2a9c1 does not exist; set the changelog input to your changelog's path`. The run also writes the same problem as a warning, and doesn't fail: a change that no one asked to release shouldn't turn your trunk red. The problem is one of the changelog's, which [Why a run stops](#why-a-run-stops) lists. |

The count is of the entries a release of the commit would list: the ones that the published release before it didn't, as step 5 counts what's new.

A tag on the commit can release a version when the repository has no tag of it on another commit, and the commit is on a branch that step 3 lets a tag of that version be released from. Two cases make a run say otherwise:

- On `release/1.0`, an entry under `### Added` calls for `v1.1.0`. A release branch releases only patches of its major and minor numbers, so a tag of `v1.1.0` there stops with `on no branch Cutter releases from`. On `release/0.11`, an addition calls for a patch, such as `v0.11.2`, which the branch releases, and a breaking entry calls for `v0.12.0`, which it doesn't.
- After `v1.0.1` is released from `release/1.0`, a commit on trunk whose only change since `v1.0.0` is that fix calls for `v1.0.1` again. Trunk's history doesn't hold the tag, which is on the release branch, and GitHub refuses a push of a tag that exists. Below 1.0.0, an addition calls for that version again too, so only a breaking entry gets trunk past it: cut `release/0.12` only once trunk has released 0.13.0.

A tag of the version on the commit itself doesn't count against it: a run for that tag releases the commit.

With the [`packages`](#packages) input, the summary has one such line for each package, in the input's order, and a warning for each changelog that can't be read:

```text
4f2a9c1 would release as invoice/v0.4.0: gems/invoice/CHANGELOG.md lists 2 new entries under Unreleased, one of them under Added and one under Changed.
4f2a9c1 would release as receipt/v1.3.0: gems/receipt/CHANGELOG.md lists 1 new entry under Unreleased, under Added.
```

A run for a package's release branch, such as `invoice/release/1.0`, has the line of that package alone, and the outputs hold its release, as for a one-package input.

### The log of a run

GitHub shows a run's summary only on the run's page: `gh run view --log` and the REST API don't give it. So the release step writes each line it adds to the summary to the job's log too, on standard output, as plain text, in the same order and with the same words. A script outside the run reads the log of the `release` job and finds the lines there. With the [`packages`](#packages) input, there is one for each package:

```text
4f2a9c1 would release as invoice/v0.4.0: gems/invoice/CHANGELOG.md lists 2 new entries under Unreleased, one of them under Added and one under Changed.
4f2a9c1 would release as receipt/v1.3.0: gems/receipt/CHANGELOG.md lists 1 new entry under Unreleased, under Added.
```

A run for a tag writes its lines to the log too, such as `Published the release v0.4.0 of 4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.`, so a script reads the same text the summary shows, whichever ref the run is for. The log has no more of the summary than the release step writes: the record step and the carry step, which are steps of the same job, write their summary lines to the summary alone.

The log shows a line as written, where the summary shows it as Markdown. A notice's text is in the log twice: once as GitHub shows the annotation, and once as the line of the summary. Match a line by its words, such as `would release as`, and not by its place in the log.

A line that holds a name from your repository could start a workflow command, which GitHub's runner reads from any line of the log that starts with `::` after any whitespace, or holds `##[`. Cutter writes such a line between `::stop-commands::` and the line that resumes commands, with a token that it makes for that line alone, so the runner reads nothing in the line as a command. Those two lines are in the log, and the token is a random 32-character string. No other line has such lines around it.

### Finishing a release on a later run

A release that GitHub has published stays published whatever its record step does, and the record step can stop, as [Why a run stops](#why-a-run-stops) lists. A run for trunk or a `release/X.Y` branch then finishes the work, so that nobody has to run the release job again. After it writes its summary line, it looks at the newest release that GitHub has published of a tag before its commit, and goes on to the record step for it when either of these holds:

- Trunk's changelog has no `## [X.Y.Z]` heading for its version.
- From 1.0.0 on, [`stable`](#moving-stable) doesn't point at it, and GitHub hasn't published a release of a higher version.

The record step then does what it does in a run for the release's tag: it writes [the record commit](#the-record-commit) on the branch the tag is on, with your `record-command`, and on trunk for a tag on a `release/X.Y` branch, starts your CI workflow on each branch it pushed to, and moves `stable`. The run doesn't publish anything, outputs `false` for `published` and `true` for `record`, and adds a line to its summary:

```text
GitHub has published v0.4.0 of 4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09, and trunk's changelog has no ## [0.4.0] heading yet, so Cutter records the release.
```

With the [`packages`](#packages) input, the run looks at each package it previews, in the input's order, and finishes the first package's release that needs it. A later run finishes the next one.

Limits to know:

- **One release in each run.** A run looks only at the newest published release before its commit. When an older release's record stopped too, and a newer one is recorded, run the older tag's release job again to record it.
- **The tagged commit.** A tag on the commit a run is for isn't before that commit in any history, so the run for trunk at the tagged commit leaves the release to the run for its tag. The next commit's run finishes it.
- **A changelog Cutter can't read.** When trunk's changelog has a problem that [Why a run stops](#why-a-run-stops) lists for a changelog, such as no `## [Unreleased]` heading, the run doesn't go on to record anything.
- **`stable` without an App.** When GitHub refuses the run's token the move for the release's workflow files and you gave no [GitHub App](#a-github-app), `stable` stays behind the release, and each run for trunk goes on to the record step, asks GitHub again, and warns that it stays, until you move `stable` yourself or a higher release moves it.
- **The date.** The record step dates the heading with the day it runs, in UTC, so a release recorded by a later run is dated that day.
- **A release you made before Cutter.** A run for trunk records the newest release GitHub has published before the commit when trunk's changelog has no heading for it, whoever published the release. Before your first run that calls the release workflow, check that your changelog has a `## [X.Y.Z]` heading for your newest release.

A run for trunk and the run for a tag can record the same release at once. Cutter looks for the heading again before each try, and pushes without force, so one record commit lands, and the other run finds the heading and doesn't write.

### A run for another branch

A run for a branch other than trunk, a `release/X.Y` branch, and, with the [`packages`](#packages) input, a package's release branch, doesn't publish or preview, and it succeeds. It writes one line as a notice and in the run's summary, and asks GitHub only for [the settings file](#the-settings-file) and, but on a `bisect/` branch, [whether trunk is there](#a-trunk-that-github-doesnt-have):

```text
Cutter previews nothing for the branch bisect/4f2a9c1, since it previews only trunk or a release/X.Y branch.
```

With the `packages` input, the line lists each package's release branch too, as in `since it previews only trunk, a release/X.Y branch, invoice/release/X.Y, or receipt/release/X.Y.` GitHub shows the notice as an annotation on the run's page. The run's `published` and `record` outputs are `false`, so a later job whose `if:` is `needs.release.outputs.published == 'true'` is skipped.

This is why the release job doesn't turn red for a branch that your CI runs on, such as a feature branch, or a `bisect/` branch that the build cop makes for a trial. A run for a tag by any event but `push`, and a run for any event but `push` and `workflow_dispatch`, still stop: [Why a run stops](#why-a-run-stops).

## Permissions

Grant the calling job these three, and no others, in a `permissions:` key on that job. When the key lists any permission, every permission the key doesn't list is `none`, whatever your repository's or organization's default is: [Default workflow permissions](README.md#default-workflow-permissions).

| Permission | Why |
| - | - |
| `contents: write` | To create the release, upload its files, and push the record commit, to tag a commit it releases with no tag pushed, and to push the [version commit](#the-version-commit). It also lets the release workflow cut a release line's branch and push carried fixes onto it, and from 1.0.0 on, move `stable`. A branch rule or ruleset on the branch has to let `github-actions[bot]` push: [Let Cutter push to trunk](README.md#let-cutter-push-to-trunk). |
| `actions: write` | To read this run's jobs, download its artifacts, and start your CI workflow on the record commit, the version commit, and a tip that states the version and has no run, and on a release line after Cutter pushes to it. Your [per-push workflow](#the-per-push-workflow) starts through it too. |
| `issues: write` | To file, update, and close the issues in which Cutter says what a run left for you: [Issues for a person](#issues-for-a-person). The release job needs it, so a calling job that doesn't grant it can't start the job. |

Cutter's jobs have only the permissions each needs: a run on a branch only reads, unless it releases the commit it is for, writes its [version commit](#the-version-commit), or [finishes a release published before its commit](#finishing-a-release-on-a-later-run). A called workflow can't get more permissions than its caller grants, so a calling job that grants less stops at the first step that needs more.

The workflow uses the token GitHub gives each run. It also takes a GitHub App's token, minted from the optional `app-private-key` secret, for the steps GitHub refuses the run's token: [A GitHub App](#a-github-app). What each token can and can't do: [Tokens and permissions](../explanation/security.md).

## The record commit

After the release is published, Cutter checks out the branch the tag is on, as that branch stands then, and writes one commit. A run for a tag whose release is published and has no `## [X.Y.Z]` heading in that branch's changelog writes the same commit without publishing anything, so a record that stopped is made by running the job again. The commit holds:

- In the changelog, or in a package's changelog alone, a `## [X.Y.Z] - YYYY-MM-DD` heading, dated in UTC, with the release's notes: the entries new since the release before it, as step 5 counts them. The entries that Cutter counts as the release's leave `## [Unreleased]`: for each entry the tagged commit listed, one with its text under a heading whose change is no higher, or the one that commits of [documentation alone](../explanation/versions.md#an-entry-reworded-after-its-release) reworded it into. The record step names a reworded one in a warning and in the summary: add it again under `## [Unreleased]` if it states a change the release doesn't have. An entry added after the tagged commit stays, and so does one changed by any other commit, as a new entry for the next release, and one that has gained the `**Breaking:**` marker since the tagged commit, or moved under a heading whose change is higher. The record step finds the lines to take out by their text alone: of two entries with one text, it takes out the one nearer the top. So when you add an entry with a released entry's words under a heading above it, the new one leaves and the released one stays. The release's notes may also have an entry from an older dated section, which stays there too, since Cutter never edits a dated section. At the foot of the changelog, the `[Unreleased]` link compares from this release's tag, and an `[X.Y.Z]` link goes to the release's page.
- The changes your `record-command` makes.
- For a release from a commit that the branch doesn't have, as from [a cut](cut.md), its version in each [version file](#version-files) that states a lower one on the branch, files that came since the released commit included.

When the branch's changelog already has a `## [X.Y.Z]` heading for the version, with or without a date, Cutter doesn't write a second one. It doesn't make a commit or start a workflow there, and says on standard error that the branch already records the version. This is what a run finds when another run recorded the release first.

The commit's message is `chore: record vX.Y.Z in the changelog`, or for a package `chore: record invoice/v0.4.0 in the changelog`, and its author is `github-actions[bot]`. Cutter pushes it to the branch. When the push loses a race with another push, Cutter fetches the branch and writes the commit again, up to three times in all. Then it starts your CI workflow on the branch with `workflow_dispatch`, since a push made with the run's token doesn't start a workflow, and your [per-push workflow](#the-per-push-workflow) when you have one. For a project with no `record-command`, a job that calls [the proven-commit workflow](proven.md) lets that run skip the work the parent's run did.

> [!NOTE]
> **After a release from a version commit on no branch, the tag may be on a commit that your branch doesn't have.** When the branch has gone on since the run's commit, the record commit is on the branch's tip, and the released commit stays beside the branch, with its tag. `git describe` on the branch then gives an earlier release, and `git pull` doesn't fetch the tag: run `git fetch --tags`. To see what came after a release, `git log v0.4.0..` works as ever. When the branch hasn't gone on, the record commit is made on the released commit, and the branch has both. Your history stays linear in either case, and Cutter never merges.

When GitHub refuses to start your CI workflow, as it does for a workflow without a `workflow_dispatch` trigger, the record step writes a warning and a line of the summary that identify the record commit, and succeeds. The record commit stays untested until the next run of your CI workflow on that branch, which tests it with the commits pushed after it.

On a `release/X.Y` branch, the commit also adds each release before this one that the branch's changelog has no heading for, below this one's section and newest first. The first patch of a line adds the release the branch was cut at that way, since the branch starts at that release's tagged commit, before the commit that records it on trunk. Each gets a `## [X.Y.Z]` heading, dated with the day in UTC that GitHub published it, its release's notes, and an `[X.Y.Z]` link, and its entries leave `## [Unreleased]` with this release's. Cutter goes back from this release and stops at the first one that the changelog has a heading for, or whose tagged commit's changelog lists nothing new or can't be read.

For a tag on a `release/X.Y` branch, Cutter also adds the dated section to trunk's changelog, in a second commit with the same message, and doesn't run a `record-command` there. Trunk's `## [Unreleased]` keeps the fix's entry: the next release from trunk brings the fix to people on other versions, and its notes list it for them. The `[Unreleased]` link at the foot of trunk's changelog still compares from trunk's last release, and an `[X.Y.Z]` link to the release's page follows it. The dated section goes right after `## [Unreleased]`, so trunk's changelog lists releases newest first by date. Cutter records on the release branch first and on trunk after it, so a record that stops on the release branch doesn't push anything to trunk. When your CI workflow doesn't start on the release branch, Cutter still records the release on trunk. The step then succeeds with a warning.

A package's tag on the package's release branch, such as `invoice/v1.0.1` on `invoice/release/1.0`, is recorded the same way, in that package's changelog alone, on the release branch with the `record-command`, and then on trunk without it.

## The per-push workflow

The build cop can follow a [per-push workflow](build-cop.md#a-per-push-workflow), a second workflow that gives each push a separate run. It judges a red run there by the run of the commit's parent, and after a release, the parent is a commit of Cutter's. So wherever the release workflow starts your CI workflow on a branch, it starts your per-push workflow too: after a [record commit](#the-record-commit), a [version commit](#the-version-commit), or [carried fixes](#carrying-fixes-to-release-lines) that it pushed with the run's token, and on a tip that has no run of your CI workflow.

It takes the workflow's file name from `per-push-workflow`, below `build-cop` in [the settings file](#the-settings-file) at the commit the run is for:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
build-cop:
  per-push-workflow: per-push.yml
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> **The release workflow can't read the build cop's `per-push-workflow` input,** which you give in another workflow. When you give the name only there, Cutter doesn't start the per-push workflow on its commits, and the build cop leaves the first push after each release to your CI workflow. Put the name in the settings file, where both read it, and the build cop's `branches` and `days` beside it if you give them: once the file has a `build-cop` key, the build cop [ignores its three inputs](build-cop.md#the-settings-file). [`cutter init`](../how-to/cutter-init.md) writes all three into the file from your workflows.

The workflow needs `workflow_dispatch:` in its `on:`, as the build cop needs too. You don't give the release workflow another input or permission for it. When the file has no such name, or has your CI workflow's, Cutter starts your CI workflow alone.

- **One run for each commit.** After a push with a GitHub App's token, GitHub starts both workflows by itself, and Cutter starts neither. On a tip that has no run of your CI workflow, Cutter starts the per-push workflow only when GitHub lists no run of it for a push or a `workflow_dispatch` of the tip.
- **A push that lands before the run starts.** GitHub creates the run at the branch's tip, so the run is for the later commit, as for your CI workflow, and Cutter doesn't start another.

The summary has a line for each start, after the one that says Cutter started your CI workflow: `Started per-push.yml on trunk.`

When GitHub refuses the start, or fails, your CI workflow starts all the same, the release and the pushed commit stand, and the job goes on. The run writes a warning and a line of the summary, such as `per-push.yml did not start on trunk: GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/per-push.yml/dispatches; the build cop judges the next push there by the CI workflow's runs`. When GitHub refuses with a status of 4xx that asking again doesn't change, as it does for a workflow without a `workflow_dispatch` trigger or a file name that isn't a workflow of your repository, the run also files an issue for the branch: [Issues for a person](#issues-for-a-person).

A job of the per-push workflow that calls [the proven-commit workflow](proven.md) lets its run on a commit of Cutter's skip the work the parent's run did.

## GitHub's latest release

GitHub marks one release of a repository as the latest. It shows that release on the repository's page, and links such as `https://github.com/acme/invoice/releases/latest/download/invoice.gem` download its files. Cutter makes the release it publishes the latest one unless GitHub has a published release of a higher version of your project, so a `v1.0.1` released from `release/1.0` after `v1.1.1` leaves `v1.1.1` the latest. A higher tag that GitHub has no release of doesn't count, and neither does a pre-release, which GitHub never makes the latest. This holds before 1.0.0 too.

Cutter sets the mark only on the release it publishes. When an older version is marked as the latest already, as after a patch that Cutter released before it compared versions, it stays the latest until Cutter releases a version higher than every other. To put it right sooner, edit your highest release on GitHub and select **Set as latest release**.

With the [`packages`](#packages) input, the latest release is the one published last, whichever package it is of and whatever its version: GitHub has one for the whole repository, and the versions of two packages can't be compared. A patch of an older version of a package becomes the latest too, but not one below 1.0.0: `invoice/v0.11.2` leaves the mark where it is once GitHub has a release `invoice/v0.12.0`. To download a package's files, give its release's tag in the link, as in `releases/download/invoice/v1.1.0/invoice.gem`.

## Moving `stable`

From 1.0.0 on, Cutter keeps the branch `stable` at the commit of your highest release, so that you can make it your repository's default branch: [Release 1.0.0](../how-to/release-1.0.md). Once the record step has recorded a release on every branch, it moves `stable` to the tagged commit when each of these holds:

- The tag is `v` plus a version from 1.0.0 on, with no prerelease part, such as `-rc.1`. A package's release doesn't move `stable`.
- GitHub has no published release of a higher version. A higher tag whose run stopped, and that GitHub has no release of, doesn't count.
- `stable` doesn't point at the tagged commit already.
- `stable` doesn't exist yet, or points at a commit that a tag of your project is on.

The first such release creates `stable`. Each later one moves it whether or not the tagged commit comes after the commit `stable` points at, since the highest release needn't descend from the one before it: a `v2.0.0` from trunk moves `stable` there, and a later `v1.4.1` from `release/1.4` leaves it at `v2.0.0`. Moving `stable` is the one branch update that Cutter forces.

Cutter leaves `stable` at the commit of a release's tag and nowhere else, so a branch at any other commit may be one you use for something else. Cutter leaves it alone, and the release stands. The run warns and files [an issue](#issues-for-a-person). Give another name under [`stable`](#trunk-and-stable), or, when the branch is meant for Cutter, delete it or move it to your newest release's tag.

Cutter asks GitHub to move it with the run's token first. When GitHub refuses, what comes next depends on the folder `.github/workflows` at the tagged commit, compared with the one at the tip of your default branch, where a file changed, added, or removed counts as a difference:

| GitHub's answer to the run's token | `stable` |
| - | - |
| Takes the move, as it does when the tips of your branches have each of the tagged commit's workflow files | Moves with the run's token. |
| Refuses it, the workflow files differ, and you gave a [GitHub App](#a-github-app) | Moves with the App's token. |
| Refuses it, the workflow files differ, and you gave no App | Stays where it is. Cutter writes a warning, and a line in the summary, that say why, and the job succeeds, since the release is published and recorded. |

When `stable` stays, you can move it yourself, as an account that may push workflow changes, with the tagged commit's SHA:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git push --force origin 4f2a9c1:refs/heads/stable
```
<!-- SPDX-SnippetEnd -->

The summary says what Cutter did, as `Moved stable from 1a0b0c0 to 4f2a9c1, the commit of v1.1.0.`, `Created stable at 4f2a9c1, the commit of v1.0.0.`, or `stable points at 4f2a9c1, the commit of v1.1.0, already.`

When the move stops, as when GitHub refuses it, its message ends with `; a later run of the release job moves stable`. The record step writes the message as a warning and in the summary, and succeeds. Running the job again passes steps 1 to 5, finds at step 6 the release published and recorded with `stable` behind it, and goes on to move `stable`, and so does the next run for trunk, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes.

## Issues for a person

A run that leaves work for a person files an issue in your repository, so that you hear of it without opening the run, and succeeds:

| What the run left | The issue | Cutter closes it when |
| - | - | - |
| A run for a tag that a step before step 8 stops, or that a failed request to GitHub stops, as a 5xx or a timeout does, since no later run finishes the release of a tag; a run for a branch whose [version commit](#the-version-commit) a declared file holds back, or that GitHub refuses; a record that stops with a message that doesn't end with `; a later run of the release job records it`; a record that loses every race to another push; and a record whose git fetch GitHub refuses with a status of 401, 403, or 404 | One for each tag's release, titled ``Cutter can't finish the release of `v0.4.0` ``, with the tag's name as code so that it doesn't mention anyone or link anything. | A run records the release on every branch, or a run for the tag finds it finished. |
| A run for a branch that tagged its commit, and then a request to GitHub failed before the release was published | One for the tag, with the same title. | A run finds the release of the tag published and recorded. When a later commit's release lists the changes instead, close the issue yourself. |
| A run for a branch that GitHub refused a request or a git fetch that every such run makes, as [When GitHub fails a run for a branch](#when-github-fails-a-run-for-a-branch) describes | One for each branch, titled ``Cutter can't release from `trunk` ``, which says what to check. | A run releases a commit of the branch. |
| A run for a branch, while [GitHub has no branch of trunk's name](#a-trunk-that-github-doesnt-have) | One, titled `Cutter can't find your mainline branch`, which says where to put the name right. | A run publishes a release. You may close it before, once a run's summary shows what it would release, or that it has nothing to. |
| `stable` behind the highest release: at a commit that [no tag of your project is on](#moving-stable), without a [GitHub App](#a-github-app) where GitHub refuses the run's token for the workflow files, with an App that has a problem there, or with a move that GitHub refuses with a status of 4xx that asking again doesn't change, which leaves out 408, 429, and a 403 that GitHub gives for a rate limit | One, titled ``Cutter can't move `stable` to the highest release``. | A run finds `stable` at the release. When you move `stable` yourself, the issue stays open until the record step of a release looks at `stable` again. |
| A run for a branch that isn't your default branch, and can't tag its commit, or push its [version commit](#the-version-commit), because GitHub refused the run's token, the workflow files differ from your default branch's, and you gave no App. A run for your default branch doesn't file an issue for a tag, since the next commit's run releases the changes. | One, titled `Cutter can't release a commit whose workflow files differ from the default branch's`, which says what Cutter tried, a tag or a version commit's push, and to give it an App. Without one, a later commit's run releases the changes once GitHub takes its push and its tag from the run's token. | A run publishes a release. |
| A release line that is broken, that waits for a revert of a fix whose CI run failed there, that needs a [GitHub App](#a-github-app) before Cutter can carry onto it or cut it, or that GitHub refuses every push of carried fixes or the fetch of trunk's commits to. | One for each line, titled `` `release/1.0` is red, and fixes wait for it ``, `` `release/1.0` waits for a revert of a fix ``, `` `release/1.0` needs a GitHub App, and fixes wait for it ``, `` `release/1.0` can't take carried fixes, and they wait for you ``, or `` `release/1.0` can't be read, and fixes wait for you ``: [Carrying fixes to release lines](#carrying-fixes-to-release-lines). | A run that carries finds the line well, as when its tip's CI run passed, or the backport policy retired it, whether or not its branch exists, or its branch has no tag of its minor version. A run that finds the line's CI run still going, or that fails to ask GitHub, leaves the issue open. |
| A [per-push workflow](#the-per-push-workflow) that GitHub refuses to start on a branch with a status of 4xx that asking again doesn't change | One for each branch, titled ``Cutter can't start the per-push workflow on `trunk` ``, which says what to change. | A run starts the workflow on that branch. When you take `per-push-workflow` out of the settings file, or the branch is a release line that takes no more fixes, close the issue yourself. |
| An entry [under a dated section](../explanation/versions.md#an-entry-added-under-a-dated-section) that its release didn't list and that only commits of documentation added, in a run for a branch. | One for each section, titled ``No release lists an entry under ## [0.4.0] in `CHANGELOG.md` ``, which quotes each such entry of the section. | Never: after your project's next release, Cutter can't tell whether you dealt with the entry, so you close the issue. If you close it before that release while the entry is still there, the next run files another. |

Each issue says what happened, as the run's messages say it, what Cutter tried, and what to do, and links the run that last updated it. A later run updates the open issue for the same problem rather than filing another. Each has the label `cutter`, and its body starts with a hidden line that holds its problem's key; keep both, since a later run finds the issue by them and by its author, `github-actions[bot]`. The run's messages don't hold a token or a key, and the issue shows them as code, so GitHub doesn't treat an `@name` in them as a mention. Cutter doesn't file an issue for a request to GitHub that fails before a run for a branch tags its commit, in a way a later run doesn't meet again, or for a record that stops because GitHub failed in a way a later run doesn't meet again.

A run for a tag that stops files its issue and succeeds, with `false` for `published` and `record`, so a job that needs `release` starts. Give such a job `if: needs.release.outputs.published == 'true'`, as [the example](#use-the-releases-outputs-in-a-later-job) does, so that it doesn't run for a release that is still waiting. A message that ends with `run the release job again` says that the release waits for the job to run again: no later run finishes it, since a run for trunk finishes only a release that GitHub has published.

When GitHub refuses to list or file the issues, as it does with issues turned off in your repository's settings, a run for a tag with something to file fails, and a run for a branch, or one with nothing to file, warns. When GitHub answers that the token may not use the repository's issues, or that they are turned off, as a 401, 403, 404, or 410 does, the message says to grant `issues: write` and to turn issues on. For any other failure, such as a 5xx or no answer, the message holds GitHub's alone.

## Why a run stops

Each message gives what Cutter found and what to do. With issues, a message for a cause you put right, and a message of a failed request to GitHub in a run for a tag, is also in an issue, and the run succeeds: [Issues for a person](#issues-for-a-person). These messages are errors in a run for a tag. A run for a branch succeeds when a request to GitHub or git fails, with the endings that [When GitHub fails a run for a branch](#when-github-fails-a-run-for-a-branch) gives. A run that stops before it publishes doesn't change anything: fix the cause, and push a new tag or run the workflow again. A record step that stops leaves the release published. It writes its message as a warning and in the summary, and succeeds: a later run records the release, whether a run of the job again or the next run for the branch the tag is on, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes. When a later run can put the cause right, the message ends with `; a later run of the release job records it`. Every other record message is for a cause that a later run finds again, and each such run warns again until you put the cause right.

| Message | Cause |
| - | - |
| `v0.4 is not v plus a version such as v0.4.0` | The tag's name isn't `v` followed by three numbers. |
| `invoice/v0.4 is not invoice/v plus a version such as invoice/v0.4.0` | The tag starts with a package's prefix, and the rest isn't `v` followed by three numbers. |
| `v0.4.0 is not a version such as 0.4.0` | With [`tags-without-v`](#tags-without-v), the tag's name isn't three numbers alone. For a package: `invoice/v0.4.0 is not invoice/ plus a version such as invoice/0.4.0`. |
| `v0.4.0 starts with no package's tag prefix: invoice/ or receipt/` | The [`packages`](#packages) input is set, and the tag starts with none of its prefixes. |
| `v0.4.0 is a lightweight tag; push an annotated tag (git tag -a)` | The tag has no tag object. |
| `v0.4.0 now points at 1a2b3c4, not 4f2a9c1, which this run built; push a new tag on the commit you mean to release` | The tag points at another commit than this run built: it was moved after the run began, or this is a rerun of an older tag's run. |
| `v0.4.0 points at 4f2a9c1, which is on no branch Cutter releases from` | The commit isn't on trunk, or on the right `release/X.Y` branch. |
| `invoice/v1.0.1 points at 4f2a9c1, which is on neither trunk nor invoice/release/1.0` | A package's patch tag is on a commit that isn't on trunk, or on the package's release branch. |
| `invoice/v0.4.0 points at 4f2a9c1, which is not on trunk, and Cutter releases a package's tag from a release branch only for a patch` | A package's tag of any other version is on a commit that isn't on trunk. |
| `GitHub has no branch trunk, which Cutter takes for your mainline branch, so Cutter releases nothing: give that branch's name as trunk in .config/cutter.yml, such as trunk: main` | The commit isn't on trunk, and GitHub has no branch of trunk's name: [A trunk that GitHub doesn't have](#a-trunk-that-github-doesnt-have). |
| `test did not pass in this run, so v0.4.0 is not released` | A job of this run failed or was skipped. The message lists each one. |
| `the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 0.3.2; tag the next version on a commit whose version files state it` | A file that states the version, as [Version files](#version-files) lists them, states another version in the tagged tree, holds no line its declaration describes, or isn't a file there. The message lists each. |
| `CHANGELOG.md at 4f2a9c1 calls for 0.4.0, not 0.3.3` | The tag's version isn't the one the changelog calls for. For a package, the message gives both as its tags: `gems/invoice/CHANGELOG.md at 4f2a9c1 calls for invoice/v0.4.0, not invoice/v0.3.3`. |
| `CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2` | Nothing to release. |
| `CHANGELOG.md at 4f2a9c1 lists nothing under ## [Unreleased]` | Nothing to release, and GitHub has no release before it. |
| `CHANGELOG.md at 4f2a9c1 does not exist; set the changelog input to your changelog's path` | The tagged commit has no file at the path the `changelog` input gives. |
| `CHANGELOG.md at 4f2a9c1 has no ## [Unreleased] heading` | No line of the changelog is `## [Unreleased]`, with nothing before it on the line. |
| `CHANGELOG.md at 4f2a9c1 has ### Breaking under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, ### Removed, ### Fixed, ### Security` | A heading under `## [Unreleased]` isn't one of Keep a Changelog's six, so Cutter can't tell what its entries change. |
| `CHANGELOG.md at 4f2a9c1 lists an entry under ## [Unreleased] before its first ### heading` | An entry has no heading, so Cutter can't tell what it changes. |
| `this run uploaded no artifact named release` | The artifact you named is missing. |
| `the artifact release could not be downloaded from this run; run the release job again` | This run uploaded the artifact, and downloading it failed. |
| `the artifact release holds two or more files named invoice.gem: linux/invoice.gem, windows/invoice.gem; give each file a name of its own` | Two files of the artifact have one name, in different folders. |
| `the artifact release holds checks/SHA256SUMS; leave it out, since Cutter writes SHA256SUMS` | The artifact holds a file named `SHA256SUMS`. |
| `the artifact release holds a file whose name has a newline or a backslash: "a\nb.gem"; rename it` | A file's name holds a newline or a backslash, which a `SHA256SUMS` file can't list. The message shows the name escaped. |
| `the artifact release holds a symbolic link, checks/latest.gem; upload the file itself` | The artifact holds a symbolic link, which could point outside the artifact's folder. |
| `the release step got no GitHub token on standard input; run the release job again` | The step's token didn't reach Cutter. |
| `GitHub answered 500 to GET /repos/acme/invoice/actions/runs/7/jobs; run the release job again` | GitHub answered a request with a status Cutter didn't expect. The message gives the request's method and path, and never GitHub's answer. |
| `GitHub's answer to GET /repos/acme/invoice/actions/runs/7/jobs is not JSON; run the release job again` | GitHub answered a request with a success status and a body that isn't JSON. The message gives the request's method and path, and never GitHub's answer. |
| `GitHub's Link header names https://example.com:443, which is not the API's https://api.github.com:443; Cutter did not send its token there; run the release job again` | The next page of a list that GitHub gave is at another scheme, host, or port than `GITHUB_API_URL`. Cutter follows a next page only at the API's address, since a request carries the token, and sends nothing to the other. |
| `GET /repos/acme/invoice/git/ref/tags/v0.4.0 failed with Net::ReadTimeout; run the release job again` | A request timed out, or failed on the network, such as with `Errno::ECONNREFUSED`, `EOFError`, or `OpenSSL::SSL::SSLError`, before GitHub answered, or the answer was cut off or wasn't HTTP, as with `Net::HTTPBadResponse`. The message gives the request's method and path, and the failure's class. |
| `GitHub answered 500 to POST /uploads/12?name=invoice.gem; the release v0.4.0 was not published, and its draft is deleted; run the release job again` | GitHub refused an upload, or the publishing of the draft. Cutter deleted its draft, so the next run starts clean. |
| `GitHub answered 500 to POST /uploads/12?name=invoice.gem; the release v0.4.0 was not published, and its draft could not be deleted; the next run deletes it; run the release job again` | The same, and GitHub refused to delete the draft too. The next run deletes it, and says so on standard error. |
| `PATCH /repos/acme/invoice/releases/12 failed with Net::ReadTimeout; the release v0.4.0 may be published; run the release job again` | Publishing the draft got no answer, so the release may be published. Cutter doesn't delete anything, since that could delete a published release. The next run records the release if it was published and trunk's changelog has no heading for it, ends before step 2 with the notice that it has nothing left to do if trunk's changelog has one, and deletes the draft if the release wasn't published. |
| `the packages input's line invoice/ has no changelog path after its tag prefix` | A line of the [`packages`](#packages) input has one word. |
| `the packages input gives the tag prefix invoice/ twice` | Two lines of the `packages` input have one prefix. |
| `the packages input's tag prefix invoice?/ is not letters, digits, and . _ - @, in parts between slashes that don't start with a period` | A prefix has another character, an empty part, or a part that starts with a period, such as `../`. |
| `the packages input's tag prefix -/ has no letter or digit to title its releases with` | A prefix has no letter or digit, such as `-/` or `_/`, so the package's releases would have no title. |
| `Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string` | [The settings file](#the-settings-file) at the commit holds something Cutter can't use. After the colon, the message gives the key's path and what is wrong with its value, or where in the file a YAML problem is. |
| `this workflow runs for a branch or a tag, not for EVENT` | The calling workflow ran for another event than `push`, `workflow_dispatch`, or `pull_request`, such as `schedule`. |
| `v0.4.0 is released by a push of its tag, not by workflow_dispatch; push the tag, or rerun the run its push started` | The calling workflow ran for a tag by another event than `push`, such as `workflow_dispatch`. Cutter releases a tag only for the push that created it. |
| `trunk moved under every try to record v0.4.0; a later run of the release job records it` | Three pushes of the record commit to the branch in the message lost races. The release is published, and a later run records it. |
| `the record-command exited with 1` | Your `record-command` failed. The release is published, and nothing is pushed. |
| `the record-command changed .github/workflows/ci.yml, which the run's token can't push` | Your `record-command` changed a file under `.github/workflows/`, or `.github/workflows` itself, as when it replaces the folder with a file or a symbolic link. GitHub refuses either from the run's token. The release is published, and nothing is pushed. |
| `CHANGELOG.md at 9c8b7a6 on trunk is not a file` | The tip of the branch in the message has no file at the path the `changelog` input gives, or the path goes through a symbolic link or has a backslash in it. The release is published, and nothing is pushed to that branch, or to trunk after it. |
| `CHANGELOG.md at 9c8b7a6 on trunk is not UTF-8; save it as UTF-8` | The changelog on the branch in the message has a byte that isn't valid UTF-8. Cutter doesn't write to it, since writing it back would change that byte. The release is published, and nothing is pushed to that branch, or to trunk after it. |
| `CHANGELOG.md at 9c8b7a6 on trunk has no ## [Unreleased] heading` | The changelog on the branch in the message lost its `## [Unreleased]` heading after the tagged commit. The release is published, and nothing is pushed to that branch, or to trunk after it. |
| `GitHub refused the push to trunk: [remote rejected] (protected branch hook declined)` | GitHub refused the record commit for a reason other than another push, such as a rule of the branch's. The message gives the branch and git's reason. The release is published. |
| `git fetch failed; a later run of the release job records it` | git failed to fetch trunk; what it wrote is in the step's log. The release is published, and a later run records it. |
| `GitHub answered 403 to the fetch of trunk` | GitHub refused git's fetch of the branch with a status of 401, 403, or 404, as it does for a token that may not read your repository. A later run is refused the same way until you put the cause right, so the step files the issue. The release is published, and nothing is pushed. |
| `git push failed; a later run of the release job records it` | git failed to push the record commit, and GitHub gave no refusal, as when the connection failed or stalled. The release is published, and a later run records it. |
| `git commit failed` | A git command other than the fetch and the push failed while it made the record commit, such as `git commit`; what it wrote is in the step's log. The release is published, and nothing more is pushed. |
| `GitHub answered 500 to GET /repos/acme/invoice/contents/CHANGELOG.md; a later run of the release job records it` | GitHub answered a request that the record step made before the record commit with a status of 5xx, 408, or 429, or with a 403 that it gives for a rate limit, or the request failed on the network. The message gives the request's method and path, and never GitHub's answer. The release is published, and a later run records it. |
| `GitHub answered 403 to GET /repos/acme/invoice/contents/CHANGELOG.md` | GitHub refused a request that the record step made before the record commit with a status of 4xx that asking again doesn't change, as it does for a token that may not read the changelog. A later run gets the same answer until you put the cause right, so the step files an issue. The release is published, and nothing is pushed. |
| `the record step got no GitHub token on standard input` | The record step's token didn't reach Cutter. The release is published, and nothing is pushed. |
| `GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/ci.yml/dispatches; v0.4.0 is recorded on trunk in 9c8b7a6, and ci.yml did not start there; the next run of ci.yml on trunk tests 9c8b7a6` | The record commit is on the branch in the message, and GitHub refused to start your CI workflow on it, as it does for a workflow without a `workflow_dispatch` trigger. The record step writes this as a warning, and succeeds. |
| `GitHub answered 403 to PATCH /repos/acme/invoice/git/refs/heads/stable; a later run of the release job moves stable` | GitHub refused a request to move `stable`, or to find where it points, or to mint the App's token, or the request failed on the network. The release is published and recorded, and `stable` stays where it is until a later run moves it. The record step writes this as a warning, and succeeds. |
| `stable is at 1a0b0c0, which no tag of the project is on, so Cutter leaves it alone: give another name as stable in .config/cutter.yml, or, if stable is Cutter's to move, move it to v1.1.0 or delete it` | The branch `stable` is at a commit that no tag of your project is on, so it may be there for something else: [Moving `stable`](#moving-stable). The release is published and recorded. The record step writes this as a warning, files the issue, and succeeds. |
| `the app-id input is set, but the record step got no app-private-key secret` | GitHub refused the run's token the move of `stable` for the workflow files, so the move needs the [GitHub App](#a-github-app), and you gave its ID without its key. The same holds for a key without an ID, and for a key that isn't an RSA private key in PEM form, each with a message that says which. The release is published and recorded, and `stable` stays where it is. The record step writes this as a warning, and succeeds, and each later run that would move `stable` warns again until you put the App right. |

## Cost

A run on a branch that Cutter previews nothing on asks for the settings file, and, but on a `bisect/` branch, for trunk's newest commit. A run for a release branch also asks for the settings file on your default branch. A run on trunk or a release branch makes a few more GitHub API requests, and a few more for each package of the `packages` input. For a version whose tag exists on no other commit, that includes one request to ask whether the commit is on trunk, and one more for a patch release whose commit isn't. A run for the tag of a patch whose commit is on trunk asks about the release branch too. On a release branch, each tag newer than the newest release before the commit, up to one that the changelog has a heading for, costs requests to ask whether it comes before the commit, to read its changelog, and to find the entries under dated sections there. It also reads trunk's changelog, and from 1.0.0 on asks where `stable` points, and a run that [finishes a release](#finishing-a-release-on-a-later-run) makes what a record step makes. A run that would release a version, and a run for a tag, read each [version file](#version-files) with one request, up to 200 for the entries with `paths`, so a new version costs those requests in the run that writes it and again in the run that releases it. When an entry the release before listed is gone from `## [Unreleased]` and another was added, before that release is recorded, a run also asks for the files of each commit since that release, up to 100 commits, and for the changelog around each commit of documentation. Before it makes a tag, a run for a branch asks for the branch's tip, one request. When the tip is a later commit, it also asks for the settings file there and for the commits since, one request for each hundred, and for each commit that one of those says it reverts, up to two requests and a git fetch. A release makes a few dozen, one download of the artifact, and one upload of each of its files. GitHub allows a run's token 1,000 API requests per hour in a repository, shared with your other workflows' runs, and Cutter makes no tag that they may not suffice for: [Many packages in one run](#many-packages-in-one-run).

A run that carries fixes reads the settings file, one request, and asks for your tags and each line's branches, one request each for each hundred, and for each living line with a branch the CI run on its tip, and for each living line whether it lacks anything of the release, one request each. A `released-within-days` rule costs one request for each line whose first version has a tag. A line that lacks commits costs one more request for the commits on the line, a fetch of trunk's commits since the line began, and one push. With a [per-push workflow](#the-per-push-workflow), each start of your CI workflow costs one request more, and one or more to list the runs of a tip that has none of your CI workflow. A run that published nothing from trunk and isn't a run of a line doesn't carry anything or ask for anything.

One release runs at a time in each repository: a run for a second tag waits for the first to finish, and neither cancels the other. With [`release-without-tag`](#release-without-tag) set to `true`, the release job of each run for a branch waits in the same line, a feature branch's included, because GitHub decides whether a job waits before Cutter can read your trunk's name. It then downloads your artifact and the cut or version workflow's record, whether or not the run releases. A job that waits doesn't hold a runner. In a pull request's run, and on a `bisect/` branch, it doesn't wait.

## Examples

### Release a Ruby gem

The settings file has the title and lists the version file and the lockfile, so that each release's tree states its version:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
title: Invoice
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - path: Gemfile.lock
    before: "    invoice ("
    after: ")"
```
<!-- SPDX-SnippetEnd -->

The `package` job builds the gem from the commit that the `cut` job gives, as [The cut workflow](cut.md#calling-it) shows, and uploads it as `release`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.3
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

### Release a project that people install from its tag

The project builds nothing to publish, such as a plugin that people install with `git clone --branch v0.2.1`. The job leaves out `artifact`, so the release has its notes without files, and needs `cut`, the job that calls [the cut workflow](cut.md), so that a run for trunk releases. No job has to build the commit. Without a `cut` job, a job that calls [the version workflow](version.md), with [`tag-tested-commits-only: false`](#tag-tested-commits-only), has the release job make the commit. `.config/cutter.yml` lists the file that states the version, so that each tag's tree states the version it is tagged as: [Version files](#version-files).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: VERSION
    before: ""
    after: ""
```
<!-- SPDX-SnippetEnd -->

The job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, cut]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.3
    permissions:
      contents: write
      actions: write
      issues: write
```
<!-- SPDX-SnippetEnd -->

### Release one package of several

A repository holds two gems, `invoice` and `receipt`, each in `gems/` with its changelog and its version file. A passing run for trunk releases each gem whose changelog lists something new, and a tag such as `invoice/v0.4.0` releases `invoice` alone. The `package` job puts each gem in a folder of the `release` artifact named by its tag prefix, such as `invoice/invoice-0.4.0.gem`. The settings file lists the packages, each with its version file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
packages:
  - prefix: invoice/
    changelog: gems/invoice/CHANGELOG.md
    version-files:
      - path: gems/invoice/lib/invoice/version.rb
        kind: version.rb
  - prefix: receipt/
    changelog: gems/receipt/CHANGELOG.md
    version-files:
      - path: gems/receipt/lib/receipt/version.rb
        kind: version.rb
```
<!-- SPDX-SnippetEnd -->

The job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.3
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

A later job runs only when the run released `invoice`, and reads that release from the `releases` output. GitHub evaluates a key the object doesn't hold to an empty string, which `if:` reads as false:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  announce-invoice:
    needs: release
    if: fromJSON(needs.release.outputs.releases)['invoice/']
    runs-on: ubuntu-24.04
    steps:
      - env:
          VERSION: ${{ fromJSON(needs.release.outputs.releases)['invoice/'].version }}
        run: echo "Released invoice $VERSION"
```
<!-- SPDX-SnippetEnd -->

### Use another changelog

Your changelog is `docs/CHANGELOG.md`, and your artifact is `dist`. The settings file has the changelog:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
changelog: docs/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

The job passes the artifact:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      artifact: dist
```
<!-- SPDX-SnippetEnd -->

### Move `stable` with a GitHub App

From 1.0.0 on, an App moves `stable` to a release where GitHub refuses the run's token, since no branch's tip has one of the release's workflow files. The App's ID is a variable of your repository, and its key a secret:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.3
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
      app-id: ${{ vars.RELEASE_APP_ID }}
    secrets:
      app-private-key: ${{ secrets.RELEASE_APP_PRIVATE_KEY }}
```
<!-- SPDX-SnippetEnd -->

### Use the release's outputs in a later job

A job after `release` reads its outputs:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  announce:
    needs: release
    if: needs.release.outputs.published == 'true'
    runs-on: ubuntu-24.04
    steps:
      - run: echo "Released ${{ needs.release.outputs.tag }} from ${{ needs.release.outputs.commit }}"
```
<!-- SPDX-SnippetEnd -->

A job that builds or publishes what was released checks out the `commit` output. `actions/checkout` without a `ref` takes the run's commit, whose version files may state the version before. This job builds a gem from the released commit:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  build:
    needs: release
    if: needs.release.outputs.published == 'true'
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.release.outputs.commit }}
          persist-credentials: false
      - run: gem build invoice.gemspec
```
<!-- SPDX-SnippetEnd -->

In a run for trunk with two or more [packages](#packages), `commit` is empty, and a job reads each package's from `releases`: `fromJSON(needs.release.outputs.releases)['invoice/'].commit`.
