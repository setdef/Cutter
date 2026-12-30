# How to release several packages from one repository

This guide shows you how to have each package in a repository released by itself, with its own changelog, version number, and tags. The example has two gems, `invoice` in `gems/invoice/` and `receipt` in `gems/receipt/`. A release of the first has a tag such as `invoice/v0.4.0`, and says nothing about the second.

You need a repository that Cutter is set up for, or [Set up a project](cutter-init.md) at hand, and a `CHANGELOG.md` in each package's folder.

## List the packages

`cutter init` finds the changelogs, asks whether the packages are released apart, and writes this to `.config/cutter.yml`:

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
  - prefix: receipt/
    changelog: gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

`prefix` is what each of the package's tags starts with. Cutter finds each package's version files below its changelog's folder.

## Build every package in one workflow

Use one workflow, with one `prepare` job and one `release` job for all packages. Two things differ from a repository with one project. The first is the triggers:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
on:
  push:
    branches: [main, "*/release/**"]
    tags: ["*/v1.0.0"]
  workflow_dispatch:
```
<!-- SPDX-SnippetEnd -->

The second is the artifact. Put each package's files in a folder named by its prefix, so that Cutter can tell whose they are:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  package:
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
          if-no-files-found: error
```
<!-- SPDX-SnippetEnd -->

Build all of them in every run. A change to one package can break the build of another. Trunk then turns red at once, and the build cop reverts the commit. If you built a package only to release it, the break would show in a later run, and the build cop [couldn't tell which commit to revert](../explanation/build-cop.md#what-it-leaves-to-you).

Cutter publishes only the packages that have something new. It needs at least one file of each package that the run releases, or the job `release` fails and nothing goes out. It doesn't need any of the others.

So if your builds take long, you can leave out those that nothing since your last release can affect: [If you have several packages](leave-out-work.md#if-you-have-several-packages).

## Release

Land a change with an entry in the changelog of each package that it changes. When a push has entries for both, Cutter makes one commit for both, and tags it twice:

```text
Published the release invoice/v0.4.0 of 9c8b7a6e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
Published the release receipt/v1.3.0 of 9c8b7a6e0b7d3a5c8f6e2d1b9a0c7e5f3d2b1a09.
```

## Keep packages that need each other in step

If `receipt` requires `invoice` at exactly its version, that number has to change with each release of `invoice`. Cutter changes it in lockfiles by itself. For any other file, add one entry beside `packages`, with `{package}` in place of the package's name:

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

Cutter then changes the line `invoice: "0.4.0"` in every `needs.yml`. It doesn't release `receipt` for that. If `receipt`'s users can notice the new requirement, add an entry to `receipt`'s changelog in the commit that adds `invoice`'s, and Cutter releases both.

## What stays the same

- **Older versions:** each package has release branches of its own, such as `invoice/release/1.0`, and the [backport settings](patch-release.md) hold for all of them.
- **1.0.0:** you release each package's yourself, with a tag such as `invoice/v1.0.0`: [Release 1.0.0](release-1.0.md).

Cutter doesn't keep a branch `stable` in such a repository, since each package has a highest release of its own.
