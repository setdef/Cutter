# The proven-commit workflow

`setdef/Cutter/.github/workflows/proven.yml` is a reusable workflow. A job early in your CI workflow calls it with `uses:`, and says whether the run's commit is one that Cutter's [release workflow](release.md) wrote and that changes nothing the run of its parent proved: a [version commit](release.md#the-version-commit), or a [record commit](release.md#the-record-commit) of a project with no `record-command`. When it is, the job gives the ID of the parent's run, so that your other jobs skip their work and take what that run built. Each release from trunk costs a CI run on its record commit, and each new version one on its version commit, and with this job those runs build and test nothing again.

Not in v0.10.4 or earlier: [setdef/Cutter#134](https://github.com/setdef/Cutter/issues/134).

## Calling it

Call it from a job that each job you want to skip needs, pinned at the same commit of Cutter as your other Cutter jobs:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  proven:
    uses: setdef/Cutter/.github/workflows/proven.yml@d18468e4de9540fa0c3c67c99206486e75879760 # v0.10.4
    permissions:
      contents: read
      actions: read
```
<!-- SPDX-SnippetEnd -->

The job pins Cutter by commit, as [Pinning Cutter](README.md#pinning-cutter) says. It takes no inputs: it reads your settings from [the settings file](release.md#the-settings-file), `.config/cutter.yml`, at the run's commit.

## When a commit proves nothing new

The job sets `proven` to `true` only when all of these hold. Cutter checks what the commit changes, and never trusts its message alone:

1. **Its subject is one Cutter writes:** `chore: write v0.4.0 into the version files`, with one tag or several, or `chore: record v0.4.0 in the changelog`, with a package's tag prefix before the `v` in a repository of several packages, and with the build number after the version for a project with [`version-from`](release.md#version-from), as in `chore: record v4.1.0-2 in the changelog`.
2. **It has one parent.**
3. **It changes only what such a commit changes,** comparing the parent's tree with the commit's, file by file, with each file's mode:
   - A version commit changes only the [version files](release.md#version-files), declared or found at the parent, of the packages whose tags are in its subject, and in them only the lines that state a version, each from a lower version to its tag's. Every other byte of each file is the parent's.
   - A record commit changes only the changelog of the package whose tag is in its subject, and the project has no `record-command`. Cutter reads `record-command` from the settings file alone, so a project whose settings come from the release workflow's inputs gets `false` for every record commit.
   - A file added, deleted, or renamed, a change of a file's mode, and a submodule moved to another commit are changes beyond these.
4. **The parent's run passed.** The newest run of your calling workflow for the parent, for a `push` or a `workflow_dispatch`, ended with every job a success. A job that an `if:` skipped counts as one that didn't pass, as the release workflow counts it. While that run goes on, the job looks at it again every 15 seconds, for 15 minutes at most: the release job that writes the commit is still running when the commit's run starts.

Otherwise `proven` is `false`, and the job succeeds. For a commit Cutter doesn't write, the summary says so in one line. For any other, a notice says why, as [What a run says](#what-a-run-says) lists, and your jobs do all their work.

A job of yours that runs only when the run published a release, such as one that calls [the RubyGems.org workflow](rubygems.md) with `if: needs.release.outputs.published == 'true'`, is skipped in a run that wrote a version commit, since that run published nothing. Its version commit then gets `false`. To have version commits proven, leave out such an `if:` where the job does nothing in a run that published nothing, as the RubyGems.org job pushes nothing when `releases` is `{}`, or put the condition on the job's steps.

## Outputs

| Output | Holds |
| - | - |
| `proven` | `true` when the commit proves nothing new, and `false` otherwise. |
| `run-id` | The ID of the parent's run that proves the commit, such as `47797694409`, when `proven` is `true`, and empty otherwise. |

## Skip your work and take the parent's files

Each job that you want to skip needs `proven`, and each of its steps reads the output. Skip the steps, not the job: the release job stops a release when a job in its `needs:` was skipped ([Calling it](release.md#calling-it)). A job that builds what the release publishes downloads the parent's run's artifact instead, with `actions/download-artifact` and its `run-id` input, and uploads it again under the same name, since the release workflow publishes the artifact of the run it is in.

This CI workflow tests a project and builds an archive of it, whose name `bin/build` takes from the version it is given:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
jobs:
  proven:
    uses: setdef/Cutter/.github/workflows/proven.yml@d18468e4de9540fa0c3c67c99206486e75879760 # v0.10.4
    permissions:
      contents: read
      actions: read

  version:
    uses: setdef/Cutter/.github/workflows/version.yml@d18468e4de9540fa0c3c67c99206486e75879760 # v0.10.4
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
      - if: needs.proven.outputs.proven != 'true'
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - if: needs.proven.outputs.proven != 'true'
        env:
          VERSION: ${{ needs.version.outputs.version }}
        run: bin/build "$VERSION" dist
      - if: needs.proven.outputs.proven == 'true'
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
    uses: setdef/Cutter/.github/workflows/release.yml@d18468e4de9540fa0c3c67c99206486e75879760 # v0.10.4
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

On a commit that proves nothing new, `test` checks out nothing and runs nothing, and `build` downloads the archive that the parent's run uploaded as `release`, and uploads it to this run as `release`, which the `release` job publishes when this run releases a version. On any other commit, both jobs do their work. The `version` job runs in every run, as the `release` job needs its record.

> [!WARNING]
> **On a version commit, the parent's tree states the version before.** The parent's run built that tree, whose version files state the version before the one the commit writes, though that run's `version` job named the version the commit's run releases. So take the parent's files only when nothing you build holds a file of your tree that states the version, and your build names every file with the `version` output, as `bin/build` does. A gem that `gem build` builds is no such file: its gemspec reads the version from `lib/invoice/version.rb`, as `bundle gem` writes it, so the parent's run built a gem of the version before, and the release would publish it under the commit's tag. Build such files again on a version commit, and skip only the steps that check, such as tests and linters.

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
| `4f2a9c1 proves nothing new: it writes v0.4.0 into the version files and changes nothing else, and every job of its parent's run [47797694409](https://github.com/acme/invoice/actions/runs/47797694409) passed.` | notice | A version commit proves nothing new. For a record commit, it says `it records v0.4.0 in CHANGELOG.md and changes nothing else`. |
| `4f2a9c1 may prove something new: it is no commit Cutter writes.` | summary | The subject is none of Cutter's. Nearly every commit is one, so the run writes no notice. |
| `4f2a9c1 may prove something new: it has 2 parents, where a commit Cutter writes has one.` | notice | A merge, or a commit with no parent, has a subject of Cutter's. |
| `4f2a9c1 may prove something new: Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string.` | notice | Cutter can't use the settings file, as the release workflow [can't](release.md#why-a-run-stops). |
| `4f2a9c1 may prove something new: v0.4.0 starts with no package's tag prefix: invoice/.` | notice | The subject's tag is of no package the settings list. |
| `4f2a9c1 may prove something new: the project has a record-command, whose changes Cutter can't judge.` | notice | A record commit of a project with a `record-command`. |
| `4f2a9c1 may prove something new: Cutter reads a project's record-command only from .config/cutter.yml, and the commit has no such file that holds any of the release workflow's settings, so Cutter can't tell whether one made part of it.` | notice | A record commit of a project whose settings come from the release workflow's inputs. |
| `4f2a9c1 may prove something new: it changes README.md, where a commit that writes versions changes only the version files' lines that state them, from lower ones.` | notice | The commit changes more than its kind does. For a record commit, it ends `a commit that records a release changes only CHANGELOG.md`. |
| `4f2a9c1 may prove something new: GitHub cut short its listing of the tree of 4f2a9c1 or of its parent.` | notice | A tree holds more than GitHub lists in one answer: 100,000 entries or 7 MB. |
| `4f2a9c1 may prove something new: ci.yml has no run for a push or a dispatch of the parent, 3e1d2c4.` | notice | The parent has no run of your workflow that tested it, as for a commit pushed with others after it. |
| `4f2a9c1 may prove something new: run [47797694409](https://github.com/acme/invoice/actions/runs/47797694409) of ci.yml at the parent, 3e1d2c4, was still going after 15 minutes.` | notice | The parent's newest run didn't end in time. |
| `4f2a9c1 may prove something new: test and lint did not pass in run [47797694409](https://github.com/acme/invoice/actions/runs/47797694409) of ci.yml at the parent, 3e1d2c4.` | notice | A job of the parent's newest run ended other than with a success: it failed, was canceled, or was skipped. A run with no job ends `has no job`. |
| `4f2a9c1 may prove something new: Cutter can't tell, since GitHub answered 502 to GET /repos/acme/invoice/actions/runs/47797694409/jobs?filter=latest&per_page=30.` | notice | A request to GitHub failed. The message gives the request and GitHub's status, and nothing of its answer. |

## What it doesn't do

- **Judge a commit of yours.** Only a commit with a subject Cutter writes can prove nothing new. Which of your checks a commit of yours reaches is yours to judge, from which files each check reads.
- **Judge what a `record-command` changed.** It is your code, and Cutter can't tell what its changes reach.
- **Skip your jobs.** Your jobs read `proven` and decide; with no job that reads it, the run does all its work.
- **Fail for a doubt.** No doubt fails the job. If the job fails anyway, as when GitHub loses its runner, GitHub skips each job that needs it, and the release job holds the release.

## Cost

A run for a commit Cutter doesn't write asks GitHub for the commit alone. A run for one of Cutter's asks for the settings file, the two trees, the files a version commit's lines are in at the parent, and, for a project whose version files Cutter finds, the tags and the files it reads to find them; then one request for the parent's runs, and one more every 15 seconds while the newest goes on, up to 61 in all, and one for that run's jobs. The job holds a runner while it waits, and every job that needs it waits too.
