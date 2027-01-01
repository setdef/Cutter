# Cutter

[![Release](https://img.shields.io/github/v/release/setdef/Cutter?label=release)](https://github.com/setdef/Cutter/releases/latest) [![Tests](https://img.shields.io/github/actions/workflow/status/setdef/Cutter/ci.yml?branch=trunk&label=tests)](https://github.com/setdef/Cutter/actions/workflows/ci.yml?query=branch%3Atrunk) [![License](https://img.shields.io/badge/dynamic/toml?url=https%3A%2F%2Fraw.githubusercontent.com%2Fsetdef%2FCutter%2Ftrunk%2FREUSE.toml&query=%24..%5B%27SPDX-License-Identifier%27%5D&label=license&color=blue)](#license)  
[![Runs on GitHub Actions](https://img.shields.io/badge/runs%20on-GitHub%20Actions-blue?logo=githubactions&logoColor=white)](#compatibility) [![Command line: Linux, macOS, Windows](https://img.shields.io/badge/command%20line-Linux%20%7C%20macOS%20%7C%20Windows-blue)](#compatibility) [![Docs: guides and reference](https://img.shields.io/badge/docs-guides%20and%20reference-blue)](https://cutter.setdef.com/docs/)  
[![Forum: Discussion](https://img.shields.io/badge/forum-discussion-5865F2.svg?logo=discourse)](https://forum.setdef.com/tags/c/cutter/14/discussion) [![Forum: Bug Reports](https://img.shields.io/badge/forum-bug_reports-4954d5.svg?logo=discourse)](https://forum.setdef.com/tags/c/cutter/14/bug) [![Forum: Announcements](https://img.shields.io/badge/forum-announcements-3b44ac.svg?logo=discourse)](https://forum.setdef.com/tags/c/cutter/14/announcement) [![Certified Shovelware](https://justin.searls.co/img/shovelware.svg)](https://justin.searls.co/shovelware/)

GitHub Actions workflows that release your project each time you push a change that passes its tests, and take back a change that doesn't.

https://github.com/user-attachments/assets/07d9ee5c-4bfa-447f-90cb-e38b5da0fedc

## Introduction

Cutter is for people who maintain a library or a program on GitHub, and work the [trunk-based](https://trunkbaseddevelopment.com/) way: everyone pushes to one branch, and that branch is always fit to release.

You keep a changelog. Cutter does the rest:

- **It releases.** When you push a change with a line in the changelog, Cutter works out the next version number, writes it into your files, and dates the changelog. Your tests run on that commit. If they pass, Cutter tags it and publishes the release, with your notes and your files.
- **It keeps trunk green.** When a push breaks the tests, Cutter's build cop makes sure that it wasn't a flaky test or an outage, finds the commit, and reverts it.
- **It takes your fixes to older versions.** From 1.0 on, a fix you make on trunk goes to the versions that people still use, such as 1.1.1 when you're at 1.2.
- **It asks when it needs you.** What Cutter can't finish, it puts in an issue in your repository that says what to do.

Only you release 1.0.0.

Cutter does this one way, the same for every project. It runs on GitHub's computers with the token that GitHub gives each run, so there is no service to sign up for. To release on GitHub, there is no key to store either.

How it compares with tools you may know:

- [release-please](https://github.com/googleapis/release-please) and [Changesets](https://github.com/changesets/changesets) open a pull request for each release, and somebody merges it. Cutter opens none, and releases each change by itself.
- [semantic-release](https://github.com/semantic-release/semantic-release) works out the version number from your commit messages. Cutter reads your changelog, which you write for your users anyway.
- GitHub's [merge queue](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue) tests pull requests before they land. Cutter is for people who push straight to trunk, and puts trunk right afterward. It works with pull requests too.

## A first example

This workflow tests and releases a Ruby gem. The jobs `prepare` and `release` are Cutter's:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Test and release

on:
  push:
    branches: [main, "release/**"]
    tags: [v1.0.0]
  workflow_dispatch:

permissions:
  contents: read

jobs:
  prepare:
    uses: setdef/Cutter/.github/workflows/prepare.yml@v3.2.1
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
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
          bundler-cache: true
      - run: bundle exec rake test

  release:
    needs: [prepare, test]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v3.2.1
    permissions:
      contents: write
      actions: write
      issues: write
```
<!-- SPDX-SnippetEnd -->

You push a change with this in `CHANGELOG.md`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
## [Unreleased]

### Added

- `Invoice.average` gives the average of an invoice's lines.
```
<!-- SPDX-SnippetEnd -->

A few minutes later, trunk has a commit of Cutter's, tagged `v0.4.1`, in which `version.rb` says 0.4.1 and your line is under `## [0.4.1]` with today's date. GitHub has the release.

## Compatibility

| What | Needs |
| - | - |
| Your repository | On github.com, with GitHub Actions and issues turned on |
| Your main branch | Any name. Cutter has to be allowed to push to it: [Let Cutter push to trunk](docs/reference/README.md#let-cutter-push-to-trunk). |
| Your versions | [Semantic Versioning](https://semver.org/), with tags such as `v0.4.1` |
| Your changelog | In the form of [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) |
| Your language | Any. Cutter finds the version number in the files of Ruby, JavaScript, Rust, and Python projects, and you can list others: [Version files](docs/reference/version-files.md). |
| Your repository's packages | One, or several that are released apart: [Release several packages](docs/how-to/release-packages.md) |
| Where releases go | GitHub, and if you like, [RubyGems.org](docs/how-to/push-gems.md), [npm](docs/how-to/publish-to-npm.md), [PyPI](docs/how-to/publish-to-pypi.md), [Homebrew](docs/how-to/publish-to-homebrew.md), [Scoop](docs/how-to/publish-to-scoop.md), and [WinGet](docs/how-to/publish-to-winget.md) |
| The command line | Linux with glibc on x86-64 or ARM64, macOS 26 on Apple silicon, or Windows on x64. You use it to set a project up. |

Your tests and your build stay yours. Cutter runs neither, and goes by whether your jobs pass.

## Installation

Download [`cutter`](docs/how-to/get-cutter.md), and run it in your project:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init
```
<!-- SPDX-SnippetEnd -->

It writes the settings and the build cop's workflow, and shows the two jobs to add to the workflow that runs your tests: [Set up a project](docs/how-to/cutter-init.md).

To try Cutter on a practice project first, follow [Getting started](docs/getting-started.md).

## Usage

- **To release a change,** push it with a line under `## [Unreleased]`: [Release a version](docs/how-to/release.md).
- **To stop a release,** revert it before its tests are done: [Stop a release](docs/how-to/stop-a-release.md).
- **To fix an older version,** fix trunk: [Release a fix for an older version](docs/how-to/patch-release.md).
- **To release 1.0.0,** push its tag yourself: [Release 1.0.0](docs/how-to/release-1.0.md).

## Documentation

- [Getting started](docs/getting-started.md): a practice project, from an empty folder to its second release.
- [How-to guides](docs/README.md#how-to): each for one task.
- [Explanations](docs/README.md#explanations): why Cutter releases the way it does, how it picks a version, and what its permissions are for.
- [Reference](docs/reference/README.md): every workflow, setting, and command.
- [CHANGELOG.md](CHANGELOG.md): what changed in each release of Cutter.

## Reporting problems

Ask questions and report problems on the [Cutter forum](https://forum.setdef.com/c/cutter). Say which run went wrong, and include its log. GitHub Issues are open to the project's collaborators only.

Report a vulnerability privately, never on the forum: [SECURITY.md](SECURITY.md).

## Contributing

Email your patch with `git send-email` to `replies+cutter@forum.setdef.com`, and it becomes a topic on [the forum](https://forum.setdef.com/c/cutter):

```zsh
git send-email --to=replies+cutter@forum.setdef.com -1
```

[git-send-email.io](https://git-send-email.io) shows how to set that up. Your patch, your name, and your email address are public from then on. Read [CONTRIBUTING.md](CONTRIBUTING.md) before you start.

## License

Cutter's code is released under the [MIT License](https://spdx.org/licenses/MIT.html), and its documentation under [CC BY 4.0](LICENSES/CC-BY-4.0.txt). Cutter places no conditions on the projects that call its workflows. An example between SPDX snippet comments, in this README or the pages under `docs/`, is under MIT-0, so you may copy it into your workflows without a notice.

## How this was made

I use four words for how code and prose comes to exist. Code or prose I wrote, I typed by hand, with nothing generated. Code or prose I wrought, an AI agent generated while I iterated with it, and I reviewed every change before committing it, so I own every diff. Code or prose I requested, an agent built with little or no review from me, but I take ownership of the outcome or product because I tested and iterated. Code or prose I rushed, an agent built with little or no feedback from me, and may or may not be useful (or safe).

Cutter's documentation, this README included, is rushed: an agent wrote it from my goals and decisions, as the specification that Cutter's code is to be built to. [declare-ai.org](https://declare-ai.org/1.0.0/total.html)
