# The release workflow

`setdef/Cutter/.github/workflows/release.yml` is a reusable workflow. The last job of your CI workflow calls it with `uses:`. In a run for a version tag, it releases what that run built. In a run for `trunk` or a `release/X.Y` branch, it publishes nothing and shows the version the commit would release as. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). Such a run also records a release that GitHub published before its commit and that your changelog has no record of yet, and from 1.0.0 on moves `stable` to it. A run for any other branch succeeds with a notice that it previews nothing there.

The steps to release are in [Release a version](../how-to/release.md), and the reasons behind its rules in [Why a release is a tag on a proven commit](../explanation/releases.md).

## Calling it

Call it from the last job of the workflow that tests and builds your project, with every other job of that workflow in its `needs:`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@4ee21ff26310071a228e38c87f423fdcaffb929d # v0.1.6
    permissions:
      contents: write
      actions: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

The job pins Cutter by commit, as [Pinning Cutter](README.md#pinning-cutter) says. The workflow that calls it runs for pushes to `trunk`, to `release/**`, and of `v*` tags, and for `workflow_dispatch`. With the [`packages`](#packages) input, it also runs for pushes to each package's release branches, which `*/release/*` matches for `invoice/`, and `*/*/release/*` for `gems/invoice/`, since `*` matches no slash in GitHub's filter. [Getting started](../getting-started.md) shows such a workflow in full. The calling workflow may run for other branches too, as when it runs on every branch, or on the `bisect/` branches that the [build cop](build-cop.md) makes: the release job then passes with a notice and does nothing, so it turns no such run red.

## What a run does

| The run is for | What the job does |
| - | - |
| A push to, or `workflow_dispatch` on, `trunk` or a `release/X.Y` branch | It works out the version the commit would release as, and writes it in the run's summary and its outputs, as [The summary of a run on a branch](#the-summary-of-a-run-on-a-branch) shows. When a tag of that version on the commit couldn't release it, it says so and why, and writes no version. With the [`packages`](#packages) input, it does so for each package. With that input, a package's release branch, such as `invoice/release/1.0`, is the same kind of run, for that package alone. It publishes nothing. It pushes nothing either, unless a release published before the commit isn't recorded on trunk, or `stable` lags behind it: Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). It then records the release, or moves `stable`, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes. It doesn't look at the run's other jobs: your calling job's `needs:` keeps it from running unless they passed. |
| A push to, or `workflow_dispatch` on, any other branch | It succeeds. It writes a notice and a line of the run's summary that say it previews nothing on the branch, and which branches it previews, as [A run for another branch](#a-run-for-another-branch) shows. It sets `published` and `record` to `false` and no other output, and asks GitHub nothing. It checks the [`packages`](#packages) input first, so an input it can't read still stops the run. |
| A push of a tag | It releases the tagged commit, in the steps below. |
| A tag by any event but `push`, or any event but `push` and `workflow_dispatch` | It stops with an error and changes nothing. |

A release goes through these steps in order, and stops at the first one that fails, with the message [Why a run stops](#why-a-run-stops) gives:

1. The tag is an annotated tag named `v` plus a version, such as `v0.4.0` or `v1.0.1`. With the [`packages`](#packages) input, it is named a package's tag prefix, `v`, and a version, such as `invoice/v0.4.0`, and each step after this one concerns that package alone: its tags, its changelog, and its release.
2. The tag still points at the commit this run built.
3. The tagged commit is on `trunk`. A tag of a patch release from 1.0.0 on may instead be on the branch `release/X.Y` of its major and minor numbers: `v1.0.1` on `release/1.0`. A package's tag of such a patch may instead be on the package's release branch, its tag prefix and then `release/X.Y`: `invoice/v1.0.1` on `invoice/release/1.0`. A package's tag of any other version must be on `trunk`.
4. Every other job of this run succeeded, on its latest attempt. A skipped job counts as failed.
5. The tag's version is the one the changelog at the tagged commit calls for, by the rules in [How Cutter picks a version](../explanation/versions.md), or it is `1.0.0` after a `0.X.Y` release. The changelog lists something the release before it didn't. For the version, the release before it is the highest version tagged on a commit that comes before the tagged commit, whether or not GitHub has a release of it. For what's new, it is the highest such version that GitHub has a published release of. When the changelog at the tagged commit has a `## [X.Y.Z]` heading for that version, with or without a date, every entry under its `## [Unreleased]` is new. Otherwise, the new entries are those under `## [Unreleased]` that are left after taking away, one for one, the entries under `## [Unreleased]` at that release's commit.
6. GitHub has no published release for the tag, or has one that trunk's changelog doesn't record yet. A published release is recorded when trunk's changelog has a `## [X.Y.Z]` heading for its version, with or without a date. When a release is published and not recorded, the run publishes nothing and goes on to step 9, so a record that stopped is made by running the job again. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). The next run for the branch the tag is on records it too, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes. The run also goes on to step 9, publishing nothing, for a published and recorded release that step 10 would move `stable` to and that `stable` doesn't point at yet, so a move that stopped is made by running the job again. A draft release for the tag, which an earlier run left when it failed in the middle of step 8, doesn't stop the run: step 8 deletes it.
7. This run uploaded the artifact you name, and it holds at least one file.
8. Cutter deletes each draft release of the tag, and says on standard error that it did, with the draft's ID. Then it creates the GitHub release from the existing tag as a draft, titled with your title and the version. Its notes are the changelog's entries that are new since the published release before it, as step 5 counts them, each under its `###` heading. Its files are every file in the artifact, and a `SHA256SUMS` file that Cutter writes for them and uploads last. GitHub renames a file whose name has special characters or a leading or trailing period, so `SHA256SUMS` lists each file under the name GitHub stored it by, and `sha256sum --check SHA256SUMS` works on the files as people download them. Once every file is up, it publishes the draft. When an upload or the publishing fails, Cutter deletes its draft, as far as it can, and stops with a message that says whether the release was published.
9. Cutter records the release, as [The record commit](#the-record-commit) describes.
10. From 1.0.0 on, when the version is higher than that of every other release GitHub has published, Cutter moves the branch `stable` to the tagged commit, and creates it at the first stable release, as [Moving `stable`](#moving-stable) describes. It does so only once step 9 has recorded the release on every branch, and moves `stable` for no package.

A run that stops before step 8 publishes nothing, and so does a run that stops in step 8 with a message that says the release was not published. A run that stops after it has published the release leaves it published. A later run for the same tag goes on to step 9 when trunk's changelog has no heading for the release, and otherwise stops at step 6. It also goes on to step 9 when step 10 would move `stable` and `stable` doesn't point at the tagged commit. Each run first passes steps 1 to 5, so a run records only a release that its tag and commit would have released.

Cutter doesn't check who pushed a tag. GitHub lets only the accounts that your [tag ruleset](../how-to/release-1.0.md) allows push the tag `v1.0.0`, and refuses that push from anyone else. Anyone who may push tags can push every other tag.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `artifact` | string | none, required | The name of the artifact that the calling run uploads with the files a release publishes. |
| `title` | string | your repository's name | The start of each release's title. The release of `v0.4.0` is titled `TITLE 0.4.0`. A package's release is titled with its tag prefix instead: [`packages`](#packages). |
| `changelog` | string | `CHANGELOG.md` | The path of your changelog, from the repository's root. With the `packages` input, each package's line gives its changelog instead. |
| `record-command` | string | empty | A shell command that the record step runs after it dates the changelog, to raise the version in your version files. Empty runs no command. |
| `packages` | string | empty | The packages of a repository that holds several, each released apart from the others, one line each: [`packages`](#packages). Empty releases the repository as one project. |
| `app-id` | string | empty | The ID, or client ID, of the GitHub App that moves `stable` when the run's token can't, as [A GitHub App for `stable`](#a-github-app-for-stable) describes. Empty means no App. |
| `app-environment` | string | empty | The name of the environment of your repository that holds the `app-private-key` secret, which the release job names, as [A GitHub App for `stable`](#a-github-app-for-stable) describes. Empty means none. |

The workflow takes one secret, `app-private-key`, which may be left out: the private key of the App whose ID `app-id` holds, as [A GitHub App for `stable`](#a-github-app-for-stable) describes.

### `artifact`

Every file in the artifact is published under its file name, whether it sits at the artifact's top level or in a folder. Two files with one name in different folders stop the run, and so does a name with a newline or a backslash. A file named `SHA256SUMS` in the artifact stops the run too, since Cutter writes that one. So does a symbolic link, since it could point outside the artifact's folder: upload the file itself.

The calling run uploads the artifact with [`actions/upload-artifact`](https://github.com/actions/upload-artifact), in a job the `release` job needs. On a tag run, that job builds your project with the tag's version: [Publish what your CI builds](../how-to/publish-ci-artifacts.md).

### `record-command`

The command runs with `bash`, in a checkout of the branch the release is recorded on, with these variables set:

| Variable | Holds |
| - | - |
| `CUTTER_VERSION` | The released version, such as `0.4.0`. |
| `CUTTER_PREVIOUS_VERSION` | The version of the release before it on that branch, or empty for the first release. |
| `CUTTER_CHANGELOG` | The path of the changelog the release is recorded in. For a repository's one project, the `changelog` input's path, such as `CHANGELOG.md`. For a package, the path its line gives, such as `gems/invoice/CHANGELOG.md`. |
| `CUTTER_TAG_PREFIX` | For a package's release, its tag prefix, such as `invoice/`. Not set for a repository's one project. |

Any other variable whose name starts with `CUTTER_` is Cutter's own, and may change in any release.

The command also sees the environment that GitHub gives the record step, such as `GITHUB_REF_NAME` and `GITHUB_SHA`. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). In a run for a branch that [finishes a release](#finishing-a-release-on-a-later-run), those name the run's branch and commit, not the release's tag and its commit, so read the release's version from `CUTTER_VERSION`. Neither the run's token nor a GitHub App's key is in it: Cutter reads both from standard input, and leaves them out of the environment.

Whatever files the command changes go into the record commit with the changelog. A command that exits with a status other than 0 stops the record, and the release stays published. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). The record step then warns and succeeds, and a later run runs the command again, as [Why a run stops](#why-a-run-stops) says. For a gem whose version lives in `lib/invoice/version.rb` and `Gemfile.lock`:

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

### `packages`

Each line gives one package: its tag prefix, one or more spaces, and the path of its changelog from the repository's root. Blank lines, and spaces at the start and end of a line, don't count. A tag prefix holds letters, digits, `.`, `_`, `-`, and `@`, in parts between slashes, none of which starts with a period, such as `invoice/`, `invoice-`, or `gems/invoice/`, and at least one of them is a letter or a digit, since each of the package's releases is titled with its prefix. A changelog's path may hold spaces.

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

With the input set, each release is of one package, the one whose tag prefix the tag starts with, and the longest such prefix when several match. Another package's tags count for nothing: `receipt/v1.2.0` says nothing of the last release of `invoice`, so two packages at one commit can release different versions, or one can release and the other not.

| What | A package's release | A repository's one project |
| - | - | - |
| The tag | The prefix, `v`, and a version: `invoice/v0.4.0` | `v` and a version: `v0.4.0` |
| The version | From the package's changelog and its last tag | From `changelog` and the last `v` tag |
| The title | The prefix without the characters at its end that aren't letters or digits, and the version: `invoice 0.4.0` | `title`, or the repository's name, and the version |
| The changelog that the notes come from and the record dates | The one its line gives | `changelog` |
| The branches it releases from | `trunk`, and for a patch from 1.0.0 on, the package's release branch: `invoice/release/X.Y` | `trunk`, and from 1.0.0 on, `release/X.Y` |
| The `record-command`'s `CUTTER_VERSION`, `CUTTER_PREVIOUS_VERSION`, and `CUTTER_CHANGELOG` | The package's versions, and the path its line gives | The versions, and the `changelog` input's path |
| The `record-command`'s `CUTTER_TAG_PREFIX` | The package's tag prefix | Not set |

A tag that starts with no package's prefix, such as `v0.4.0`, stops the run, and so does an input that gives a prefix twice, a line with no changelog, or a prefix with no letter or digit, on every run. With the input set, Cutter reads neither `title` nor `changelog`.

One job calls the release workflow for every package, so the run has one release job, whichever package its tag is of, and the check that every other job passed works as for one project. Your CI workflow runs for each package's tags, and on a tag run builds the package whose prefix the tag starts with: [Release one package of several](../how-to/release-packages.md).

### A GitHub App for `stable`

GitHub refuses the run's token a branch at a commit whose workflow files differ from those on your default branch, so the run's token can't move [`stable`](#moving-stable) to such a release. To move it then, give the release workflow a [GitHub App](https://docs.github.com/en/apps/creating-github-apps/about-creating-github-apps/about-creating-github-apps) installed on your repository, with the repository permissions Contents and Workflows, both read and write. It can be the App you give the [build cop](build-cop.md#github-app).

| Name | Kind | What it is |
| - | - | - |
| `app-id` | input, string | The App's ID, or its client ID. Empty, the default, means no App. |
| `app-private-key` | secret | The App's private key: the whole PEM file GitHub gave you for it. |
| `app-environment` | input, string | The name of the environment that holds the key, which the release job names. Empty, the default, means none. |

Only the record step reads the key, and it mints a token from the App only when it moves `stable` to a release whose workflow files differ from your default branch's: one token, for your repository alone, with Contents and Workflows write. As soon as it mints the token, it writes the workflow command `::add-mask::` and the token to standard output, so that GitHub's runner hides the token in the rest of the job's log. The token expires an hour after it is minted. Every other request and push of the release uses the run's token, and a run that moves no `stable`, or moves it with the run's token, mints nothing.

When the move needs the App, the record step moves nothing and says why, once the release is recorded, if you gave `app-id` without `app-private-key`, `app-private-key` without `app-id`, or a key that is no RSA private key in PEM form. When GitHub refuses to mint the token, as it does for an App that isn't installed on your repository, the move stops with GitHub's status and the request it refused. Either way, `stable` stays where it is, and the release stays published and recorded.

With the key in an environment, only the jobs that name that environment can read it. The release job names the environment that `app-environment` holds in every run, with the option `deployment: false`, as the build cop's job does, so GitHub creates no deployment for it. Pass the secret by name, which works even when the secret exists only in that environment:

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

The environment's rules apply to every run of the release job, a run for a branch included, as [Keep the key in an environment](build-cop.md#keep-the-key-in-an-environment) describes for the build cop. A required reviewer or a wait timer holds each run of the job, so leave both off. A deployment branch or tag rule is matched against the ref of the run, so it has to allow `trunk`, your `release/X.Y` branches, and your version tags. A custom deployment protection rule fails the job.

With the App's key, anyone who obtains it can push to your repository and change its workflows: [Tokens and permissions](../explanation/security.md#a-github-app).

## Outputs

| Output | Holds |
| - | - |
| `commit` | The full SHA of the commit the run released, or would release. |
| `version` | The version, such as `0.4.0`. |
| `tag` | `v` plus the version, or a package's tag prefix, `v`, and the version, such as `invoice/v0.4.0`. |
| `published` | `true` when this run published a release, and `false` otherwise, as for a run that only records a release published before it. |
| `record` | `true` when the run goes on to record a release, whether this run published it or found it published and not recorded, and `false` otherwise. Also `true` when the run found the release published and recorded, and goes on only to move `stable` to it. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). Also `true` when a run for a branch goes on to [finish a release published before its commit](#finishing-a-release-on-a-later-run). |

A run on a branch whose changelog lists nothing new, or can't be read, or calls for a version that [a tag on the commit couldn't release](#the-summary-of-a-run-on-a-branch), sets `commit`, `version`, and `tag` to empty. So does a run for a branch that [Cutter previews nothing on](#a-run-for-another-branch), which sets no output but `published` and `record`, so a job that reads the other three gets empty strings. So does a run on a branch with two or more packages in the [`packages`](#packages) input, since one output can't hold the release of each; with one package, they hold its release. On a package's release branch, they hold that package's release. A project installed from its git tag compares `version` with its version file: [Check the version file of a project installed from its tag](../how-to/check-version-file.md).

Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). A run for a branch that goes on to finish a release published before its commit still sets `commit`, `version`, and `tag` to what the commit would release as, not to that release.

### The summary of a run on a branch

The run's summary has one line, in one of four forms:

| The changelog | The summary says |
| - | - |
| Lists something new, for a version a tag on the commit can release | `4f2a9c1 would release as v0.4.0: CHANGELOG.md lists 3 new entries under Unreleased, one of them under Added, one under Changed, and one under Fixed.` With one entry, it says `CHANGELOG.md lists 1 new entry under Unreleased, under Added.` With every entry under one heading, `2 new entries under Unreleased, both under Fixed`, or `3 new entries under Unreleased, all under Fixed`. |
| Lists something new, for a version a tag on the commit can't release | `4f2a9c1 can't release as v1.1.0: it is on no branch Cutter releases from.` The reason is one of two. `the tag v1.0.1 exists already` says that the repository has a tag of that version on another commit. `it is on no branch Cutter releases from` says that the commit is on no branch that [step 3](#what-a-run-does) lets a tag of that version be released from. For a package, the reason is `it is on neither trunk nor invoice/release/1.0` for a patch from 1.0.0 on, and `it is not on trunk, and Cutter releases a package's tag from a release branch only for a patch from 1.0.0 on` for any other version. The run doesn't fail and writes no warning, and sets `commit`, `version`, and `tag` to empty. |
| Lists nothing new | `Nothing to release: CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2.` With no release before it, `lists nothing under ## [Unreleased]` ends the line. |
| Can't be read | `Cutter can't tell what 4f2a9c1 would release as: CHANGELOG.md at 4f2a9c1 does not exist; set the changelog input to your changelog's path`. The run also writes the same problem as a warning, and doesn't fail: a change that no one asked to release shouldn't turn your trunk red. The problem is one of the changelog's, which [Why a run stops](#why-a-run-stops) lists. |

The count is of the entries a release of the commit would list: the ones that the published release before it didn't, as step 5 counts what's new.

A tag on the commit can release a version when the repository has no tag of it on another commit, and the commit is on a branch that step 3 lets a tag of that version be released from. Two cases make a run say otherwise:

- On `release/1.0`, an entry under `### Added` calls for `v1.1.0`. A release branch releases only patches of its own major and minor numbers, so a tag of `v1.1.0` there stops with `on no branch Cutter releases from`. The same holds for a `release/0.Y` branch, which releases no tag.
- After `v1.0.1` is released from `release/1.0`, a commit on trunk whose only change since `v1.0.0` is that fix calls for `v1.0.1` again. Trunk's history doesn't hold the tag, which is on the release branch, and GitHub refuses a push of a tag that exists.

A tag of the version on the commit itself doesn't count against it: a run for that tag releases the commit.

With the [`packages`](#packages) input, the summary has one such line for each package, in the input's order, and a warning for each changelog that can't be read:

```text
4f2a9c1 would release as invoice/v0.4.0: gems/invoice/CHANGELOG.md lists 2 new entries under Unreleased, one of them under Added and one under Changed.
4f2a9c1 would release as receipt/v1.3.0: gems/receipt/CHANGELOG.md lists 1 new entry under Unreleased, under Added.
```

A run for a package's release branch, such as `invoice/release/1.0`, has the line of that package alone, and the outputs hold its release, as for a one-package input.

### Finishing a release on a later run

Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56).

A release that GitHub has published stays published whatever its record step does, and the record step can stop, as [Why a run stops](#why-a-run-stops) lists. A run for `trunk` or a `release/X.Y` branch then finishes the work, so that nobody has to run the release job again. After it writes its summary line, it looks at the newest release that GitHub has published of a tag before its commit, and goes on to the record step for it when either of these holds:

- Trunk's changelog has no `## [X.Y.Z]` heading for its version.
- From 1.0.0 on, [`stable`](#moving-stable) doesn't point at it, and GitHub has published no release of a higher version.

The record step then does what it does in a run for the release's tag: it writes [the record commit](#the-record-commit) on the branch the tag is on, with your `record-command`, and on trunk for a tag on a `release/X.Y` branch, starts your CI workflow on each branch it pushed to, and moves `stable`. The run publishes nothing, sets `published` to `false` and `record` to `true`, and adds a line to its summary:

```text
GitHub has published v0.4.0 of 4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09, and trunk's changelog has no ## [0.4.0] heading yet, so Cutter records the release.
```

With the [`packages`](#packages) input, the run looks at each package it previews, in the input's order, and finishes the first package's release that needs it. A later run finishes the next one.

Limits to know:

- **One release in each run.** A run looks only at the newest published release before its commit. When an older release's record stopped too, and a newer one is recorded, run the older tag's release job again to record it.
- **The tagged commit.** A tag on the commit a run is for comes before that commit in no history, so the run for trunk at the tagged commit leaves the release to the run for its tag. The next commit's run finishes it.
- **A changelog Cutter can't read.** When trunk's changelog has a problem that [Why a run stops](#why-a-run-stops) lists for a changelog, such as no `## [Unreleased]` heading, the run goes on to nothing.
- **`stable` without an App.** When the workflow files at the release differ from your default branch's and you gave no [GitHub App](#a-github-app-for-stable), `stable` stays behind the release, and each run for trunk goes on to the record step and warns that it stays, until you move `stable` yourself or a higher release moves it.
- **The date.** The record step dates the heading with the day it runs, in UTC, so a release recorded by a later run is dated that day.
- **A release you made before Cutter.** A run for trunk records the newest release GitHub has published before the commit when trunk's changelog has no heading for it, whoever published the release. Before your first run that calls the release workflow, check that your changelog has a `## [X.Y.Z]` heading for your newest release.

A run for trunk and the run for a tag can record the same release at once. Cutter looks for the heading again before each try, and pushes without force, so one record commit lands, and the other run finds the heading and writes nothing.

### A run for another branch

A run for a branch other than `trunk`, a `release/X.Y` branch, and, with the [`packages`](#packages) input, a package's release branch, publishes nothing and previews nothing, and it succeeds. It writes one line as a notice and in the run's summary, and asks GitHub nothing:

```text
Cutter previews nothing for the branch bisect/4f2a9c1, since it previews only trunk or a release/X.Y branch.
```

With the `packages` input, the line lists each package's release branch too, as in `since it previews only trunk, a release/X.Y branch, invoice/release/X.Y, or receipt/release/X.Y.` GitHub shows the notice as an annotation on the run's page. The run sets `published` and `record` to `false`, so a later job whose `if:` is `needs.release.outputs.published == 'true'` is skipped.

This is why the release job doesn't turn red for a branch that your CI runs on, such as a feature branch, or a `bisect/` branch that the build cop makes for a trial. A run for a tag by any event but `push`, and a run for any event but `push` and `workflow_dispatch`, still stop: [Why a run stops](#why-a-run-stops).

## Permissions

Grant the calling job these two, and no others:

| Permission | Why |
| - | - |
| `contents: write` | To create the release, upload its files, and push the record commit. From 1.0.0 on, it also lets the release workflow move `stable`. |
| `actions: write` | To read this run's jobs, download its artifact, and start your CI workflow on the record commit. |

Cutter's jobs ask for no more than each needs: a run on a branch only reads, unless it [finishes a release published before its commit](#finishing-a-release-on-a-later-run). A called workflow can't get more permissions than its caller grants, so a calling job that grants less stops at the first step that needs more.

The workflow uses the token GitHub gives each run. It also takes a GitHub App's token, minted from the optional `app-private-key` secret, for the one step GitHub refuses the run's token: [A GitHub App for `stable`](#a-github-app-for-stable). What each token can and can't do: [Tokens and permissions](../explanation/security.md).

## The record commit

After the release is published, Cutter checks out the branch the tag is on, as that branch stands then, and writes one commit. A run for a tag whose release is published and has no `## [X.Y.Z]` heading in that branch's changelog writes the same commit without publishing anything, so a record that stopped is made by running the job again. The commit holds:

- In the changelog, or in a package's changelog alone, a `## [X.Y.Z] - YYYY-MM-DD` heading, dated in UTC, with the release's notes: the entries new since the release before it, as step 5 counts them. Every entry the tagged commit listed leaves `## [Unreleased]`, and entries added after the tagged commit stay there. At the foot of the changelog, the `[Unreleased]` link compares from this release's tag, and an `[X.Y.Z]` link goes to the release's page.
- The changes your `record-command` makes.

When the branch's changelog already has a `## [X.Y.Z]` heading for the version, with or without a date, Cutter writes no second one. It makes no commit there, starts no workflow there, and says on standard error that the branch already records the version. This is what a run finds when another run recorded the release first.

The commit's message is `chore: record vX.Y.Z in the changelog`, or for a package `chore: record invoice/v0.4.0 in the changelog`, and its author is `github-actions[bot]`. Cutter pushes it to the branch. When the push loses a race with another push, Cutter fetches the branch and writes the commit again, up to three times in all. Then it starts your CI workflow on the branch with `workflow_dispatch`, since a push made with the run's token starts no workflow.

Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). When GitHub refuses to start your CI workflow, as it does for a workflow without a `workflow_dispatch` trigger, the record step writes a warning and a line of the summary that name the record commit, and succeeds. The record commit stays untested until the next run of your CI workflow on that branch, which tests it with the commits pushed after it.

For a tag on a `release/X.Y` branch, Cutter also adds the dated section to trunk's changelog, in a second commit with the same message, and runs no `record-command` there. Trunk's `## [Unreleased]` keeps the fix's entry: the next release from trunk brings the fix to people on other versions, and its notes list it for them. The `[Unreleased]` link at the foot of trunk's changelog still compares from trunk's last release, and an `[X.Y.Z]` link to the release's page follows it. The dated section goes right after `## [Unreleased]`, so trunk's changelog lists releases newest first by date. Cutter records on the release branch first and on trunk after it, so a record that stops on the release branch pushes nothing to trunk. When your CI workflow doesn't start on the release branch, Cutter still records the release on trunk. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). The step then succeeds with a warning.

A package's tag on the package's release branch, such as `invoice/v1.0.1` on `invoice/release/1.0`, is recorded the same way, in that package's changelog alone, on the release branch with the `record-command`, and then on trunk without it.

## Moving `stable`

From 1.0.0 on, Cutter keeps the branch `stable` at the commit of your highest release, so that you can make it your repository's default branch: [Release 1.0.0](../how-to/release-1.0.md). Once the record step has recorded a release on every branch, it moves `stable` to the tagged commit when each of these holds:

- The tag is `v` plus a version from 1.0.0 on. A package's release moves no `stable`.
- GitHub has no published release of a higher version. A higher tag whose run stopped, and that GitHub has no release of, doesn't count.
- `stable` doesn't point at the tagged commit already.

The first such release creates `stable`. Each later one moves it whether or not the tagged commit comes after the commit `stable` points at, since the highest release needn't descend from the one before it: a `v2.0.0` from trunk moves `stable` there, and a later `v1.4.1` from `release/1.4` leaves it at `v2.0.0`. Moving `stable` is the one branch update that Cutter forces.

Which token moves it depends on the folder `.github/workflows` at the tagged commit, compared with the one at the tip of your default branch, where a file changed, added, or removed counts as a difference:

| The workflow files at the tagged commit | `stable` |
| - | - |
| Are the same as on your default branch | Moves with the run's token. |
| Differ, and you gave a [GitHub App](#a-github-app-for-stable) | Moves with the App's token. |
| Differ, and you gave no App | Stays where it is. Cutter writes a warning, and a line in the summary, that say why, and the job succeeds, since the release is published and recorded. |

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

When the move stops, as when GitHub refuses it, its message ends with `; a later run of the release job moves stable`. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). The record step writes the message as a warning and in the summary, and succeeds. Running the job again passes steps 1 to 5, finds at step 6 the release published and recorded with `stable` behind it, and goes on to move `stable`, and so does the next run for trunk, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes.

## Why a run stops

Each message gives what Cutter found and what to do. A run that stops before it publishes changes nothing: fix the cause, and push a new tag or run the workflow again. A record step that stops leaves the release published. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). It writes its message as a warning and in the summary, and succeeds: a later run records the release, whether a run of the job again or the next run for the branch the tag is on, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) describes. When a later run can put the cause right, the message ends with `; a later run of the release job records it`. Every other record message is for a cause that a later run finds again, and each such run warns again until you put the cause right.

| Message | Cause |
| - | - |
| `v0.4 is not v plus a version such as v0.4.0` | The tag's name isn't `v` followed by three numbers. |
| `invoice/v0.4 is not invoice/v plus a version such as invoice/v0.4.0` | The tag starts with a package's prefix, and the rest isn't `v` followed by three numbers. |
| `v0.4.0 starts with no package's tag prefix: invoice/ or receipt/` | The [`packages`](#packages) input is set, and the tag starts with none of its prefixes. |
| `v0.4.0 is a lightweight tag; push an annotated tag (git tag -a)` | The tag has no tag object. |
| `v0.4.0 now points at 1a2b3c4, not 4f2a9c1, which this run built; push a new tag on the commit you mean to release` | The tag points at another commit than this run built: it was moved after the run began, or this is a rerun of an older tag's run. |
| `v0.4.0 points at 4f2a9c1, which is on no branch Cutter releases from` | The commit isn't on `trunk`, or on the right `release/X.Y` branch. |
| `invoice/v1.0.1 points at 4f2a9c1, which is on neither trunk nor invoice/release/1.0` | A package's patch tag from 1.0.0 on is on a commit that isn't on `trunk`, or on the package's release branch. |
| `invoice/v0.4.0 points at 4f2a9c1, which is not on trunk, and Cutter releases a package's tag from a release branch only for a patch from 1.0.0 on` | A package's tag of any other version is on a commit that isn't on `trunk`. |
| `test did not pass in this run, so v0.4.0 is not released` | A job of this run failed or was skipped. The message lists each one. |
| `CHANGELOG.md at 4f2a9c1 calls for 0.4.0, not 0.3.3` | The tag's version isn't the one the changelog calls for. For a package, the message gives both as its tags: `gems/invoice/CHANGELOG.md at 4f2a9c1 calls for invoice/v0.4.0, not invoice/v0.3.3`. |
| `CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2` | Nothing to release. |
| `CHANGELOG.md at 4f2a9c1 lists nothing under ## [Unreleased]` | Nothing to release, and GitHub has no release before it. |
| `CHANGELOG.md at 4f2a9c1 does not exist; set the changelog input to your changelog's path` | The tagged commit has no file at the path the `changelog` input gives. |
| `CHANGELOG.md at 4f2a9c1 has no ## [Unreleased] heading` | No line of the changelog is `## [Unreleased]`, with nothing before it on the line. |
| `CHANGELOG.md at 4f2a9c1 has ### Breaking under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, ### Removed, ### Fixed, ### Security` | A heading under `## [Unreleased]` isn't one of Keep a Changelog's six, so Cutter can't tell what its entries change. |
| `CHANGELOG.md at 4f2a9c1 lists an entry under ## [Unreleased] before its first ### heading` | An entry has no heading, so Cutter can't tell what it changes. |
| `GitHub has a release v0.4.0 already` | The tag was released before, and trunk's changelog has a `## [0.4.0]` heading for it. When trunk's changelog has no such heading, the run doesn't stop here: it publishes nothing and records the release, as [The record commit](#the-record-commit) says. |
| `this run uploaded no artifact named release` | The artifact is missing. |
| `the artifact release could not be downloaded from this run; run the release job again` | This run uploaded the artifact, and downloading it failed. |
| `the artifact release holds two or more files named invoice.gem: linux/invoice.gem, windows/invoice.gem; give each file a name of its own` | Two files of the artifact have one name, in different folders. |
| `the artifact release holds checks/SHA256SUMS; leave it out, since Cutter writes SHA256SUMS` | The artifact holds a file named `SHA256SUMS`. |
| `the artifact release holds a file whose name has a newline or a backslash: "a\nb.gem"; rename it` | A file's name holds a newline or a backslash, which a `SHA256SUMS` file can't list. The message shows the name escaped. |
| `the artifact release holds a symbolic link, checks/latest.gem; upload the file itself` | The artifact holds a symbolic link, which could point outside the artifact's folder. |
| `the release step got no GitHub token on standard input; run the release job again` | The step's token didn't reach Cutter. |
| `GitHub answered 500 to GET /repos/acme/invoice/actions/runs/7/jobs; run the release job again` | GitHub answered a request with a status Cutter didn't expect. The message gives the request's method and path, and never GitHub's answer. |
| `GitHub's answer to GET /repos/acme/invoice/actions/runs/7/jobs is not JSON; run the release job again` | GitHub answered a request with a success status and a body that is no JSON. The message gives the request's method and path, and never GitHub's answer. |
| `GitHub's Link header names https://example.com:443, which is not the API's https://api.github.com:443; Cutter did not send its token there; run the release job again` | The next page of a list that GitHub gave is at another scheme, host, or port than `GITHUB_API_URL`. Cutter follows a next page only at the API's own address, since a request carries the token, and sends nothing to the other. |
| `GET /repos/acme/invoice/git/ref/tags/v0.4.0 failed with Net::ReadTimeout; run the release job again` | A request timed out, or failed on the network, such as with `Errno::ECONNREFUSED`, before GitHub answered. The message gives the request's method and path, and the failure's class. |
| `GitHub answered 500 to POST /uploads/12?name=invoice.gem; the release v0.4.0 was not published, and its draft is deleted; run the release job again` | GitHub refused an upload, or the publishing of the draft. Cutter deleted its draft, so the next run starts clean. |
| `GitHub answered 500 to POST /uploads/12?name=invoice.gem; the release v0.4.0 was not published, and its draft could not be deleted; the next run deletes it; run the release job again` | The same, and GitHub refused to delete the draft too. The next run deletes it, and says so on standard error. |
| `PATCH /repos/acme/invoice/releases/12 failed with Net::ReadTimeout; the release v0.4.0 may be published; run the release job again` | Publishing the draft got no answer, so the release may be published. Cutter deletes nothing, since that could delete a published release. The next run records the release if it was published and trunk's changelog has no heading for it, stops at step 6 if trunk's changelog has one, and deletes the draft if the release wasn't published. |
| `the packages input's line invoice/ has no changelog path after its tag prefix` | A line of the [`packages`](#packages) input has one word. |
| `the packages input gives the tag prefix invoice/ twice` | Two lines of the `packages` input have one prefix. |
| `the packages input's tag prefix invoice?/ is not letters, digits, and . _ - @, in parts between slashes that don't start with a period` | A prefix has another character, an empty part, or a part that starts with a period, such as `../`. |
| `the packages input's tag prefix -/ has no letter or digit to title its releases with` | A prefix has no letter or digit, such as `-/` or `_/`, so the package's releases would have no title. |
| `this workflow runs for a branch or a tag, not for EVENT` | The calling workflow ran for another event than `push` or `workflow_dispatch`, such as `pull_request`. |
| `v0.4.0 is released by a push of its tag, not by workflow_dispatch; push the tag, or rerun the run its push started` | The calling workflow ran for a tag by another event than `push`, such as `workflow_dispatch`. Cutter releases a tag only for the push that created it. |
| `trunk moved under every try to record v0.4.0; a later run of the release job records it` | Three pushes of the record commit to the branch the message names lost races. The release is published, and a later run records it. |
| `the record-command exited with 1` | Your `record-command` failed. The release is published, and nothing is pushed. |
| `the record-command changed .github/workflows/ci.yml, which the run's token can't push` | Your `record-command` changed a file under `.github/workflows/`, or `.github/workflows` itself, as when it replaces the folder with a file or a symbolic link. GitHub refuses either from the run's token. The release is published, and nothing is pushed. |
| `CHANGELOG.md at 9c8b7a6 on trunk is not a file` | The tip of the branch the message names has no file at the path the `changelog` input gives, or the path goes through a symbolic link or has a backslash in it. The release is published, and nothing is pushed to that branch, or to trunk after it. |
| `CHANGELOG.md at 9c8b7a6 on trunk is not UTF-8; save it as UTF-8` | The changelog on the branch the message names has a byte that isn't valid UTF-8. Cutter writes nothing to it, since writing it back would change that byte. The release is published, and nothing is pushed to that branch, or to trunk after it. |
| `CHANGELOG.md at 9c8b7a6 on trunk has no ## [Unreleased] heading` | The changelog on the branch the message names lost its `## [Unreleased]` heading after the tagged commit. The release is published, and nothing is pushed to that branch, or to trunk after it. |
| `GitHub refused the push to trunk: [remote rejected] (protected branch hook declined)` | GitHub refused the record commit for a reason other than another push, such as a rule of the branch's. The message names the branch and gives git's reason. The release is published. |
| `git fetch failed; a later run of the release job records it` | git failed to fetch trunk; what it wrote is in the step's log. The release is published, and a later run records it. |
| `git push failed; a later run of the release job records it` | git failed to push the record commit, and GitHub gave no refusal, as when the connection failed or stalled. The release is published, and a later run records it. |
| `git commit failed` | A git command other than the fetch and the push failed while it made the record commit, such as `git commit`; what it wrote is in the step's log. The release is published, and nothing more is pushed. |
| `GitHub answered 500 to GET /repos/acme/invoice/contents/CHANGELOG.md; a later run of the release job records it` | GitHub answered a request that the record step made before the record commit with a status Cutter didn't expect, or the request failed on the network. The message gives the request's method and path, and never GitHub's answer. The release is published, and a later run records it. |
| `the record step got no GitHub token on standard input` | The record step's token didn't reach Cutter. The release is published, and nothing is pushed. |
| `GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/ci.yml/dispatches; v0.4.0 is recorded on trunk in 9c8b7a6, and ci.yml did not start there; the next run of ci.yml on trunk tests 9c8b7a6` | The record commit is on the branch the message names, and GitHub refused to start your CI workflow on it, as it does for a workflow without a `workflow_dispatch` trigger. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). The record step writes this as a warning, and succeeds. |
| `GitHub answered 403 to PATCH /repos/acme/invoice/git/refs/heads/stable; a later run of the release job moves stable` | GitHub refused a request to move `stable`, or to find where it points, or to mint the App's token, or the request failed on the network. The release is published and recorded, and `stable` stays where it is until a later run moves it. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). The record step writes this as a warning, and succeeds. |
| `the app-id input is set, but the record step got no app-private-key secret` | Moving `stable` needs the [GitHub App](#a-github-app-for-stable), and you gave its ID without its key. The same holds for a key without an ID, and for a key that is no RSA private key in PEM form, each with a message that says which. The release is published and recorded, and `stable` stays where it is. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). The record step writes this as a warning, and succeeds, and each later run that would move `stable` warns again until you put the App right. |

## Cost

A run on a branch that Cutter previews nothing on makes none. A run on any other branch makes a few GitHub API requests, and a few more for each package of the `packages` input. For a version whose tag exists on no other commit, that includes one request to ask whether the commit is on trunk, and one more for a patch release from 1.0.0 on whose commit isn't. Not in v0.1.6 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56). It also reads trunk's changelog, and from 1.0.0 on asks where `stable` points, and a run that [finishes a release](#finishing-a-release-on-a-later-run) makes what a record step makes. A release makes a few dozen, one download of the artifact, and one upload of each of its files. GitHub allows a run's token 1,000 API requests per hour in a repository, shared with your other workflows' runs.

One release runs at a time in each repository: a run for a second tag waits for the first to finish, and neither cancels the other.

## Examples

### Release a Ruby gem

The `package` job builds the gem with the tag's version and uploads it as `release`, and the release raises the version in the version file and lockfile on the branch the tag is on:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@4ee21ff26310071a228e38c87f423fdcaffb929d # v0.1.6
    permissions:
      contents: write
      actions: write
    with:
      artifact: release
      title: Invoice
      record-command: |
        sed -i "s/VERSION = \".*\"/VERSION = \"$CUTTER_VERSION\"/" lib/invoice/version.rb
        sed -i "s/^    invoice ([^)]*)/    invoice ($CUTTER_VERSION)/" Gemfile.lock
```
<!-- SPDX-SnippetEnd -->

### Release one package of several

A repository holds two gems, `invoice` and `receipt`, each in `gems/` with its changelog and its version file. A tag such as `invoice/v0.4.0` releases `invoice` alone, and the record raises the version in its version file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@4ee21ff26310071a228e38c87f423fdcaffb929d # v0.1.6
    permissions:
      contents: write
      actions: write
    with:
      artifact: release
      packages: |
        invoice/ gems/invoice/CHANGELOG.md
        receipt/ gems/receipt/CHANGELOG.md
      record-command: |
        gem="${CUTTER_TAG_PREFIX%/}"
        sed -i "s/VERSION = \".*\"/VERSION = \"$CUTTER_VERSION\"/" "gems/$gem/lib/$gem/version.rb"
```
<!-- SPDX-SnippetEnd -->

### Use another changelog

Your changelog is `docs/CHANGELOG.md`, and your artifact is `dist`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      artifact: dist
      changelog: docs/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

### Move `stable` with a GitHub App

From 1.0.0 on, an App moves `stable` to a release whose workflow files differ from your default branch's, which the run's token can't. The App's ID is a variable of your repository, and its key a secret:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@4ee21ff26310071a228e38c87f423fdcaffb929d # v0.1.6
    permissions:
      contents: write
      actions: write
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
