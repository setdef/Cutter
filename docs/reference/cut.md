# The cut workflow

`setdef/Cutter/.github/workflows/cut.yml` is a reusable workflow. A job of your CI workflow calls it with `uses:` once your tests have passed, and it makes the commit that this run releases: the run's commit with the next version written into your [version files](release.md#version-files), and nothing else changed. Your build jobs check that commit out and build it, and [the release workflow](release.md) tags it and publishes what they built. So the run that tested a commit releases it, the tagged tree states its version, and no second CI run comes before the release.

The commit is a [version commit](release.md#the-version-commit) that no branch has. Cutter makes it through GitHub's API, on the run's commit, and pushes nothing. Once the release is out, the [record commit](release.md#the-record-commit) writes the version into the files on your branch.

Without a job that calls this workflow, a run doesn't release a version that your version files don't state yet: it writes the version in a commit on your branch, and the CI run of that commit releases it. A project that builds and publishes nothing but its git tag can do without this workflow and keep to one run: with [`tag-tested-commits-only: false`](release.md#tag-tested-commits-only) and a job that calls [the version workflow](version.md), its release job makes the commit. With that setting, no job may build or publish anything from the run's own files.

## Calling it

Call it from a job that needs every job that tests, and have each job that builds a release's files need it. This CI workflow tests a gem, and builds it only in a run that releases:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  cut:
    needs: test
    uses: setdef/Cutter/.github/workflows/cut.yml@v2.12.2
    permissions:
      contents: write

  package:
    needs: cut
    # The output is empty when the run has nothing to release.
    if: needs.cut.outputs.commit != ''
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.cut.outputs.commit }}
          persist-credentials: false
      - run: gem build invoice.gemspec
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: "*.gem"

  release:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.2
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, the same one in every job of Cutter's, as [Pinning Cutter](README.md#pinning-cutter) says.

- **A job that calls this workflow takes the place of one that calls [the version workflow](version.md).** Don't call both in one CI workflow: each leaves the release job a record under one name, and the later one wins.
- **Check out the `commit` output.** `actions/checkout` without a `ref` takes the run's commit, whose files state the version before. A job after the release, such as one that runs `gem push`, checks out `needs.release.outputs.commit`, which is the same commit once it is released. The release would then have files of that version under the next one's name, and Cutter can't look inside your files to tell.
- **Skip the whole job, or none of it.** The release job counts a skipped job as one that didn't pass, so in a run that releases, each job in its `needs:` has to run. In a repository of several packages, build every package in jobs with the `if:` above, and leave out in a step what a package without a version in `versions` doesn't need.
- **The workflow has no inputs.** It reads your settings from [the settings file](release.md#the-settings-file), `.config/cutter.yml`. When the release workflow has a `changelog` or `packages` input, the release job releases nothing and says to move it into the file: [Set up a project with `cutter init`](../how-to/cutter-init.md) does.

A test of the built files, such as one that installs the gem, goes in a job that needs `package`, with the same `if:`, and in the release job's `needs:`.

## Outputs

| Output | Holds |
| - | - |
| `commit` | The full SHA of the commit to build, or empty when there is nothing to release. |
| `version` | The version that the commit's files state, such as `0.4.0`, or a pre-release's, such as `2.0.0-beta.1`. Empty when `commit` is, and in a run that releases two or more packages. |
| `tag` | The tag of that version, such as `v0.4.0` or `invoice/v0.4.0`, or empty when `version` is. |
| `versions` | A JSON object that maps the tag prefix of each package that the run releases to its version, such as `{"invoice/":"0.4.0","receipt/":"1.3.0"}`, or `{}`. In a repository of one project, the key is the empty string. A build reads its package's version as `fromJSON(needs.cut.outputs.versions)['invoice/']`, which is empty for a package that the run doesn't release. |

| The run is for | `commit` |
| - | - |
| A push to, or `workflow_dispatch` on, trunk or a `release/X.Y` branch, or a package's release branch | A commit on the run's commit that has the version of each release in its version files. When every version file states its version already, or your project has none, the run's commit. Empty when the changelog lists nothing new, and when [something holds the release back](#what-holds-a-cut-back). |
| A push of a tag, such as `v1.0.0` | The tagged commit, whose version files have to state the tag's version: [A run for a tag you push](release.md#a-run-for-a-tag-you-push). |
| Any run for trunk or a release branch, with [`release-without-tag`](release.md#release-without-tag) set to `false` in the settings file, whatever `tag-tested-commits-only` says | The run's commit, when it would release a version. Cutter writes that version on the branch, as without this workflow, so that the tag you push is on a commit that states it. |
| Any run for trunk or a release branch, with [`tag-tested-commits-only`](release.md#tag-tested-commits-only) set to `true` and `release-without-tag` left at `true` | The run's commit, when it has something to release and every version file states its version already. Empty when one doesn't, and the summary says so: Cutter then writes the version on the branch, and the run of that commit builds and releases it. |
| A `bisect/` branch of the [build cop's](build-cop.md) | A commit always, with a higher version in it, whatever your settings say: [On the build cop's branches](#on-the-build-cops-branches). |
| Any other branch, or a pull request | Empty. |

A commit that no branch has works with `actions/checkout` like any other, in every job of the run and when you run its failed jobs again. GitHub shows it as made by `github-actions[bot]`, and signs it.

## What holds a cut back

The cut stands still for what holds a release back, so that nothing is built in vain. The job then succeeds with an empty `commit`, and its summary says why. The release job looks at the same things again, right before it makes the tag.

- GitHub has a published release of the version, as after you run the job again.
- A tag of the project is on a later commit, or `v1.0.0` waits for the run of its tag: [Releasing a commit with no tag pushed](release.md#releasing-a-commit-with-no-tag-pushed).
- A later commit on the branch reverts a change of this one, or the settings file at the branch's tip has `release-without-tag: false`: [Stopping a release](release.md#stopping-a-release). Once an earlier try of the run has made the tag, neither holds the release, and the workflow gives the tagged commit again.
- A version file states a higher version, has no line that its declaration describes, or states a version that Cutter doesn't read: [A version higher than the preview](release.md#a-version-higher-than-the-preview).
- A version file is a symbolic link, or is under `.github/workflows/`, which GitHub doesn't let a run's token change.
- GitHub lists the commit's tree only in part, past 100,000 entries or 7 MB. Leave this workflow out in such a repository, and Cutter writes each version on your branch instead.

In a repository of several [packages](release.md#packages), each of these holds back its package alone. One commit has the versions of all the others. When a package is held after the cut, as by a revert that lands meanwhile, the release job releases the others from that commit. The held package's version stays unused, and its next release has it.

When GitHub fails a request, the job writes a warning, gives an empty `commit`, and succeeds, and the run releases nothing. The next commit's run releases the changes, or this one's when you run all its jobs again. When the download of Cutter or its Ruby fails, the job fails: run the run's failed jobs again, as the build cop does.

## When two runs release at once

Runs for two commits may both cut `v0.4.0`. No setting is needed for that to end right: the release jobs of a repository run one after another, and each looks at the tags again.

- **The older commit's run releases first.** The newer one's changes that `v0.4.0` lacks call for the next version, which its files don't have, so it releases nothing. The run of the record commit, or of the next push, cuts and releases them.
- **The newer commit's run releases first.** `v0.4.0` has the older commit's changes too, so the older run releases nothing.

Each change is in one release, and the second build was for nothing. When your build is long and your branch busy, have a run wait before it cuts. A concurrency group holds the jobs of one called workflow together, so put the cut, the build, and the release in a workflow of yours, `.github/workflows/ship.yml`, that starts with `on: workflow_call`, and call it from your CI workflow:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  ship:
    needs: test
    uses: ./.github/workflows/ship.yml
    concurrency:
      group: ship
      cancel-in-progress: false
      queue: max
    permissions:
      contents: write
      actions: write
      issues: write
```
<!-- SPDX-SnippetEnd -->

`queue: max` lets each run wait its turn, where GitHub would otherwise cancel the one that waits when another arrives.

## On the build cop's branches

A version can break a build, as when a test holds a version in it. The commit under test isn't to blame for that. The build cop finds out by trying the commit before on a `bisect/` branch, so on such a branch this workflow always gives a commit with a higher version: the one a release of it would have, or the next patch when it has nothing to release. The build then fails there too, and the build cop reverts nothing. No release comes from a `bisect/` branch.

Have your CI workflow run on `workflow_dispatch`, as [the build cop needs](build-cop.md), and don't give these jobs an `if:` that keeps them off `bisect/` branches.

## Permissions

Grant the calling job `contents: write`, to make the commit and to read your files, tags, and history. The job doesn't tag anything or push to a branch, and it never runs your code.

## Cost

A run with nothing to release asks GitHub what [the version workflow](version.md) asks. One that releases reads each version file as the release job does, asks for the commit's tree and the branch's tip, and makes the commit with two requests, and one more for each version file that isn't UTF-8. The release job reads the commit again, with its two trees, before it tags it.
