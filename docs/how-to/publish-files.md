# How to publish files with your releases

This guide shows you how to put files that your workflow builds, such as a gem, a wheel, or an archive of a program, on each GitHub release. If people install your project straight from its git tag, you don't need any: GitHub adds the source code to every release.

## Build Cutter's commit

Add a job that builds your project. Like every job of yours, it needs `prepare` and checks out its commit, whose files have the new version number already:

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
          bundler-cache: true
      - run: gem build invoice.gemspec
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: "*.gem"
          if-no-files-found: error
```
<!-- SPDX-SnippetEnd -->

Then have the `release` job wait for it, and give it the artifact's name:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [prepare, test, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v3.5.1
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

The job builds in every run, so a change that breaks the build turns trunk red as a broken test does, and the build cop reverts it. If the build takes long, leave it out for [a change that can't break it](leave-out-work.md#leave-out-a-build-by-the-same-plan). Cutter publishes the files only when the run releases something. It adds a file `SHA256SUMS` with their checksums, so don't put one of that name in the artifact.

## If your source doesn't state the version number

Some projects have no file with the version number, and write it into the package during the build. Take it from the `prepare` job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - run: bin/build
        env:
          VERSION: ${{ needs.prepare.outputs.version || '0.0.0' }}
```
<!-- SPDX-SnippetEnd -->

The output is empty in a run that releases nothing, so the example gives those builds a number of their own.

## Build for several platforms

Build on each platform's runner, and give each job's artifact its own name. A last job merges them into the one that `release` takes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  package:
    needs: prepare
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-24.04, macos-15, windows-2025]
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
          bundler-cache: true
      - run: bundle exec rake native gem
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release-${{ matrix.os }}
          path: pkg/*.gem
          if-no-files-found: error

  merge:
    needs: package
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/upload-artifact/merge@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          pattern: release-*

  release:
    needs: [prepare, test, package, merge]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v3.5.1
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

- **Give every file its own name,** such as one with the platform in it. Two files of one name overwrite each other in the merge.
- **Keep the `pattern`.** Without it, the merge takes every artifact of the run, Cutter's own among them, and the release publishes them all.

## Related

- To send the files to a package registry as well: [RubyGems.org](push-gems.md), [npm](publish-to-npm.md), [PyPI](publish-to-pypi.md), [Homebrew](publish-to-homebrew.md), [Scoop](publish-to-scoop.md), or [WinGet](publish-to-winget.md).
- To publish them anywhere else, write a job that needs `release`: [Use a release in a later job](../reference/release.md#use-a-release-in-a-later-job).
