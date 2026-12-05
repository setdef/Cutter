# Getting started

In this tutorial, we take a Ruby gem from no release workflow to its first release, `v0.1.0`, which Cutter makes from a passing CI run on trunk with no tag pushed, and then add the build cop. It takes about half an hour, most of it waiting for CI.

The gem is `invoice`. Yours will have another name and other files; where a step uses `invoice`, use yours.

If you get stuck, ask on the [Cutter forum](https://forum.setdef.com/c/cutter), with the step you're on and the run's log.

## Before you start

You need:

- A Ruby gem in a GitHub repository whose default branch is `trunk`, with a `Rakefile` whose `test` task runs its tests, and its version in `lib/invoice/version.rb` as `VERSION = "0.0.0"`.
- Permission to push to `trunk`.
- GitHub Actions turned on for the repository.

Two steps wait for a CI run, which takes a few minutes. Nothing on the repository's front page changes meanwhile; the **Actions** tab shows the run going.

## 1. Keep a changelog

Create `CHANGELOG.md` at the repository's root, in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form, with what the first release brings under `## [Unreleased]`:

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

## 2. Add the CI workflow

Create `.github/workflows/ci.yml`. It asks Cutter which version this run would release, tests the gem, builds it with that version, and, in a `release` job that needs the rest, calls Cutter's release workflow:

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
  version:
    uses: setdef/Cutter/.github/workflows/version.yml@22b1afac04c89ddbdc1affbf59a49840dd1051ee # v0.9.0
    permissions:
      contents: read

  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          bundler-cache: true
      - run: bundle exec rake test

  package:
    needs: version
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
      # Build the gem with the version this run would release, if any.
      - if: needs.version.outputs.version != ''
        env:
          VERSION: ${{ needs.version.outputs.version }}
        run: sed -i "s/VERSION = \".*\"/VERSION = \"$VERSION\"/" lib/invoice/version.rb
      - run: gem build invoice.gemspec
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: "*.gem"

  release:
    needs: [version, test, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@22b1afac04c89ddbdc1affbf59a49840dd1051ee # v0.9.0
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
      title: Invoice
      record-command: |
        sed -i "s/VERSION = \".*\"/VERSION = \"$CUTTER_VERSION\"/" lib/invoice/version.rb
```
<!-- SPDX-SnippetEnd -->

The `version` and `release` jobs pin Cutter by the full commit SHA of its newest release's tag, with the tag in a comment, both at the same commit: [Pinning Cutter](reference/README.md#pinning-cutter).

Five parts of this file matter to Cutter:

- **The `version` job** asks Cutter which version this run would release, from your changelog and your tags, and keeps its answer for the `release` job.
- **The `sed` step in `package`** writes that version into the gem before it's built, so the gem your tests ran beside and the gem a release publishes both carry it. When the run releases nothing, the step is skipped, and the gem keeps the version it has.
- **`if: ${{ !cancelled() }}` on `release`** makes GitHub start the job in a run where `test` or `package` failed. Without it, GitHub skips a job that needs a failed job, so Cutter would never check the run, and a tag whose tests failed would stay unreleased with no issue to tell you. With it, Cutter stops the release and, for a tag, files the issue: [Calling it](reference/release.md#calling-it).
- **`tags: ["v*"]`** runs CI for each version tag you push, such as `v1.0.0`, which you push yourself, and that run releases the tag.
- **`record-command`** runs after a release, on the branch the released commit is on, which is trunk for this release, and raises `VERSION` there to the released version, so that branch's version file catches up without a release commit. A release from a `release/X.Y` branch is recorded on that branch, with the command, and on trunk, without it: [The record commit](reference/release.md#the-record-commit).

Commit both files, and push them to trunk.

The `release` job's `permissions:` give it `contents: write`, so that it can tag the commit and push the record commit. If trunk has a branch rule or a ruleset that stops a direct push, GitHub refuses that commit until the rule lets `github-actions[bot]` through: [Let Cutter push to trunk](reference/README.md#let-cutter-push-to-trunk). In this file, `test` and `package` get the workflow's `contents: read`, `version` gets the `contents: read` it lists, and `release` gets the two permissions it lists, whatever default your repository or organization sets for workflows: [Default workflow permissions](reference/README.md#default-workflow-permissions).

> [!NOTE]
> **A repository of several packages.** When your repository holds several gems, each with its changelog, version file, and tags, such as `gems/invoice/` and `gems/receipt/`, give the release job one line for each, its tag prefix and its changelog, and push each release's tag with its prefix, such as `invoice/v0.1.0`, since a run for trunk releases no package of several:
>
> <!--
> SPDX-SnippetBegin
> SPDX-License-Identifier: MIT-0
> SPDX-SnippetCopyrightText: 2026 setdef
> -->
> ```yaml
>     with:
>       artifact: release
>       packages: |
>         invoice/ gems/invoice/CHANGELOG.md
>         receipt/ gems/receipt/CHANGELOG.md
> ```
> <!-- SPDX-SnippetEnd -->
>
> Each gem then releases apart from the others. [Release one package of several](how-to/release-packages.md) shows the whole workflow, with the trigger and the build that such a repository needs.

> [!NOTE]
> **Settings in one file.** In place of the `title`, `record-command`, `changelog`, `packages`, and `release-without-tag` inputs, you can keep those settings in `.config/cutter.yml`, which the `version` and `release` jobs both read when it holds any of them, so neither job needs them: [The settings file](reference/release.md#the-settings-file). Once this workflow is in place, Cutter's command line writes that file from its inputs, and lists the inputs to delete: [Set up a project with `cutter init`](how-to/cutter-init.md).

## 3. Watch the run release v0.1.0

Open the **Actions** tab and wait for the run of **CI** for your commit. Before you open it: what version do you expect it to release, for a gem with no release yet and one entry under `### Added`?

When its `version`, `test`, and `package` jobs pass, its `release` job releases the commit. Open the run, and choose the `release` job's summary:

```text
5be1d07 would release as v0.1.0: CHANGELOG.md lists 1 new entry under Unreleased, under Added.
Published the release v0.1.0 of 5be1d07c3a8e9f1d2b4a6c8e0f2d4b6a8c0e2f4d.
```

A project's first release is `0.1.0`, whatever its entries. Nobody pushed a tag: the run tagged the commit it tested `v0.1.0`, then published the release from the gem it built and tested. Check three things:

1. The **Releases** page has `Invoice 0.1.0`, with `invoice-0.1.0.gem` and `SHA256SUMS`, and the notes read `` `Invoice.total` adds up an invoice's lines. ``
2. Trunk has a new commit from `github-actions[bot]`, `chore: record v0.1.0 in the changelog`. Pull it: `CHANGELOG.md` now has a `## [0.1.0]` section with today's date, an empty `## [Unreleased]` above it, and `lib/invoice/version.rb` says `VERSION = "0.1.0"`.
3. A second run of **CI** started on trunk for that commit. Cutter starts it, since a commit pushed with the run's token starts no workflow by itself. Its changelog lists nothing new, so it releases nothing.

Download `invoice-0.1.0.gem` from the release, and check its version: `gem spec invoice-0.1.0.gem version` prints a line `version: 0.1.0`.

If the run failed instead, its failed job's log gives the reason. A failed `test` job is your tests; a failed `release` job gives what Cutter found, as [Why a run stops](reference/release.md#why-a-run-stops) lists. If the run passed and released nothing, the `release` job's summary and a notice or a warning say why: [Releasing a commit with no tag pushed](reference/release.md#releasing-a-commit-with-no-tag-pushed). If the reason doesn't help, ask on the [forum](https://forum.setdef.com/c/cutter) with the run's log.

## 4. Release the next version

From now on, each change your users would notice lands with its entry under `## [Unreleased]`, and the next run for trunk that passes releases it: [Release a version](how-to/release.md). 1.0.0 is the one release you tag yourself: [Release 1.0.0](how-to/release-1.0.md).

## 5. Add the build cop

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
    uses: setdef/Cutter/.github/workflows/build-cop.yml@22b1afac04c89ddbdc1affbf59a49840dd1051ee # v0.9.0
    permissions:
      contents: read
      actions: read
    with:
      revert: false
```
<!-- SPDX-SnippetEnd -->

With `revert: false`, the build cop only reads your CI runs and your commits, so the job needs only `read`. Push the file to trunk. After the next CI run on trunk ends, a run of **Build cop** follows. Its summary says trunk is green and there is nothing to do. When trunk next goes red, the summary says what the build cop would do; once its reports match what you would have done, set `revert: true` and raise both permissions to `write`, since the build cop then pushes reverts and runs your jobs again: [Put a red trunk right](how-to/build-cop.md#let-it-revert).

## What's next

You now release by landing changelog entries on trunk, and each passing run releases them. Next, [Release a version](how-to/release.md) covers each later release, and [How Cutter picks a version](explanation/versions.md) explains how your changelog entries become a version.
