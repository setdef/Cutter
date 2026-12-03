# Getting started

In this tutorial, we take a Ruby gem from no release workflow to its first release, `v0.1.0`, made by Cutter from a tag, and then add the build cop. It takes about half an hour, most of it waiting for CI.

The gem is `invoice`. Yours will have another name and other files; where a step uses `invoice`, use yours.

If you get stuck, ask on the [Cutter forum](https://forum.setdef.com/c/cutter), with the step you're on and the run's log.

## Before you start

You need:

- A Ruby gem in a GitHub repository whose default branch is `trunk`, with a `Rakefile` whose `test` task runs its tests, and its version in `lib/invoice/version.rb` as `VERSION = "0.0.0"`.
- Permission to push to `trunk` and to push tags.
- GitHub Actions turned on for the repository.

Three steps wait for a CI run, which takes a few minutes. Nothing on the repository's front page changes meanwhile; the **Actions** tab shows the run going.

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

Create `.github/workflows/ci.yml`. It tests the gem, builds it, and, in a `release` job that needs both, calls Cutter's release workflow:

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
          bundler-cache: true
      - run: bundle exec rake test

  package:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
      # On a tag run, build the gem with the tag's version.
      - if: github.ref_type == 'tag'
        run: sed -i "s/VERSION = \".*\"/VERSION = \"${GITHUB_REF_NAME#v}\"/" lib/invoice/version.rb
      - run: gem build invoice.gemspec
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: "*.gem"

  release:
    needs: [test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: write
      actions: write
    with:
      artifact: release
      title: Invoice
      record-command: |
        sed -i "s/VERSION = \".*\"/VERSION = \"$CUTTER_VERSION\"/" lib/invoice/version.rb
```
<!-- SPDX-SnippetEnd -->

The `release` job pins Cutter by the full commit SHA of its newest release's tag, with the tag in a comment: [Pinning Cutter](reference/README.md#pinning-cutter).

Three parts of this file matter to Cutter:

- **`tags: ["v*"]`** runs CI for each version tag, and that run is the release.
- **The `sed` step in `package`** writes the tag's version into the gem before it's built, so the gem your tests ran beside and the gem a release publishes both carry the tag's version.
- **`record-command`** runs after a release, on the branch the tag is on, which is trunk for this release, and raises `VERSION` there to the released version, so that branch's version file catches up without a release commit. A tag on a `release/X.Y` branch is recorded on that branch, with the command, and on trunk, without it: [The record commit](reference/release.md#the-record-commit).

Commit both files, and push them to trunk.

The `release` job's `permissions:` give it `contents: write`, so that it can push the record commit. If trunk has a branch rule or a ruleset that stops a direct push, GitHub refuses that commit until the rule lets `github-actions[bot]` through: [Let Cutter push to trunk](reference/README.md#let-cutter-push-to-trunk). In this file, `test` and `package` get the workflow's `contents: read` and `release` gets the two permissions it lists, whatever default your repository or organization sets for workflows: [Default workflow permissions](reference/README.md#default-workflow-permissions).

> [!NOTE]
> **A repository of several packages.** When your repository holds several gems, each with its changelog, version file, and tags, such as `gems/invoice/` and `gems/receipt/`, give the release job one line for each, its tag prefix and its changelog, and tag each release with its prefix, such as `invoice/v0.1.0`:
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

## 3. Read what the release would be

Open the **Actions** tab and wait for the run of **CI** for your commit to pass. Before you open it: what version do you expect its summary to show, for a gem with no release yet and one entry under `### Added`?

Open the run, and choose the `release` job's summary:

```text
5be1d07 would release as v0.1.0: CHANGELOG.md lists 1 new entry under Unreleased, under Added.
```

A project's first release is `0.1.0`, whatever its entries. Check that your commit's short SHA is the one shown, and that the run published nothing: the repository's **Releases** page is still empty.

If the run failed instead, its failed job's log gives the reason. A failed `test` job is your tests; a failed `release` job gives what Cutter found, as [Why a run stops](reference/release.md#why-a-run-stops) lists. If the reason doesn't help, ask on the [forum](https://forum.setdef.com/c/cutter) with the run's log.

## 4. Release v0.1.0

Tag the commit the summary shows, with an annotated tag, and push the tag:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git fetch origin
git tag -a v0.1.0 -m "v0.1.0" 5be1d07
git push origin v0.1.0
```
<!-- SPDX-SnippetEnd -->

A second run of **CI** starts, for the tag. When its `test` and `package` jobs pass, its `release` job publishes the release. Check three things:

1. The **Releases** page has `Invoice 0.1.0`, with `invoice-0.1.0.gem` and `SHA256SUMS`, and the notes read `` `Invoice.total` adds up an invoice's lines. ``
2. Trunk has a new commit from `github-actions[bot]`, `chore: record v0.1.0 in the changelog`. Pull it: `CHANGELOG.md` now has a `## [0.1.0]` section with today's date, an empty `## [Unreleased]` above it, and `lib/invoice/version.rb` says `VERSION = "0.1.0"`.
3. A third run of **CI** started on trunk for that commit. Cutter starts it, since a commit pushed with the run's token starts no workflow by itself.

Download `invoice-0.1.0.gem` from the release, and check its version: `gem spec invoice-0.1.0.gem version` prints a line `version: 0.1.0`.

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
    uses: setdef/Cutter/.github/workflows/build-cop.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: read
      actions: read
    with:
      revert: false
```
<!-- SPDX-SnippetEnd -->

With `revert: false`, the build cop only reads your CI runs and your commits, so the job needs only `read`. Push the file to trunk. After the next CI run on trunk ends, a run of **Build cop** follows. Its summary says trunk is green and there is nothing to do. When trunk next goes red, the summary says what the build cop would do; once its reports match what you would have done, set `revert: true` and raise both permissions to `write`, since the build cop then pushes reverts and runs your jobs again: [Put a red trunk right](how-to/build-cop.md#let-it-revert).

## What's next

You now release by tagging a commit whose CI run passed. Next, [Release a version](how-to/release.md) covers each later release, and [How Cutter picks a version](explanation/versions.md) explains how your changelog entries become a version.
