# Release one package of several

In this guide, you set up a repository that holds several packages, each with its changelog, version file, and tags, so that each package releases apart from the others. The example is a repository of two Ruby gems, `invoice` in `gems/invoice/` and `receipt` in `gems/receipt/`. A release of `invoice` is a tag such as `invoice/v0.4.0`, and it says nothing of `receipt`.

You need a repository that already releases with Cutter, or the steps of [Getting started](../getting-started.md) in mind, and for each package:

- a changelog in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form, such as `gems/invoice/CHANGELOG.md`;
- a version file, such as `gems/invoice/lib/invoice/version.rb` with `VERSION = "0.3.2"`;
- a tag prefix that starts each of its tags, such as `invoice/`.

## Write the CI workflow

Each package is a line of the `packages` input of the version and release jobs: its tag prefix, then its changelog's path. CI runs for each package's tags, and on a tag run it builds the gem whose prefix the tag starts with, with the tag's version. Not in v0.1.7 or earlier: [setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54). A run for a package's release branch builds that gem with the version the branch would release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: CI

on:
  push:
    branches: [trunk, "*/release/*"]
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
  version:
    uses: setdef/Cutter/.github/workflows/version.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: read
    with:
      packages: |
        invoice/ gems/invoice/CHANGELOG.md
        receipt/ gems/receipt/CHANGELOG.md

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
      # When the run releases one gem, build it alone, with its version.
      - name: Build the gems
        env:
          TAG: ${{ needs.version.outputs.tag }}
        run: |
          gems="invoice receipt"
          if [ -n "$TAG" ]; then
            gems="${TAG%%/*}"
            sed -i "s/VERSION = \".*\"/VERSION = \"${TAG#*/v}\"/" "gems/$gems/lib/$gems/version.rb"
          fi
          for gem in $gems; do
            (cd "gems/$gem" && gem build "$gem.gemspec")
          done
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: gems/*/*.gem

  release:
    needs: [version, test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
      packages: |
        invoice/ gems/invoice/CHANGELOG.md
        receipt/ gems/receipt/CHANGELOG.md
      record-command: |
        gem="${CUTTER_TAG_PREFIX%/}"
        sed -i "s/VERSION = \".*\"/VERSION = \"$CUTTER_VERSION\"/" "gems/$gem/lib/$gem/version.rb"
```
<!-- SPDX-SnippetEnd -->

The `version` and `release` jobs pin Cutter at one commit, as [Pinning Cutter](../reference/README.md#pinning-cutter) says, and take the same `packages` input. Five parts of this file differ from a repository of one project:

- **`tags: ["*/v*"]`** runs CI for a tag whose prefix is one name and a slash, such as `invoice/v0.4.0`. In GitHub's filter, `*` matches no slash, so a prefix of another form needs another pattern, such as `invoice-v*` for `invoice-`, or `*/*/v*` for `gems/invoice/`. CI doesn't run for a tag that no pattern matches, so no release job starts for it, and nothing is released.
- **`"*/release/*"` in `branches`:** It runs CI for a push to a package's release branch, such as `invoice/release/1.0`. In GitHub's filter, `*` matches no slash, so a prefix of another form needs another pattern, such as `"*/*/release/*"` for `gems/invoice/`. Cutter's release job runs for such a branch for that package alone: [`packages`](../reference/release.md#packages).
- **The build step** reads the gem from the version job's `tag` output, which holds one package's tag on a run for that tag or for that package's release branch: `${TAG%%/*}` is `invoice` for `invoice/v0.4.0`, and `${TAG#*/v}` is `0.4.0`. On a run for trunk the output is empty, since one output can't hold each package's release, and the step builds every gem, so each one is tested.
- **`packages`** gives Cutter each package. A tag that starts with no package's prefix, such as `v0.4.0`, stops the run.
- **`record-command`** runs after each release with `CUTTER_TAG_PREFIX` set to the released package's prefix, so one command raises the version file of whichever gem was released. `CUTTER_CHANGELOG` holds that package's changelog path too, if your packages' folders don't follow from their prefixes.

### Call Cutter from one job

Name every package in the one release job. A release job for each package stops every release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  # Wrong: a run for invoice/v0.4.0 runs release-receipt too.
  release-invoice:
    needs: [version, test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    with:
      artifact: release
      packages: invoice/ gems/invoice/CHANGELOG.md
  release-receipt:
    needs: [version, test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    with:
      artifact: release
      packages: receipt/ gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

Cutter releases a tag only when every other job of its run passed. In a run for `invoice/v0.4.0`, `release-receipt` stops, since the tag starts with none of its prefixes, and `release-invoice` finds it running or failed. An `if:` that skips `release-receipt` doesn't help: Cutter counts a skipped job as failed, since nothing ran there.

## Release a package

Not in v0.1.7 or earlier: [setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54). A run for trunk releases no package of several, since one run's outputs and record step hold one release, and says so in a notice. You release a package from trunk by pushing its tag:

1. On your repository's **Actions** tab, open the newest run of **CI** on `trunk` that passed. Its `release` job's summary has a line for each package:

   ```text
   4f2a9c1 would release as invoice/v0.4.0: gems/invoice/CHANGELOG.md lists 2 new entries under Unreleased, one of them under Added and one under Changed.
   4f2a9c1 would release as receipt/v1.3.0: gems/receipt/CHANGELOG.md lists 1 new entry under Unreleased, under Added.
   ```

2. Tag the commit for the package you release, with an annotated tag, and push the tag:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```zsh
   git fetch origin
   git tag -a invoice/v0.4.0 -m "invoice/v0.4.0" 4f2a9c1
   git push origin invoice/v0.4.0
   ```
   <!-- SPDX-SnippetEnd -->

3. CI runs for the tag. When its other jobs pass, the `release` job publishes the GitHub release `invoice/v0.4.0`, titled `invoice 0.4.0`, with the notes from `gems/invoice/CHANGELOG.md`. Then it pushes `chore: record invoice/v0.4.0 in the changelog` to trunk, which dates the release in `gems/invoice/CHANGELOG.md` alone and raises `VERSION` in `gems/invoice/lib/invoice/version.rb`.

`receipt` releases the same way, from its line of the summary, whenever you choose: before `invoice`, after it, or not at all.

## Release a fix for an older version of a package

From 1.0.0 on, a package releases a fix for an older version from a release branch named for the package, as a repository of one project does: [Release a fix for an older version](patch-release.md) gives the reasons for each step. The branch's name is the package's tag prefix and then `release/X.Y`, such as `invoice/release/1.0` for `invoice/` and `gems/invoice/release/1.0` for `gems/invoice/`. A tag of `invoice` on another package's branch, or on `release/1.0` with no prefix, stops the run.

In this example, `invoice` is at 1.0.0 and trunk is working toward 1.2. You fix the bug on trunk first, with a test and an entry under `### Fixed` in `gems/invoice/CHANGELOG.md`, and wait for trunk's CI run for that commit to pass. Then, when 1.0 first needs a fix, cut the branch at the 1.0 release's tag and cherry-pick the fix:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git fetch origin --tags
git switch -c invoice/release/1.0 invoice/v1.0.0
git cherry-pick -x 7c1e5ab
git push origin invoice/release/1.0
```
<!-- SPDX-SnippetEnd -->

Not in v0.1.7 or earlier: [setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54). The branch's CI run for the cherry-picked commit releases `invoice/v1.0.1` once it passes, with no tag pushed, since a run for a package's release branch is of that package alone. The `release` job's summary has the package's line, and the release:

```text
3d9e0f2 would release as invoice/v1.0.1: gems/invoice/CHANGELOG.md lists 1 new entry under Unreleased, under Fixed.
Published the release invoice/v1.0.1 of 3d9e0f2a4c6e8b0d1f3a5c7e9b1d3f5a7c9e1b3d.
```

As on a project's release branch, GitHub refuses the run's token a tag at a commit whose workflow files differ from trunk's, so that run needs a [GitHub App](../reference/release.md#a-github-app) once trunk has changed a workflow file: [Release a fix for an older version](patch-release.md#release-it). Without one, tag that commit with the patch version, and push the tag:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git tag -a invoice/v1.0.1 -m "invoice/v1.0.1" 3d9e0f2
git push origin invoice/v1.0.1
```
<!-- SPDX-SnippetEnd -->

Either way, the `release` job publishes the GitHub release `invoice/v1.0.1` from the branch, and records it twice: first on `invoice/release/1.0`, where it dates the release in `gems/invoice/CHANGELOG.md` and runs your `record-command`, and then on trunk, where it adds the dated section to the same changelog and runs no command. The fix's entry stays under trunk's `## [Unreleased]`, so the next release of `invoice` from trunk brings the fix to everyone on other versions.

A package's tag of any other version, such as `invoice/v1.1.0`, releases from trunk alone. `receipt` releases its fixes from `receipt/release/X.Y`, and those releases never touch `invoice`'s changelog.

## Keep each package's 1.0.0 a person's

The tag ruleset of [Release 1.0.0](release-1.0.md) targets exactly `v1.0.0`, which no package's tag matches. Add a target for each package's 1.0.0 tag to that ruleset, such as `invoice/v1.0.0` and `receipt/v1.0.0`. Every other tag of a package, before its 1.0.0 and after it, stays open to anyone who may push tags.

## What this guide doesn't cover

- **`stable`.** From 1.0.0 on, Cutter moves `stable` for no package. A package's tag on a commit that is on neither trunk nor, for a patch from 1.0.0 on, the package's release branch stops the run.
- **The outputs of a run for trunk.** With two or more packages, the release job's `commit`, `version`, and `tag` outputs are empty on a run for trunk, since one output can't hold each package's release. On a tag run they hold the released package's: [Outputs](../reference/release.md#outputs).
- **The `title` and `changelog` inputs.** With `packages` set, Cutter reads neither: each release is titled with its prefix without the slash, such as `invoice 0.4.0`, and each package's changelog is the one its line gives.

## Related

- Every rule of the input: [`packages`](../reference/release.md#packages).
- A release of a repository of one project: [Release a version](release.md).
