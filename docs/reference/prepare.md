# Prepare

`setdef/Cutter/.github/workflows/prepare.yml` is a reusable workflow, which the first job of your workflow calls. When the changelog lists something new, it makes the commit that this run will release, and pushes it to the branch. Its `commit` output is the commit that your other jobs check out.

## Calling it

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
jobs:
  prepare:
    uses: setdef/Cutter/.github/workflows/prepare.yml@v3.3.4
    permissions:
      contents: write
      actions: read
      issues: write

  test:
    needs: prepare
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - run: bin/test
```
<!-- SPDX-SnippetEnd -->

Every other job needs this one, and checks out its `commit`.

> [!WARNING]
> **A job without the `ref` checks out the commit you pushed,** whose files have the version number before. A test job then tests other files than the ones released, and a build job builds a package with the old number in it. [`cutter lint`](cli.md#cutter-lint) finds a job that lacks it.

The workflow has no inputs. It reads [the settings](settings.md).

## What your workflow's triggers need

| Trigger | Why |
| - | - |
| `push` to trunk | Releases |
| `push` to `release/**` | Fixes that people push to an older version. For packages, `"*/release/**"`. |
| `push` of the tag `v1.0.0` | [Release 1.0.0](../how-to/release-1.0.md). For packages, `"*/v1.0.0"`. |
| `workflow_dispatch` | Cutter starts your workflow with it, after a push of its own |

Your workflow may have other triggers. What Cutter's jobs do in a run goes by its event:

| Event | What Cutter does |
| - | - |
| `push` | What this page and [Release](release.md#what-a-run-does) say |
| `workflow_dispatch` | The same for a branch. For a tag, `prepare` and `release` fail: push the tag, or rerun the run that its push started. |
| Any other, such as `schedule`, `pull_request`, `pull_request_target`, `merge_group`, or `release` | Releases nothing |

In a run that releases nothing, `prepare` and `release` pass, and each says so in its summary. `commit` is the run's commit, so a scheduled run tests the newest commit of your default branch. Cutter tags, publishes, pushes, and files nothing, and `release` neither names your `app-environment` nor reads the `app-private-key` secret.

Whether a branch or a commit passed goes by its runs for `push` and `workflow_dispatch` alone. A run of another event, whatever its result, costs you no commit, doesn't hold a release back or hide that a push broke the branch, and Cutter doesn't run it again. That goes for a pull request from a fork whose branch has the name of one of yours, too.

> [!IMPORTANT]
> **A failure that only a scheduled run finds is yours to act on.** Cutter doesn't revert a commit or file an issue for it.

## The commit it makes

The commit is on the branch's newest commit, and has these changes and no others:

- the new version number, in each of your [version files](version-files.md), if your project has any;
- a dated heading in the changelog, such as `## [0.4.0] - 2026-12-28`, with the entries that were under `## [Unreleased]`, and a link for it at the end of the file;
- whatever your [`record-command`](settings.md#record-command) changes, if you have one.

Its title is `chore: release v0.4.0`, its message has the address of the run that made it, and its author is `github-actions[bot]`. Leave the message as it is: a run that you start again finds its commit by that address. In a repository of several [packages](settings.md#packages), one commit is for every package that has something new, and its message lists their tags. The commit of a [beta](settings.md#breaking) leaves the changelog as it is.

When someone else pushes first, Cutter starts again from the branch's newest commit, three times at most. GitHub starts no run for Cutter's push. This run tests the commit, so its result shows on the commit that you pushed.

## Outputs

| Output | What it holds |
| - | - |
| `commit` | The full SHA to check out: the commit that Cutter made, or, when it made none, the run's commit. Never empty. |
| `version` | The version number that this run will release, such as `0.4.0`. Empty when it will release nothing, and when it will release two or more packages. |
| `versions` | A JSON object with the version number of each package that this run will release, by its prefix, such as `{"invoice/":"0.4.0"}`. `{}` when it will release nothing. With one project, the key is empty. Whatever else a run [leaves out](../how-to/leave-out-work.md#if-you-have-several-packages), it has to build these. |

A beta's number has the form `2.0.0-beta.1`, whatever your version files need: [How a beta is spelled](version-files.md#how-a-beta-is-spelled).

| The run is for | What the job does |
| - | - |
| A push to trunk or a release branch | Makes the commit, unless something [holds it back](#what-holds-it-back) |
| The same, when you run the job again | Gives the commit that it made before, unless somebody has reverted it |
| The tag `v1.0.0` | Gives the tagged commit |
| Any other branch | Gives the run's commit |
| Any [event](#what-your-workflows-triggers-need) but `push` and `workflow_dispatch` | Gives the run's commit |

## What holds it back

In each of these cases, the job succeeds, makes no commit, and says why in the summary:

| Reason | What releases the changes |
| - | - |
| The changelog lists nothing new | Your next push with an entry |
| The branch is red | A run that Cutter starts once the branch is green |
| An earlier version is still being tested | A run that Cutter starts once that version is out, or taken back |
| Cutter took a version back, and nobody has pushed since the version was made | Your next push |
| The tag of 1.0.0 is there, and 1.0.0 isn't out | A run that Cutter starts once 1.0.0 is out, or your next push once you [take it back](../how-to/release-1.0.md#if-100-doesnt-come-out) |
| The changelog has a dated heading for 1.0.0, and nobody has pushed the tag | A run that Cutter starts once you have pushed the tag and 1.0.0 is out, or your next push once the heading is gone |
| A version file states a higher number than the next release | Your next push, once the file states the last release's number again |
| A version file is missing, or has no version number where your settings say it is | The next run, once you put it right. Cutter files an issue. |
| Your `record-command` failed | The next run, once you fix the command. Cutter files an issue. |
| GitHub refused the push | The next run, once you [let Cutter push](README.md#let-cutter-push-to-trunk). Cutter files an issue. |
| Cutter can't read the changelog, as when a heading under `## [Unreleased]` isn't one of Keep a Changelog's six | Your next push, once the changelog is right |
| GitHub failed a request | The next run |

The job fails for [settings](settings.md) that Cutter can't use, since the commit that wrote them is at fault.

## Permissions

| Permission | Why |
| - | - |
| `contents: write` | To read your files, tags, and history, and to push the commit |
| `actions: read` | To see whether the branch is red, or a version is still being tested |
| `issues: write` | To file and close [issues](issues.md) |

This job runs before your tests, and runs your `record-command` if you have one. Cutter keeps its token out of the command's environment: [Tokens and permissions](../explanation/security.md).
