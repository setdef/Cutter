# Cutter

[![Release](https://img.shields.io/github/v/release/setdef/Cutter?label=release)](https://github.com/setdef/Cutter/releases/latest) [![CI](https://img.shields.io/github/actions/workflow/status/setdef/Cutter/ci.yml?branch=trunk&label=CI)](https://github.com/setdef/Cutter/actions/workflows/ci.yml?query=branch%3Atrunk) [![License](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fsetdef%2FCutter%2Ftrunk%2FREUSE.toml&query=%24..%5B%27SPDX-License-Identifier%27%5D&label=license&color=blue)](#license)  
[![Runs on GitHub Actions](https://img.shields.io/badge/runs%20on-GitHub%20Actions-blue?logo=githubactions&logoColor=white)](#compatibility) [![Command line: Linux, macOS, Windows](https://img.shields.io/badge/command%20line-Linux%20%7C%20macOS%20%7C%20Windows-blue)](#compatibility) [![Docs: guides and reference](https://img.shields.io/badge/docs-guides%20and%20reference-blue)](https://cutter.setdef.com/docs/)  
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/cutter/14/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/cutter/14/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/cutter/14/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

Reusable GitHub Actions workflows that release each commit a project's CI passes on trunk, from the files that run built and tested, and revert the commit that turns its trunk red.

https://github.com/user-attachments/assets/07d9ee5c-4bfa-447f-90cb-e38b5da0fedc

## Introduction

Cutter is for maintainers who practice [trunk-based development](https://trunkbaseddevelopment.com/) on GitHub: everyone commits straight to one branch, the trunk, and any commit CI has passed can become a release. Yours may be called `main`, or anything else. You add two jobs to your CI workflow and one short workflow file to your repository, each calling a workflow in Cutter, pinned at a release you choose. With them:

- **Every passing CI run on trunk releases its commit.** When your changelog lists something new and your tests pass, Cutter makes a commit on yours that writes the next version into the files that state it, such as a gem's `version.rb`, and changes nothing else. Your build builds that commit. The `release` job, which needs every other job, then has Cutter tag it, publish the files that run built, write the release notes from your changelog, and record the release on trunk. Nobody pushes a tag, lands a release commit, or waits for a quiet trunk. What others push meanwhile doesn't get into the release, and stops it only when it reverts a change that the release has, or turns releases off. When the runs of two commits release at the same time, the changes that the first release lacks wait for the next run.
- **Only a person releases 1.0.0.** Cutter never picks 1.0.0. You push the tag `v1.0.0`, and with a tag ruleset on your repository, GitHub lets only its admins push it. Every release before it and after it comes from a passing run.
- **A red trunk gets put right.** When a CI run on trunk fails, Cutter runs the failed jobs once more. If they fail again, it finds the commit that broke trunk, reverts it, and starts CI on the revert.
- **Older versions of a library get your fixes.** Each fix that releases from trunk reaches the older minor versions that your backport policy lists, by default the newest, and below 1.0.0 only when it is a security fix. Once 1.1.0 has released, Cutter cuts a `release/1.0` branch from the newest 1.0 tag when the first fix releases from trunk, with that fix cherry-picked onto the branch. Once the branch's CI passes, Cutter releases `v1.0.1` from it the same way. Cutter cherry-picks each later fix onto the branch too. The build cop reverts a fix whose CI fails there, so a fix that doesn't work on 1.0 stays off it.
- **`stable` is your newest stable release.** From 1.0.0 on, Cutter moves a branch, `stable` unless you give another name, to each newest stable release, and you make it your repository's default branch. [Release 1.0.0](docs/how-to/release-1.0.md) shows how.
- **Work Cutter can't finish reaches a person.** When a run leaves work that no later run does by itself, such as a red trunk Cutter can't revert or a release it can't record, Cutter files an issue in your repository that says what happened and what to do, updates it while the problem lasts, and closes it once a later run finds the problem gone. A red run reaches nobody who doesn't open it.

You store no credential for Cutter: every job uses the token GitHub gives each run, with only the permissions you grant it.

Cutter can also take a GitHub App, for the steps GitHub refuses that token. With one, the build cop reverts changes to your workflow files, and the release workflow cuts a release branch from a version with a workflow file that no branch has any more: [Tokens and permissions](docs/explanation/security.md).

If you know these tools, here is how Cutter differs:

- [release-please](https://github.com/googleapis/release-please) keeps a release pull request that bumps the version and the changelog as work lands, and merging it tags the release. Cutter doesn't open a pull request. The run that tested a commit on trunk releases it, with the version written into your files in a commit that never has to land first.
- [semantic-release](https://github.com/semantic-release/semantic-release) works out the version from commit messages, and publishes from CI whenever a push to a release branch carries a change that calls for a release. Cutter works out the version from your changelog, and publishes what the run that passed the commit has built.
- With [Changesets](https://github.com/changesets/changesets), you commit a changeset file with each change, and its GitHub Action opens a pull request that versions your packages from them. Cutter reads the entries you already keep under `## [Unreleased]` in `CHANGELOG.md`.
- GitHub's [merge queue](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue) tests each queued pull request against the latest target branch before it merges it. Cutter is for commits pushed straight to trunk, and it repairs trunk after a push instead.

## A first example

In a project's `.github/workflows/ci.yml`, CI runs for pushes to trunk and for version tags. Its `cut` job has Cutter make a commit with the next version in the gem's files once the tests pass, its `package` job builds that commit, and its `release` job calls Cutter's release workflow, which tags the commit and publishes the gem.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: CI

on:
  push:
    branches: [trunk, "release/**"]
    tags: ["v*"]
  workflow_dispatch:

permissions:
  contents: read

# A push waits behind the run in progress for its branch or tag, and a newer
# push may replace a push that is still waiting, so one run tests every
# commit pushed meanwhile. A run is never canceled while it runs. A rerun of
# a run's failed jobs and a run started by workflow_dispatch each get a group
# of their own, so that no push replaces them while they wait.
concurrency:
  group: ci-${{ github.ref }}${{ (github.event_name == 'workflow_dispatch' || github.run_attempt != '1') && format('-{0}-{1}', github.run_id, github.run_attempt) || '' }}
  cancel-in-progress: false

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
          bundler-cache: true
      - run: bundle exec rake test

  cut:
    needs: test
    uses: setdef/Cutter/.github/workflows/cut.yml@v2.12.2
    permissions:
      contents: write

  package:
    needs: cut
    if: needs.cut.outputs.commit != ''
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.cut.outputs.commit }}
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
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

If your branch isn't called `trunk`, put its name in place of `trunk` under `on:`, and give it to Cutter in `.config/cutter.yml`, at the root of your repository:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
```
<!-- SPDX-SnippetEnd -->

This project is a Ruby gem, `invoice`, whose `lib/invoice/version.rb` states its version. Cutter finds that file, and those of other ecosystems, such as `package.json`, or you list yours: [Version files](docs/reference/release.md#version-files). The commit that the `cut` job makes is on no branch, so `package` checks it out by its SHA. The `test` and `package` jobs are yours to write for your project, and [Getting started](docs/getting-started.md) walks through them. A project whose build stamps the version in, with no file that states it, calls Cutter's [version workflow](docs/reference/version.md) in place of the cut workflow. The `cut` and `release` jobs pin Cutter at the tag of one release. The release is immutable, so GitHub lets nobody move its tag: [Pinning Cutter](docs/reference/README.md#pinning-cutter).

When a run on trunk passes, and the changelog lists something new, its `release` job tags the commit that `cut` made `v0.4.0`, publishes the GitHub release `v0.4.0` with the files that run built, and pushes a commit to trunk that dates the release in `CHANGELOG.md` and writes `0.4.0` into the version files there. It writes in its summary, where `4f2a9c1` is the commit on trunk, and `9c8b7a6` the one that was cut:

```text
4f2a9c1 would release as v0.4.0: CHANGELOG.md lists 3 new entries under Unreleased, one of them under Added, one under Changed, and one under Fixed.
Published the release v0.4.0 of 9c8b7a6e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
```

A tag you push, such as `v1.0.0`, starts a CI run for the tag, which releases it the same way. The `release` job has `if: ${{ !cancelled() }}`, so that it starts even when `test` or `package` failed, and Cutter stops that release, and for a tag files an issue, in place of GitHub skipping the job: [Calling it](docs/reference/release.md#calling-it).

## Compatibility

| What | Needs |
| - | - |
| Where it runs | GitHub Actions on github.com. The jobs in Cutter's workflows run on GitHub-hosted Linux runners (`ubuntu-24.04`), but for the WinGet job, which runs on `windows-2025`. The jobs of your CI workflow that build your release files may run on any runner, GitHub-hosted or self-hosted, on any operating system, since Cutter reads only the artifact they upload and whether each job passed. The build cop needs git 2.40 or later on the runner, as the `ubuntu-24.04` runners have: [Git on the runner](docs/reference/build-cop.md#git-on-the-runner) |
| Your branches | One branch that everyone commits to, of any name: `trunk`, or the name you give as `trunk` in [`.config/cutter.yml`](docs/reference/release.md#the-settings-file). A `release/X.Y` branch for each older version that takes fixes, which Cutter cuts. From 1.0.0 on, a branch that Cutter moves to each newest stable release: `stable`, or the name you give as `stable`. |
| Your versions | [Semantic Versioning](https://semver.org/): `0.X.Y` before 1.0.0, then `X.Y.Z`; tags are `v` plus the version, or, in a repository of several packages, a package's tag prefix, `v`, and the version, such as `invoice/v0.4.0` |
| Your changelog | `CHANGELOG.md`, or one for each package, in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form, with an `## [Unreleased]` section |
| Your CI | A workflow that runs on every push to your trunk, to `release/**`, and of a `v*` tag or each package's tag, can be started with `workflow_dispatch`, never cancels a run in progress (a newer push may replace a run still waiting), and builds your project from the commit that its cut job gives, or with the version that its version job outputs. It may run for `pull_request` too, where Cutter's jobs pass and do nothing. |
| Where releases go | GitHub Releases, and any of these that you add a job for: [RubyGems.org](docs/how-to/push-gems.md) for gems, [npm](docs/how-to/publish-to-npm.md) for npm packages, [PyPI](docs/how-to/publish-to-pypi.md) for wheels, [Homebrew](docs/how-to/publish-to-homebrew.md) for a program in an archive, [Scoop](docs/how-to/publish-to-scoop.md) for a Windows program in a zip, and [WinGet](docs/how-to/publish-to-winget.md) for a Windows app, which Microsoft reviews first. The WinGet job runs on a GitHub-hosted Windows runner (`windows-2025`). For any other place, you write the job. |
| The command line | Optional. A release of Cutter publishes an archive of `cutter` for Linux on x86-64 with glibc 2.28 or later, or on ARM64 with glibc 2.39 or later, macOS 26 or later on Apple silicon, and Windows on x64, with no Ruby to install. It tries the one for Linux on x86-64 before it publishes them: [Get the command line](docs/how-to/get-cutter.md) |
| Your repository | A branch rule or ruleset on your trunk or a `release/X.Y` branch that stops a direct push lets `github-actions[bot]` push, and a tag ruleset that restricts the tags of your releases lets it create them: [Let Cutter push to trunk](docs/reference/README.md#let-cutter-push-to-trunk). From 1.0.0 on, `stable`, or your name for it, is the repository's default branch. Issues are turned on. Before your 1.0.0 release, a tag ruleset that lets only admins create the tag `v1.0.0`. |

Cutter doesn't build your project or run your tests: your CI workflow does both. Cutter reads its results.

Cutter's versions follow Semantic Versioning, and Cutter releases itself with its release workflow. Before 1.0.0, any release may change anything. From 1.0.0 on, a breaking change to a workflow's inputs, outputs, or required permissions, as [the reference](docs/reference/README.md) gives them, raises the major version.

## Installation

Cutter's workflows need nothing installed. Add two jobs to your CI workflow and a workflow file for the build cop, each calling Cutter's workflows pinned at a release, as [Getting started](docs/getting-started.md) shows step by step.

Cutter's command line, `cutter`, is optional. Download the archive for your computer from the release you pin, check it against the release's `SHA256SUMS`, unpack it, and run `cutter` from the folder it makes: [Get the command line](docs/how-to/get-cutter.md).

## Usage

1. **Keep a changelog.** Each change your users would notice gets an entry under `## [Unreleased]`, under `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed`, or `### Security`. Start an entry with `**Breaking:**` when it breaks what a user relies on. Cutter works out each version from these entries: [How Cutter picks a version](docs/explanation/versions.md).
2. **Build the commit your `cut` job gives.** Once your tests pass, Cutter makes a commit on yours that writes the next version into your project's files. Your build checks it out, and uploads the files a release publishes as an artifact: [Publish what your CI builds](docs/how-to/publish-ci-artifacts.md).
3. **Add the release job** to your CI workflow, as in [A first example](#a-first-example). Its inputs and permissions are in [the release workflow's reference](docs/reference/release.md).
4. **Check your files before you push,** with Cutter's command line, which is optional. `cutter lint` checks your changelog and `.config/cutter.yml` by the rules Cutter's workflows apply to them, on your computer or in your CI, and `cutter init` moves your workflows' inputs into `.config/cutter.yml`: [The command line](docs/reference/cli.md).
5. **Release.** Land your changes with their entries on trunk. Each run that passes releases what its changelog lists as new: [Release a version](docs/how-to/release.md).
6. **Add the build cop,** which watches your CI on trunk and reverts the commit that turns it red: [Put a red trunk right](docs/how-to/build-cop.md).
7. **Before 1.0.0, protect the tag `v1.0.0`,** so only a person can release 1.0.0: [Release 1.0.0](docs/how-to/release-1.0.md).
8. **Older versions get your fixes** on `release/X.Y` branches, which Cutter cuts and carries each fix onto: [Release a fix for an older version](docs/how-to/patch-release.md).

## Documentation

- [The documentation's map](docs/README.md): every page, by what it's for, and where to start.
- [Getting started](docs/getting-started.md): a project's first release with Cutter, from an empty workflow folder to a published release.
- How-to guides, each for one task: [release a version](docs/how-to/release.md), [publish what your CI builds](docs/how-to/publish-ci-artifacts.md), [put a red trunk right](docs/how-to/build-cop.md), [release 1.0.0](docs/how-to/release-1.0.md), [release a fix for an older version](docs/how-to/patch-release.md), [fix a release that broke compatibility](docs/how-to/fix-a-breaking-release.md), [keep the version files of a project installed from its tag in step](docs/how-to/check-version-file.md), [release one package of several](docs/how-to/release-packages.md), [push your gem to RubyGems.org](docs/how-to/push-gems.md), [get the command line](docs/how-to/get-cutter.md), and [set up a project with `cutter init`](docs/how-to/cutter-init.md).
- [Reference](docs/reference/README.md): every workflow's inputs, outputs, permissions, and the reasons a run stops, and [the command line's](docs/reference/cli.md) commands, options, and exit statuses.
- Explanations: [how Cutter picks a version](docs/explanation/versions.md), [why a release is a tag on a proven commit](docs/explanation/releases.md), [why the build cop reverts](docs/explanation/build-cop.md), and [tokens and permissions](docs/explanation/security.md).
- [CHANGELOG.md](CHANGELOG.md): what changed in each of Cutter's releases.

## Reporting problems

Ask questions and report problems on the [Cutter forum](https://forum.setdef.com/c/cutter). Include the workflow that went wrong, the tag or commit you ran it on, and its run's log. GitHub Issues are open to the project's collaborators only.

Report a vulnerability privately, never on the forum: [SECURITY.md](SECURITY.md).

## Contributing

To send a patch, email it with `git send-email` to `replies+cutter@forum.setdef.com`, and it becomes a topic on [the forum](https://forum.setdef.com/c/cutter):

```zsh
git send-email --to=replies+cutter@forum.setdef.com -1
```

That sends your newest commit. [git-send-email.io](https://git-send-email.io) shows how to set up `git send-email`. Your patch, your name, and your email address are public from then on.

Before you start, read [CONTRIBUTING.md](CONTRIBUTING.md). It says how a change lands, how files are licensed, and which changes to ask the maintainer about first.

## License

Cutter's code is released under the [MIT License](https://spdx.org/licenses/MIT.html), and its documentation under [CC BY 4.0](LICENSES/CC-BY-4.0.txt). Cutter places no conditions on the projects that call its workflows. An example between SPDX snippet comments, in this README or the pages under `docs/`, is under MIT-0, so you may copy it into your workflows without a notice.

## How this was made

I use four words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I own every diff. Code or prose I requested, an agent built with little or no review from me, but I take ownership of the outcome or product because I tested and iterated. Code or prose I rushed, an agent built with little or no feedback from me, and may or may not be useful (or safe).

Cutter's documentation, this README included, is rushed: an agent wrote it from my goals and decisions, as the specification that Cutter's code is to be built to. [declare-ai.org](https://declare-ai.org/1.0.0/total.html)
