# Getting started

In this tutorial, we take a Ruby gem from no release workflow to its first release, `v0.1.0`, which Cutter makes from a passing CI run with no tag pushed, and then add the build cop. It takes about half an hour, most of it waiting for CI.

The gem is `invoice`, and the branch that everyone pushes to is `main`. Yours will have another name and other files, and your branch may have another name too; where a step uses `invoice` or `main`, use yours. Cutter calls that branch *trunk*, whatever its name, and so do these pages.

If you get stuck, ask on the [Cutter forum](https://forum.setdef.com/c/cutter), with the step you're on and the run's log.

## Before you start

You need:

- A Ruby gem in a GitHub repository whose default branch is its trunk.
- Tests that pass when you run `bundle exec rake test`, and a gemspec that `gem build invoice.gemspec` builds. In a gem fresh from `bundle gem`, replace the sample test that fails, and fill in each `TODO` in the gemspec.
- The gem's version in `lib/invoice/version.rb`, as `VERSION = "0.0.0"`. `bundle gem` writes `0.1.0` there, which works too, and step 4 says what differs.
- No release yet. If your gem has some, Cutter counts the next version from the highest tag named like `v0.3.2`, so push such a tag on your last release's commit if it has none, and expect other version numbers than the ones here: [The release before it](explanation/versions.md#the-release-before-it).
- Permission to push to trunk.
- GitHub Actions and Issues turned on for the repository. Cutter files an issue when it leaves work for you.

Two steps wait for a CI run, which takes a few minutes. Nothing on the repository's front page changes meanwhile; the **Actions** tab shows the run going.

## 1. Keep a changelog

Create `CHANGELOG.md` at the repository's root, or replace the one `bundle gem` wrote, which lists `0.1.0` as released already. Write it in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form, with what the first release brings under `## [Unreleased]`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `Invoice.total` adds up an invoice's lines.
```
<!-- SPDX-SnippetEnd -->

Cutter reads the entries under `## [Unreleased]` to work out each version and to write each release's notes.

## 2. Add the settings file

Create `.config/cutter.yml`, which Cutter's workflows read. It holds the name of your trunk and the title of each release, and lists the files that state the gem's version, so that Cutter writes each new version into them before it releases:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
title: Invoice
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - path: Gemfile.lock
    kind: Gemfile.lock
    name: invoice
```
<!-- SPDX-SnippetEnd -->

Change only the name after `trunk:`. If your branch is called `trunk`, the line is `trunk: trunk`.

With `kind: version.rb`, Cutter finds the line `VERSION = "0.0.0"`, in the form `bundle gem` writes. With `kind: Gemfile.lock`, it finds the lines for the gem called `name` in your `Gemfile.lock`: [Version files](reference/release.md#version-files).

> [!WARNING]
> **Match the `Gemfile.lock` entry to your repository.** When git tracks `Gemfile.lock` and the entry is missing, the `test` job fails after Cutter raises the version, because Bundler refuses to install from a `Gemfile.lock` that states the old one. When git doesn't track `Gemfile.lock`, delete the entry's three lines, or Cutter releases nothing, because it can't find the file. The entry keeps a `Gemfile.lock` with or without a `CHECKSUMS` section.

## 3. Add the CI workflow

Create `.github/workflows/ci.yml`. It tests the gem, has Cutter make a commit with the next version in the gem's files, builds that commit, and, in a `release` job that needs the rest, calls Cutter's release workflow:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: CI

on:
  push:
    branches: [main, "release/**"]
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
    uses: setdef/Cutter/.github/workflows/cut.yml@v2.11.2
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
    uses: setdef/Cutter/.github/workflows/release.yml@v2.11.2
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

Set `ruby-version` in both jobs to a Ruby your gem supports.

The `cut` and `release` jobs pin Cutter at the tag of one release. The release is immutable, so GitHub lets nobody move its tag: [Pinning Cutter](reference/README.md#pinning-cutter).

Seven parts of these files matter to Cutter:

- **`main` in both files** is one name in two places. GitHub runs CI for a push to the branch in `on:`, and Cutter releases from the branch after `trunk:`.
- **The `cut` job** runs once your tests pass. Cutter works out the version from your changelog and your tags, and makes a commit on yours that writes it into the version files and changes nothing else. No branch has that commit. `package` checks it out by its SHA and builds the gem from it, and `release` tags it, so the gem, and the tree of the tag, state the version they are released as: [The cut workflow](reference/cut.md).
- **`if: needs.cut.outputs.commit != ''` on `package`** skips the build in a run with nothing to release.
- **`version-files` in `.config/cutter.yml`** lists the files that state the version. Your workflow doesn't write the version anywhere.
- **`if: ${{ !cancelled() }}` on `release`** makes GitHub start the job in a run where `test` or `package` failed. Without it, GitHub skips a job that needs a failed job, so Cutter would never check the run, and a tag whose tests failed would stay unreleased with no issue to tell you. With it, Cutter stops the release and, for a tag, files the issue: [Calling it](reference/release.md#calling-it).
- **`tags: ["v*"]`** runs CI for each version tag you push, such as `v1.0.0`, which you push yourself, and that run releases the tag.
- **To test pull requests,** add `pull_request:` to `on:`. The `cut` and `release` jobs pass with a notice in a pull request's run, and do nothing, and `package` is skipped.

Commit all three files, and push them to trunk.

The `release` job lists three permissions: `contents: write`, to tag the commit, publish the release, and push commits to trunk; `actions: write`, to start CI on those commits; and `issues: write`, to file an issue when it leaves work for you. If trunk has a branch rule or a ruleset that stops a direct push, GitHub refuses Cutter's commits until the rule lets `github-actions[bot]` through: [Let Cutter push to trunk](reference/README.md#let-cutter-push-to-trunk). In this file, `test` and `package` get the workflow's `contents: read`, `cut` gets the `contents: write` it lists, to make its commit, and `release` gets the three it lists, whatever default your repository or organization sets for workflows: [Default workflow permissions](reference/README.md#default-workflow-permissions).

> [!NOTE]
> **A repository of several packages.** When your repository holds several gems, each with its changelog, version file, and tags, such as `gems/invoice/` and `gems/receipt/`, list each in `.config/cutter.yml` with its tag prefix, its changelog, and its version files, and have the build put each gem's files in a folder of the artifact named by its tag prefix, such as `invoice/`. A run for trunk then releases each gem whose changelog lists something new, with tags such as `invoice/v0.1.0`:
>
> <!--
> SPDX-SnippetBegin
> SPDX-License-Identifier: MIT-0
> SPDX-SnippetCopyrightText: 2026 setdef
> -->
> ```yaml
> packages:
>   - prefix: invoice/
>     changelog: gems/invoice/CHANGELOG.md
>     version-files:
>       - path: gems/invoice/lib/invoice/version.rb
>         kind: version.rb
>   - prefix: receipt/
>     changelog: gems/receipt/CHANGELOG.md
>     version-files:
>       - path: gems/receipt/lib/receipt/version.rb
>         kind: version.rb
> ```
> <!-- SPDX-SnippetEnd -->
>
> Each gem then releases apart from the others. [Release one package of several](how-to/release-packages.md) shows the whole workflow, with the trigger and the build that such a repository needs.

> [!NOTE]
> **Settings in one file.** `.config/cutter.yml` holds the `changelog`, `packages`, and `release-without-tag` settings too, which the `cut` and `release` jobs both read, so neither job takes an input for them. The inputs of the same names, and `record-command`, are deprecated: [Deprecated settings](reference/release.md#deprecated-settings). A project that gives them in `with:` has Cutter's command line write the file from its inputs, and list the inputs to delete: [Set up a project with `cutter init`](how-to/cutter-init.md).

## 4. Watch the run release v0.1.0

Open the **Actions** tab and wait for the run of **CI** for your commit. Before you open it: what version do you expect it to release, for a gem with no release yet and one entry under `### Added`?

When `test` passes, `cut` makes a commit on yours whose `lib/invoice/version.rb` and `Gemfile.lock` state `0.1.0`. `package` builds the gem from it, and `release` tags it and publishes what `package` built. Open the run, and choose the `release` job's summary:

```text
5be1d07 would release as v0.1.0: CHANGELOG.md lists 1 new entry under Unreleased, under Added.
Published the release v0.1.0 of 9c8b7a6e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
```

`5be1d07` is your commit, and `9c8b7a6` the one that Cutter made on it. If your files stated `0.1.0` from the start, as after `bundle gem`, there is nothing to write, and Cutter releases your commit itself.

A project's first release is `0.1.0`, whatever its entries. Nobody pushed a tag. Check four things:

1. The **Releases** page has `Invoice 0.1.0`, with `invoice-0.1.0.gem` and `SHA256SUMS`, and the notes read `` `Invoice.total` adds up an invoice's lines. ``
2. Trunk has a commit from `github-actions[bot]`, `chore: record v0.1.0 in the changelog`. Pull it: `CHANGELOG.md` now has a `## [0.1.0]` section with today's date, and an empty `## [Unreleased]` above it.
3. `lib/invoice/version.rb` on trunk says `VERSION = "0.1.0"`, and `Gemfile.lock` says `invoice (0.1.0)`. If nobody pushed since your commit, trunk has Cutter's version commit too, `chore: write v0.1.0 into the version files`, below the record. If somebody did, the record commit has the version, and the tag is on a commit beside trunk, which `git pull` doesn't fetch: run `git fetch --tags` to see it.
4. One more run of **CI** started on trunk for the record commit. Cutter starts it, since a commit pushed with the run's token starts no workflow by itself. Its changelog lists nothing new, so it releases nothing.

Download `invoice-0.1.0.gem` from the release, and check its version: `gem spec invoice-0.1.0.gem version` prints a line `version: 0.1.0`.

The release is on GitHub, not on RubyGems.org. To have `gem install invoice` find it, and each later version, set Cutter up to push your gem there: [Push your gem to RubyGems.org](how-to/push-gems.md).

If the run failed instead, read the failed job's log for the reason. When `test` failed, your tests failed; when `release` failed, its log says what Cutter found, as [Why a run stops](reference/release.md#why-a-run-stops) lists. If a warning says that GitHub has no branch of some name, the name after `trunk:` in `.config/cutter.yml` isn't your branch's: put it right, and push. If the run passed and released nothing for another reason, the `release` job's summary and a notice or a warning say why: [Releasing a commit with no tag pushed](reference/release.md#releasing-a-commit-with-no-tag-pushed). If the reason doesn't help, ask on the [forum](https://forum.setdef.com/c/cutter) with the run's log.

## 5. Release the next version

From now on, each change your users would notice lands with its entry under `## [Unreleased]`, and once CI passes on trunk, the same run releases it: [Release a version](how-to/release.md). 1.0.0 is the one release you tag yourself: [Release 1.0.0](how-to/release-1.0.md).

## 6. Add the build cop

Create `.github/workflows/build-cop.yml`, in the mode that only reports:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Build cop

on:
  workflow_run:
    workflows: [CI]
    types: [completed]
  schedule:
    - cron: "11,41 * * * *"
  workflow_dispatch:

permissions: {}

jobs:
  build-cop:
    uses: setdef/Cutter/.github/workflows/build-cop.yml@v2.11.2
    permissions:
      contents: read
      actions: read
    with:
      revert: false
```
<!-- SPDX-SnippetEnd -->

With `revert: false`, the build cop only reads your CI runs and your commits, so the job needs only `read`. Push the file to trunk. After the next CI run on trunk ends, a run of **Build cop** follows. Its summary says trunk is green and there is nothing to do. When trunk next goes red, the summary says what the build cop would do; once its reports match what you would have done, set `revert: true`, raise both permissions to `write`, and add `issues: write`, since the build cop then pushes reverts, runs your jobs again, and files issues: [Put a red trunk right](how-to/build-cop.md#let-it-revert).

## What's next

You now release by landing changelog entries on trunk, and Cutter releases them once CI passes. Next, [Release a version](how-to/release.md) covers each later release, and [How Cutter picks a version](explanation/versions.md) explains how your changelog entries become a version.
