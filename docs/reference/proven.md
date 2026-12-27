# The proven-commit workflow

`setdef/Cutter/.github/workflows/proven.yml` is a reusable workflow. A job early in your CI workflow calls it with `uses:`, and says whether the run's commit is one that Cutter's [release workflow](release.md) wrote and that changes nothing the run of its parent proved: a [version commit](release.md#the-version-commit), or a [record commit](release.md#the-record-commit) of a project with no `record-command`. When it is, the job gives the ID of the parent's run, so that your other jobs skip their work and take what that run built. Each release from trunk costs a CI run on its record commit, and each new version one on its version commit, and with this job those runs build and test nothing again.

## Calling it

Call it from a job that each job you want to skip needs, pinned at the same release of Cutter as your other Cutter jobs:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  proven:
    uses: setdef/Cutter/.github/workflows/proven.yml@v2.12.1
    permissions:
      contents: read
      actions: read
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says. The workflow has no inputs: it reads your settings from [the settings file](release.md#the-settings-file), `.config/cutter.yml`, at the run's commit.

## When a commit proves nothing new

In a run for a `bisect/` branch, `proven` is always `false`. The [build cop](build-cop.md) makes such a branch to see the commit's jobs do their work, and a job that skipped its work would pass there without a test. You need no condition of your own for that. The job asks GitHub nothing and waits for no run, and its summary says why.

In any other run, `proven` is `true` only when all of these hold. Cutter checks what the commit changes, and never trusts its message alone:

1. **Its subject is one Cutter writes:** `chore: write v0.4.0 into the version files`, with one tag or several, or `chore: record v0.4.0 in the changelog`, with a package's tag prefix before the `v` in a repository of several packages.
2. **It has one parent.**
3. **It changes only what such a commit changes,** comparing the parent's tree with the commit's, file by file, with each file's mode:
   - A version commit changes only the [version files](release.md#version-files), declared or found at the parent, of the packages whose tags are in its subject, and in them only the lines that state a version, each from a lower version to its tag's. Every other byte of each file is the parent's.
   - A record commit changes only the changelog of the package whose tag is in its subject and, when it brings the release's version to the branch too, the lines that a version commit of the tag changes. The project has no `record-command`. Cutter reads `record-command` from the settings file alone, so a project whose settings come from the release workflow's inputs gets `false` for every record commit.
   - A file added, deleted, or renamed, a change of a file's mode, and a submodule moved to another commit are changes beyond these.
4. **The project doesn't tag only tested commits.** With [`tag-tested-commits-only: true`](release.md#tag-tested-commits-only), `proven` is `false` for every commit, since a release may tag one of Cutter's, and its run has to test it whole.
5. **The parent's run passed.** The newest run of your calling workflow for the parent, for a `push` or a `workflow_dispatch`, ended with every job a success or skipped. A job that GitHub skipped because its `if:` was false passes: the release workflow writes a version commit only after it saw every earlier job succeed, so a job skipped in that run, such as one that pushes gems only when the run published, comes after the release job. For a record commit whose parent is a version commit that your workflow has no run for, the run of that version commit's parent counts, once the version commit passes these checks too. While that run goes on, the job looks at it again every 15 seconds, for 15 minutes at most: the release job that writes the commit is still running when the commit's run starts.

Otherwise `proven` is `false`, and the job succeeds. For a commit Cutter doesn't write, the summary says so in one line. For any other, a notice says why, as [What a run says](#what-a-run-says) lists, and your jobs do all their work.

## Outputs

| Output | Holds |
| - | - |
| `proven` | `true` when the commit proves nothing new, and `false` otherwise. |
| `run-id` | The ID of the run that proves the commit, the parent's or the one [step 5](#when-a-commit-proves-nothing-new) counts in its place, such as `47797694409`, when `proven` is `true`, and empty otherwise. |
| `kind` | `version` for a proven commit that writes a version into the version files, whether or not it records the release too, `record` for one that changes the changelog alone, and empty when `proven` is `false`. |

Not in v0.10.6 or earlier: `kind`. With an earlier pin, `kind` is empty, so the example below builds in every run.

## Skip your tests

With [the cut workflow](cut.md), a run builds only what it releases, so your tests are all there is to skip. Each job that tests needs `proven`, and each of its steps tests the output in an `if:`. Skip the steps, not the job: the release job stops a release when a job in its `needs:` was skipped ([Calling it](release.md#calling-it)).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
jobs:
  proven:
    uses: setdef/Cutter/.github/workflows/proven.yml@v2.12.1
    permissions:
      contents: read
      actions: read

  test:
    needs: proven
    runs-on: ubuntu-24.04
    steps:
      - if: needs.proven.outputs.proven != 'true'
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - if: needs.proven.outputs.proven != 'true'
        run: bin/test
```
<!-- SPDX-SnippetEnd -->

The `cut` job needs `test`, and the jobs after it stay as [Calling it](cut.md#calling-it) shows, with no `if:` on `proven`. The run of a record commit may have a release to make: when two runs ended close together, the one that came second left its changes to it. That run then builds the commit it cuts.

> [!WARNING]
> **Don't take the parent's files in such a run.** The parent's run may have built the same changes under another version, the one that the other run then released.

## Skip your work and take the parent's files

This is for a CI workflow that calls [the version workflow](version.md), whose build runs in every run.

Each job that you want to skip needs `proven`, and each of its steps tests the output in an `if:`. Skip the steps, not the job: the release job stops a release when a job in its `needs:` was skipped ([Calling it](release.md#calling-it)). A job that builds what the release publishes downloads the parent's run's artifact instead on a record commit, with `actions/download-artifact` and its `run-id` input, and uploads it again under the same name, since the release workflow publishes the artifact of the run it is in. On a version commit it builds again, as the warning below says.

This CI workflow tests a project and builds an archive of it, whose name `bin/build` takes from the version it is given:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
jobs:
  proven:
    uses: setdef/Cutter/.github/workflows/proven.yml@v2.12.1
    permissions:
      contents: read
      actions: read

  version:
    uses: setdef/Cutter/.github/workflows/version.yml@v2.12.1
    permissions:
      contents: read

  test:
    needs: proven
    runs-on: ubuntu-24.04
    steps:
      - if: needs.proven.outputs.proven != 'true'
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - if: needs.proven.outputs.proven != 'true'
        run: bin/test

  build:
    needs: [proven, version]
    runs-on: ubuntu-24.04
    # actions: read lets the job download another run's artifact.
    permissions:
      contents: read
      actions: read
    steps:
      - if: needs.proven.outputs.kind != 'record'
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - if: needs.proven.outputs.kind != 'record'
        env:
          VERSION: ${{ needs.version.outputs.version }}
        run: bin/build "$VERSION" dist
      - if: needs.proven.outputs.kind == 'record'
        uses: actions/download-artifact@9000827ccba6bdab643e8b6fd33ac0654aef8333 # v8.0.2
        with:
          name: release
          path: dist
          run-id: ${{ needs.proven.outputs.run-id }}
          github-token: ${{ github.token }}
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: dist/*
          if-no-files-found: error

  release:
    needs: [version, test, build]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.1
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

On a commit that proves nothing new, `test` doesn't check out the project or run any tests. On a record commit, `build` downloads the archive that the parent's run uploaded as `release`, and uploads it to this run as `release`. On a version commit and on any other commit, `build` builds the archive, which the `release` job publishes when this run releases a version. On a commit that proves something new, `test` does its work too. The `version` job runs in every run, as the `release` job needs its record.

> [!WARNING]
> **On a version commit, `build` builds again, because the parent's tree states the version before.** The parent's run built that tree, whose version files state the version before the one the commit writes, though that run's `version` job output the version the commit's run releases. A gem that `gem build` builds takes its version from `lib/invoice/version.rb`, as `bundle gem` writes it, so the parent's run built a gem of the version before, and the release would publish it under the commit's tag. So the example downloads the parent's archive only when `kind` is `record`. A build that puts the `version` output in the name of every file it writes, as `bin/build` does, and packs no file of your tree that states the version may take the parent's files on a version commit too: test `needs.proven.outputs.proven == 'true'` there instead.

## Permissions

Grant the calling job these two, and no others:

| Permission | Why |
| - | - |
| `contents: read` | To read the commit, the trees of the commit and its parent, the settings file, the version files, the tags, and the history. |
| `actions: read` | To read the runs of your workflow for the parent, and their jobs. |

The workflow's job asks for both, and GitHub doesn't start a run of your CI workflow whose calling job grants less: the whole run fails before any job starts. A job that downloads the parent's artifact needs `actions: read` too.

## What a run says

Each notice and the summary start with the commit's first seven characters.

| Message | Kind | Cause |
| - | - | - |
| `4f2a9c1 proves nothing new: it writes v0.4.0 into the version files and changes nothing else, and every job of its parent's run [47797694409](https://github.com/acme/invoice/actions/runs/47797694409) passed.` | notice | A version commit proves nothing new. For a record commit, it says `it records v0.4.0 in CHANGELOG.md and changes nothing else`, or, with the version, `it records v0.4.0 in CHANGELOG.md, writes it into the version files, and changes nothing else`. Where the run of the parent's parent counts, it says `its parent's parent's run`. |
| `4f2a9c1 may prove something new: it is no commit Cutter writes.` | summary | The subject is none of Cutter's. Nearly every commit is one, so the run writes no notice. |
| `4f2a9c1 may prove something new: the run is for a bisect/ branch, where the build cop tries a commit to see its jobs do their work.` | summary | The run is for a `bisect/` branch. |
| `4f2a9c1 may prove something new: it has 2 parents, where a commit Cutter writes has one.` | notice | A merge, or a commit with no parent, has a subject of Cutter's. |
| `4f2a9c1 may prove something new: Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string.` | notice | Cutter can't use the settings file, as the release workflow [can't](release.md#why-a-run-stops). |
| `4f2a9c1 may prove something new: tag-tested-commits-only is true, so a commit that may get a tag has to be tested whole.` | notice | The project [tags only tested commits](release.md#tag-tested-commits-only). |
| `4f2a9c1 may prove something new: v0.4.0 starts with no package's tag prefix: invoice/.` | notice | The subject's tag is of no package the settings list. |
| `4f2a9c1 may prove something new: the project has a record-command, whose changes Cutter can't judge.` | notice | A record commit of a project with a `record-command`. |
| `4f2a9c1 may prove something new: Cutter reads a project's record-command only from .config/cutter.yml, and the commit has no such file that holds any of the release workflow's settings, so Cutter can't tell whether one made part of it.` | notice | A record commit of a project whose settings come from the release workflow's inputs. |
| `4f2a9c1 may prove something new: it changes README.md, where a commit that writes versions changes only the version files' lines that state them, from lower ones.` | notice | The commit changes more than its kind does. For a record commit, it ends `a commit that records a release changes only CHANGELOG.md and the version files' lines that state a version, from lower ones`, or at `CHANGELOG.md` when the changelog is the one file it changes, as when it adds the file. |
| `4f2a9c1 may prove something new: GitHub cut short its listing of the tree of 4f2a9c1 or of its parent.` | notice | A tree holds more than GitHub lists in one answer: 100,000 entries or 7 MB. |
| `4f2a9c1 may prove something new: ci.yml has no run for a push or a dispatch of the parent, 3e1d2c4.` | notice | The parent has no run of your workflow that tested it, as for a commit pushed with others after it. |
| `4f2a9c1 may prove something new: run [47797694409](https://github.com/acme/invoice/actions/runs/47797694409) of ci.yml at the parent, 3e1d2c4, was still going after 15 minutes.` | notice | The parent's newest run didn't end in time. |
| `4f2a9c1 may prove something new: test and lint did not pass in run [47797694409](https://github.com/acme/invoice/actions/runs/47797694409) of ci.yml at the parent, 3e1d2c4.` | notice | A job of the parent's newest run ended with neither a success nor a skip: it failed or was canceled. A run with no job ends `has no job`. |
| `4f2a9c1 may prove something new: Cutter can't tell, since GitHub answered 502 to GET /repos/acme/invoice/actions/runs/47797694409/jobs?filter=latest&per_page=30.` | notice | A request to GitHub failed. The message gives the request and GitHub's status, and nothing of its answer. |

## What it doesn't do

- **Judge a commit of yours.** Only a commit with a subject Cutter writes can prove nothing new. Which of your checks a commit of yours reaches is yours to judge, from which files each check reads.
- **Judge what a `record-command` changed.** It is your code, and Cutter can't tell what its changes reach.
- **Skip your work.** The job only gives its outputs. GitHub skips each of your steps whose `if:` on `proven` is false; with no step that tests it, the run does all its work.
- **Fail for a doubt.** When Cutter can't tell whether a commit proves nothing new, the job outputs `false` and succeeds. If the job fails anyway, as when GitHub loses its runner, GitHub skips each job that needs it, and the release job holds the release.

## Cost

A run for a commit Cutter doesn't write asks GitHub for the commit alone. A run for one of Cutter's asks for the settings file, the two trees, the files a version commit's lines are in at the parent, and, for a project whose version files Cutter finds, the tags and the files it reads to find them; then one request for the parent's runs, and one more every 15 seconds while the newest goes on, up to 61 in all, and one for that run's jobs. For a record commit whose parent has no run, it asks for the parent too, and, when that is a version commit, for what a run for the version commit asks for. The job holds a runner while it waits, and every job that needs it waits too.
