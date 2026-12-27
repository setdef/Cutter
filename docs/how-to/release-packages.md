# Release one package of several

In this guide, you set up a repository that holds several packages, each with its changelog, version file, and tags, so that each package releases apart from the others. The example is a repository of two Ruby gems, `invoice` in `gems/invoice/` and `receipt` in `gems/receipt/`. A release of `invoice` is a tag such as `invoice/v0.4.0`, and it says nothing of `receipt`. The repository's trunk is `main`: where a file has that name, use your trunk's.

You need a repository that already releases with Cutter, or the steps of [Getting started](../getting-started.md) in mind, and for each package:

- a changelog in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form, such as `gems/invoice/CHANGELOG.md`;
- a version file, such as `gems/invoice/lib/invoice/version.rb` with `VERSION = "0.3.2"`;
- a tag prefix that starts each of its tags, such as `invoice/`.

## List the packages

Each package is an entry of `packages` in `.config/cutter.yml`, which the cut and release jobs both read: its tag prefix, its changelog's path, and the files that state its version. Cutter writes each release's version into those files in a commit before the tag, so no command of yours does. `trunk` holds the name of the branch that Cutter releases them from:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
packages:
  - prefix: invoice/
    changelog: gems/invoice/CHANGELOG.md
    version-files:
      - path: gems/invoice/lib/invoice/version.rb
        kind: version.rb
  - prefix: receipt/
    changelog: gems/receipt/CHANGELOG.md
    version-files:
      - path: gems/receipt/lib/receipt/version.rb
        kind: version.rb
```
<!-- SPDX-SnippetEnd -->

### Keep packages that require one another in step

When one gem requires another at exactly its version, each new version of the second has to reach every line that pins it, or the two can't be installed together. Cutter writes the pins in a `Gemfile.lock` it keeps with no setting of yours: [Pins in a lockfile](../reference/release.md#pins-in-a-lockfile). For any other file that pins your packages, or shows their versions, add one entry of `version-files` beside `packages`, in which `{package}` stands for each package's tag prefix without its slash:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - paths: gems/*/needs.yml
    before: '{package}: "'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

Say `receipt`'s gemspec reads the gems it requires from `gems/receipt/needs.yml`, which holds `invoice: "0.4.0"`. The commit that writes `invoice`'s version 0.4.1 writes it there too. The entry covers a package you add later, or another pin, too. A pin that states another version than `invoice`'s last release stays as it is. [Entries every package shares](../reference/release.md#entries-every-package-shares) has every rule.

Cutter raises the pin, and not `receipt`'s version: `receipt` releases when its changelog lists a change, so add an entry there when its users should get the raised requirement.

## Write the CI workflow

Your CI workflow builds every gem in each run, each in a folder of the `release` artifact named by its tag prefix, so that a run for trunk releases each gem whose changelog lists something new, from that gem's folder:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: CI

on:
  push:
    branches: [main, "*/release/*"]
    tags: ["*/v*"]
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
    uses: setdef/Cutter/.github/workflows/cut.yml@v2.10.3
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
      # Each gem goes in the folder of its tag prefix, such as release/invoice/.
      - name: Build the gems
        run: |
          for gem in invoice receipt; do
            mkdir -p "release/$gem"
            (cd "gems/$gem" && gem build "$gem.gemspec" && mv "$gem"-*.gem "../../release/$gem/")
          done
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: release/

  release:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.10.3
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

The `cut` and `release` jobs pin Cutter at one release, as [Pinning Cutter](../reference/README.md#pinning-cutter) says, and don't take inputs for the packages, since they read the settings file. Four parts of these files differ from a repository of one project:

- **`tags: ["*/v*"]`:** GitHub runs CI for a tag whose prefix is one name and a slash, such as `invoice/v0.4.0`. In GitHub's filter, `*` matches no slash, so a prefix of another form needs another pattern, such as `invoice-v*` for `invoice-`, or `*/*/v*` for `gems/invoice/`. CI doesn't run for a tag that no pattern matches, so no release job starts for it, and nothing is released.
- **`"*/release/*"` in `branches`:** GitHub runs CI for a push to a package's release branch, such as `invoice/release/1.0`. In GitHub's filter, `*` matches no slash, so a prefix of another form needs another pattern, such as `"*/*/release/*"` for `gems/invoice/`. Cutter's release job runs for such a branch for that package alone: [`packages`](../reference/release.md#packages).
- **The build step** puts each gem in the artifact's folder of its tag prefix, `release/invoice/` for `invoice/`, so that Cutter can tell whose release each file is in. Each gem's version file states the version it releases as in the commit that the `cut` job gives, so the step builds every gem as it stands. Cutter publishes only those that the run releases. A build that takes long can leave out a package that has no version in the `versions` output: [Outputs](../reference/cut.md#outputs). Leave out the step then, and not the job.
- **`packages` in `.config/cutter.yml`** lists each package, with its version files. A tag that starts with no package's prefix, such as `v0.4.0`, stops the run.

### Call Cutter from one job

List every package in `.config/cutter.yml`, and call Cutter from one release job. A release job for each package, as workflows that still give the deprecated `packages` input write it, stops every release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  # Wrong: a run for invoice/v0.4.0 runs release-receipt too.
  release-invoice:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.10.3
    with:
      artifact: release
      packages: invoice/ gems/invoice/CHANGELOG.md
  release-receipt:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.10.3
    with:
      artifact: release
      packages: receipt/ gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

Cutter releases a tag only when every other job of its run passed. In a run for `invoice/v0.4.0`, `release-receipt` stops, since the tag starts with none of its prefixes, and `release-invoice` finds it running or failed. An `if:` that skips `release-receipt` doesn't help: Cutter counts a skipped job as failed, since nothing ran there.

## Release a package

A passing run for trunk releases each package whose changelog lists something new, with no tag pushed, from the files that run built for it:

1. Land a change on trunk with an entry under `## [Unreleased]` in `gems/invoice/CHANGELOG.md`, and another in `gems/receipt/CHANGELOG.md`. The `release` job's summary has a line for each package:

   ```text
   4f2a9c1 would release as invoice/v0.4.0: gems/invoice/CHANGELOG.md lists 2 new entries under Unreleased, one of them under Added and one under Changed.
   4f2a9c1 would release as receipt/v1.3.0: gems/receipt/CHANGELOG.md lists 1 new entry under Unreleased, under Added.
   ```

   When a version file states a lower version, the run releases nothing and writes the version of each package whose files state a lower one into them in one commit, `chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files`. The run of that commit has the lines above, and releases. [Version files](../reference/release.md#version-files) lists the rules.

2. Once every other job of the run passes, the `release` job tags the commit `invoice/v0.4.0` and `receipt/v1.3.0`, and publishes the GitHub release of each, titled `invoice 0.4.0` and `receipt 1.3.0`, with the notes from each package's changelog and the files of its folder of the artifact:

   ```text
   Published the release invoice/v0.4.0 of 4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
   Published the release receipt/v1.3.0 of 4f2a9c1e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
   ```

3. The record step pushes `chore: record invoice/v0.4.0 in the changelog` to trunk, which dates the release in `gems/invoice/CHANGELOG.md` alone, and then `chore: record receipt/v1.3.0 in the changelog`.

Each package releases apart from the others: a package that something holds back, such as a later commit with a tag of that package, doesn't hold back any other, and releases with the next commit whose run releases it. A package whose changelog lists nothing new is left out of the run. The release job's `releases` output says which packages the run released: [Several packages from one run](../reference/release.md#several-packages-from-one-run).

To choose each release yourself, set `release-without-tag: false` in `.config/cutter.yml`, and push a package's tag on a commit whose trunk run passed, such as `git tag -a invoice/v0.4.0 -m "invoice/v0.4.0" 4f2a9c1` and `git push origin invoice/v0.4.0`. Your CI workflow runs for the tag, and its `release` job releases `invoice` alone.

## Release a fix for an older version of a package

Cutter carries each fix of a package that releases from trunk onto the package's release branches that the backport policy keeps living, as it does for a repository of one project, below 1.0.0 too, with one policy for every package, each package's lines judged among that package's tags: [Release a fix for an older version](patch-release.md) has each step and the reasons for it. A package's release branch is named with its tag prefix and then `release/X.Y`, such as `invoice/release/1.0` for `invoice/` and `gems/invoice/release/1.0` for `gems/invoice/`. A tag of `invoice` on another package's branch, or on `release/1.0` with no prefix, stops the run.

In this example, `invoice` released 1.1.0 from trunk, and the backport policy keeps its 1.0 line living. You fix a bug on trunk, with a test and an entry under `### Fixed` in `gems/invoice/CHANGELOG.md`, and push it. Once CI passes, Cutter writes `1.1.1` into `invoice`'s version file in a version commit, `chore: write invoice/v1.1.1 into the version files`. The passing run of that commit publishes `invoice/v1.1.1`, and carries the fix onto `invoice/release/1.0`:

```text
Cut invoice/release/1.0 from invoice/v1.0.1 with 7c1e5ab carried onto it in 3d9e0f2, and started ci.yml there.
```

The branch's version file still states `1.0.1`, so the branch's CI run releases nothing. Once it passes, Cutter writes `1.0.2` into the file on the branch. A run for a package's release branch is of that package alone:

```text
3d9e0f2 would release as invoice/v1.0.2: gems/invoice/CHANGELOG.md lists 1 new entry under Unreleased, under Fixed.
the version files at 3d9e0f2 don't all state 1.0.2: gems/invoice/lib/invoice/version.rb states 1.0.1, so Cutter releases nothing from 3d9e0f2: it wrote invoice/v1.0.2 into them in 8a4b6c2 on invoice/release/1.0, and started ci.yml there
```

The CI run of the version commit releases `invoice/v1.0.2` once it passes, with no tag pushed:

```text
8a4b6c2 would release as invoice/v1.0.2: gems/invoice/CHANGELOG.md lists 1 new entry under Unreleased, under Fixed.
Published the release invoice/v1.0.2 of 8a4b6c2d1f0e9a8b7c6d5e4f3a2b1c0d9e8f7a6b.
```

The build cop's `branches` input guards `release/*` by default, which a package's branches don't match, since `*` matches no slash: add each package's, such as `main release/* invoice/release/* receipt/release/*`, so that it reverts a fix whose CI run fails there. Start the list with your trunk's name, since the build cop then guards only the branches in it. As for a project's release branch, GitHub can refuse the push that cuts the branch once trunk has changed a workflow file since the package's newest tag: [Workflow files that differ](../reference/release.md#workflow-files-that-differ).

The `release` job records `invoice/v1.0.2` twice: first on `invoice/release/1.0`, where it dates the release in `gems/invoice/CHANGELOG.md`, and then on trunk, where it adds the dated section to the same changelog.

A package's tag of any other version, such as `invoice/v1.1.0`, releases from trunk alone. `receipt` releases its fixes from `receipt/release/X.Y`, and those releases never touch `invoice`'s changelog.

## Keep each package's 1.0.0 a person's

The tag ruleset of [Release 1.0.0](release-1.0.md) targets exactly `v1.0.0`, which no package's tag matches. Add a target for each package's 1.0.0 tag to that ruleset, such as `invoice/v1.0.0` and `receipt/v1.0.0`. Every other tag of a package, before its 1.0.0 and after it, stays open to anyone who may push tags.

## What this guide doesn't cover

- **`stable`.** From 1.0.0 on, Cutter doesn't move `stable` for any package. A package's tag on a commit that is on neither trunk nor, for a patch, the package's release branch stops the run.
- **The outputs of a run for trunk.** With two or more packages, the release job's `commit`, `version`, and `tag` outputs are empty on a run for trunk, since one output can't hold each package's release, and `releases` holds each release the run published. On a tag run they hold the released package's: [Outputs](../reference/release.md#outputs).
- **The `title` and `changelog` settings.** With `packages` set, Cutter reads neither: each release is titled with its prefix without the slash, such as `invoice 0.4.0`, and each package's changelog is the one in its entry.

## Related

- Every rule of the setting: [`packages`](../reference/release.md#packages).
- Every key of a version file's declaration: [Version files](../reference/release.md#version-files).
- A release of a repository of one project: [Release a version](release.md).
