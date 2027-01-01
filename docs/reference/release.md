# Release

`setdef/Cutter/.github/workflows/release.yml` is a reusable workflow, which the last job of your workflow calls. Once every other job has passed, it tags the commit that [`prepare`](prepare.md) made, and publishes the GitHub release.

The steps for a person are in [Release a version](../how-to/release.md), and the reasons in [Why Cutter releases the way it does](../explanation/releases.md).

## Calling it

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [prepare, test, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v3.3.1
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

- **`needs:`** lists every other job that builds or tests. A job you leave out may still be running when this one looks, and nothing is released then.
- **`if: ${{ !cancelled() }}`** starts the job when another failed or was skipped, too, so that it can say why nothing was released.

A workflow has one job that calls this one, also in a repository of several packages.

## What a run does

In a run of an [event](prepare.md#what-your-workflows-triggers-need) that releases nothing, such as `schedule` or `merge_group`, the job passes, and says so in the summary. `published` is `false`.

In a run for trunk or a release branch, when `prepare` made a commit:

1. It checks that every other job of the run passed. A job that GitHub skipped didn't. A job that ran, and [whose steps GitHub skipped](../how-to/leave-out-work.md), did.
2. It checks that the artifact is there, with at least one file, if you gave its name. In a repository of several packages, each one that the run releases needs a file.
3. It checks that nobody has reverted Cutter's commit since, or a commit that the release has.
4. It tags the commit, such as `v0.4.0`, with an annotated tag.
5. It creates the GitHub release as a draft, uploads the files and `SHA256SUMS`, and publishes it.
6. It moves [`stable`](#stable), from 1.0.0 on.
7. It [backports](backports.md) the fixes in the release. For a release from a release branch, it adds the dated section to trunk's changelog, and backports the fixes that the branch still lacks.
8. If something else waits to be released, it starts your workflow on the branch.

If step 1 or 3 stops it, nothing is tagged or published, the job succeeds, and the summary says why. If step 2 does, or a file that Cutter [can't publish](#files), the job fails, since the build is at fault. Either way, the version [doesn't come out](#when-a-version-doesnt-come-out).

In a run for the tag `v1.0.0`, which [you push yourself with its commit](../how-to/release-1.0.md), it checks that the tag is annotated, that its commit is on trunk, that the changelog there has a dated heading for the version, and that every version file states it. Then it does the same steps without 3 and 4: the tag is there already, and a revert on trunk doesn't stop the release. A tag that fails a check releases nothing, and Cutter files an issue. The run for trunk that the same push starts releases nothing.

Cutter doesn't release any other tag that you push. Its version is taken all the same, since Cutter never moves or deletes a tag.

When `prepare` had nothing to commit, the job does step 7 for a release branch, and step 8. On trunk, it also [moves `stable`](#stable) if the branch lags behind.

## Inputs

| Input | Default | What it is |
| - | - | - |
| `artifact` | none | The name of the artifact with the files for the release: [Files](#files). Without it, the release has its notes alone. |
| `app-id`, `app-environment` | none | For [a GitHub App](github-app.md) |

The secret `app-private-key` is for the App too. Everything else is in [the settings](settings.md).

## Outputs

| Output | What it holds |
| - | - |
| `published` | `true` when this run published a release, and `false` otherwise |
| `commit`, `version`, `tag` | The released commit's full SHA, the version number, and the tag, such as `v0.4.0`. Empty when the run published nothing, or two or more packages. |
| `releases` | A JSON object with the `tag`, `version`, and `commit` of each release, by the package's prefix, such as `{"invoice/":{"tag":"invoice/v0.4.0","version":"0.4.0","commit":"9c8b7a6…"}}`. With one project, the prefix is empty. `{}` when the run published nothing. |

### Use a release in a later job

A job that needs `release` starts after it, so its result can't stop the release. Check out the released commit, since a checkout without a `ref` takes the commit you pushed:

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
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.release.outputs.commit }}
          persist-credentials: false
      - run: bin/announce "$VERSION"
        env:
          VERSION: ${{ needs.release.outputs.version }}
```
<!-- SPDX-SnippetEnd -->

In a repository of several packages, read one from `releases`: `fromJSON(needs.release.outputs.releases)['invoice/'].version` is empty when the run didn't release `invoice`.

## The release

| Part | What it is |
| - | - |
| Tag | `v0.4.0`, or `invoice/v0.4.0` for a package |
| Title | Your repository's name and the version number. For a package, its prefix without the slash in place of the name. |
| Notes | The changelog's section for the version. For a beta, everything under `## [Unreleased]`. |
| Files | Those of the artifact, and `SHA256SUMS` |
| Pre-release | For a beta |
| Latest | When no published release has a higher version. In a repository of several packages, the one published last. |

### Files

Cutter publishes every file in the artifact under its file name, from any folder. These stop the release:

- two files with one name, in different folders;
- a file named `SHA256SUMS`, which Cutter writes;
- a symbolic link, or a name with a newline or a backslash.

In a repository of several packages, a file belongs to the package whose prefix its path starts with, such as `invoice/invoice-0.4.0.gem`. These stop the release of every package in the run:

- a package that the run releases and that has no file in the artifact;
- a file under no package's prefix.

A package that the run doesn't release can do without files there. If it has some, Cutter leaves them out: [Build every package in one workflow](../how-to/release-packages.md#build-every-package-in-one-workflow).

GitHub may rename a file with special characters in its name. `SHA256SUMS` has the names that people download.

## `stable`

From 1.0.0 on, Cutter keeps the branch `stable` at your highest release. It creates the branch with the first one. A beta, or a fix for an older version, doesn't move it.

When the branch isn't at that release, as after a move that failed, the next run of the job for trunk moves it there, with or without something to release. That includes a branch that you moved or deleted. Cutter then closes its [issue](issues.md) about the branch.

> [!WARNING]
> **Cutter moves the branch whatever is on it.** If you use a branch called `stable` for something else, [give Cutter another name](settings.md#stable) before you release 1.0.0.

In a repository of several packages, there is no such branch.

## When a version doesn't come out

Once the run that made Cutter's commit has ended without tagging it, the [build cop](build-cop.md) takes the commit back, whatever anyone has pushed since. The version number stays free, and the changelog entries are back under `## [Unreleased]`.

| What became of the run | What happens |
| - | - |
| A job failed | The build cop runs the failed jobs again. If they pass, the version comes out. If not, the commit is taken back. |
| You canceled it | The commit is taken back |
| GitHub skipped a job, for its `if:` or for that of a job it needs | The commit is taken back. Cutter files an issue that says which job it was. The next version ends the same way until that job runs: [Skip the steps, not the job](../how-to/leave-out-work.md#skip-the-steps-not-the-job). |
| A job that isn't in the `needs:` of `release` still ran | The same, until you list the job there |
| Somebody reverted a commit that the release has | The commit is taken back. The summary of the run says which revert it was. |
| GitHub refused the tag | The commit is taken back. Cutter files an issue that says why. |

While the run goes on, or you run its jobs again, the build cop leaves the commit alone. It takes the commit back sooner only when it has found that a commit in the release broke the branch.

When somebody pushed after Cutter's commit, the run that tests the branch without it releases what waits. When nobody did, the same version would end the same way, so its changes wait for your next push.

### When 1.0.0 doesn't come out

Cutter never deletes the tag that you pushed. While the tag is there and 1.0.0 isn't out, Cutter releases nothing else from trunk, or in a repository of several packages, nothing else of that package. The [build cop](build-cop.md) follows the runs of branches, so it doesn't run the jobs of the tag's run again. To run them again, or to take 1.0.0 back: [If 1.0.0 doesn't come out](../how-to/release-1.0.md#if-100-doesnt-come-out).

You can push 1.0.0 on top of a version that Cutter is still testing. Each comes out once its run passes, in either order. If only 1.0.0 does, the build cop can't take the other version's commit back, because 1.0.0 changed the same lines. It files an issue, and Cutter releases nothing else from trunk until you settle it: [If the version below 1.0.0 doesn't come out](../how-to/release-1.0.md#if-the-version-below-100-doesnt-come-out).

## When a run is interrupted

| What stopped | What happens |
| - | - |
| A request to GitHub, before the tag | The build cop runs the job again, for up to 24 hours. Then it takes Cutter's commit back, and files an issue. |
| The download of your artifact, before the tag | Cutter publishes none of what arrived, and the build cop runs the job again, as for a request to GitHub |
| A request to GitHub, between the tag and the published release | The build cop runs the job again, for up to 24 hours, and the job goes on from the tag. Then the build cop files an issue. |
| Moving `stable` | The next run of the job for trunk [does it](#stable) |
| A backport | The next run of the job on that branch does it |
| Too few of the hour's requests to GitHub are left for the whole release | Cutter stops before it makes the tag, the job fails, and the build cop runs it again |

The build cop [doesn't follow the run for the tag of 1.0.0](#when-100-doesnt-come-out), so when GitHub fails there, run the job again yourself.

You can also run the job again yourself in any other run. A job run again skips what is done.

## Permissions

| Permission | Why |
| - | - |
| `contents: write` | To tag, publish, move `stable`, and push fixes to release branches |
| `actions: write` | To read the run's jobs and artifacts, and to start your workflow |
| `issues: write` | To file and close [issues](issues.md) |

## Cost

A release makes a few dozen requests to GitHub, and one for each file. GitHub allows a repository's runs 1,000 an hour, all together.

From 1.0.0 on, a run for trunk with nothing to release makes a few requests too, to look at [`stable`](#stable): one for each 100 tags, one for the highest release, one for the branch, and one for each 100 open issues with the label `cutter`. It makes none of them in a repository of several packages.

One release runs at a time in a repository. A job that waits doesn't take up a runner.

Cutter doesn't set a time limit on the release job, however many packages it releases. GitHub cancels a job that runs for [6 hours](https://docs.github.com/en/actions/reference/limits).
