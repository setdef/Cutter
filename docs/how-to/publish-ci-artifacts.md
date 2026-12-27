# Publish what your CI builds

Cutter publishes the files that your CI run built and uploaded, and nothing else. In this guide, you set up your CI workflow to build your project from a commit that states the version the run releases, and to upload the files a release publishes.

## Build the commit that Cutter cuts

Add a job that calls [the cut workflow](../reference/cut.md), pinned at the same release of Cutter as your `release` job, and have it need every job that tests. It makes a commit on the run's commit, with the version this run releases written into your [version files](../reference/release.md#version-files), and nothing else changed:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  cut:
    needs: test
    uses: setdef/Cutter/.github/workflows/cut.yml@v2.12.0
    permissions:
      contents: write
```
<!-- SPDX-SnippetEnd -->

The job that builds needs `cut`, runs when there is something to release, and checks out that commit:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  package:
    needs: cut
    if: needs.cut.outputs.commit != ''
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.cut.outputs.commit }}
          persist-credentials: false
      # ...install its tools and build it here...
```
<!-- SPDX-SnippetEnd -->

Build from the files as they are. A build that puts the version somewhere else too, such as in an archive's name, reads `needs.cut.outputs.version`. In a run for a tag you push, `commit` is the tagged commit and `version` the tag's, so the same job serves both.

> [!WARNING]
> Every job that builds release files needs the `ref`. One without it builds the run's commit, whose files state the version before, and Cutter publishes its files under the next version's name: it can't look inside them.

A change that breaks the build alone shows in the next run that releases. To hear of it sooner, build the project in a job of your tests as well.

## Write the version into your project

When no file of your tree states the version, since your build stamps it in, call the version workflow in place of the cut workflow. When your CI has to test each commit that gets a tag, set [`tag-tested-commits-only`](../reference/release.md#tag-tested-commits-only) instead, and keep the `cut` job. Add a job that calls [the version workflow](../reference/version.md), pinned at the same release of Cutter as your `release` job. Its `version` output is the version this run would release as: on a run for trunk, the version its summary shows, and on a run for a tag you push, the tag's version without its `v`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  version:
    uses: setdef/Cutter/.github/workflows/version.yml@v2.12.0
    permissions:
      contents: read
```
<!-- SPDX-SnippetEnd -->

The job that builds needs `version`, and, before the step that builds, writes the version into the file your build reads it from. For a gem whose version lives in `lib/invoice/version.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  package:
    needs: version
    runs-on: ubuntu-24.04
    steps:
      # ...check out your project and install its tools here...
      - if: needs.version.outputs.version != ''
        env:
          VERSION: ${{ needs.version.outputs.version }}
        run: sed -i "s/VERSION = \".*\"/VERSION = \"$VERSION\"/" lib/invoice/version.rb
```
<!-- SPDX-SnippetEnd -->

For a Node.js package, `npm version` writes it into `package.json`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - if: needs.version.outputs.version != ''
        env:
          VERSION: ${{ needs.version.outputs.version }}
        run: npm version --no-git-tag-version "$VERSION"
```
<!-- SPDX-SnippetEnd -->

The version goes in `env:`, so that nothing from the output is pasted into the script's text. Write it in the same job that builds and tests the files, so the files your tests checked carry the version. The change stays in the runner's checkout: nothing pushes it to a branch. To keep the version file on the branch in step with each release, list it under `version-files` in `.config/cutter.yml`, and Cutter writes the version into it in a commit before the tag, with no command of yours: [Keep the version files of a project installed from its tag in step](check-version-file.md). Cutter's `record-command`, which raised the version after the release, is deprecated: [Deprecated settings](../reference/release.md#deprecated-settings).

When `version` is empty, the run releases nothing, so leave the version as it is: those builds are tested and never published.

> [!WARNING]
> The release job releases a run's commit only when the version workflow outputs that release's version, and it can't look inside your files. A build job that ignores `version`, or a second build job that lacks the step, publishes files that carry another version under the release's name. Give every job that builds release files the step.

## Upload the files

Upload every file a release publishes, in one artifact, with [`actions/upload-artifact`](https://github.com/actions/upload-artifact), and give the `release` job that artifact's name:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - run: gem build invoice.gemspec
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: "*.gem"
```
<!-- SPDX-SnippetEnd -->

Cutter publishes each file under its file name and writes a `SHA256SUMS` file for them, so leave that file out of the artifact. Files from several jobs, such as one gem for each platform, go in one artifact: [Build for several platforms](#build-for-several-platforms) shows how.

## Build for several platforms

A project that releases one file for each platform, such as a native gem, builds on a runner of each platform. Each build job uploads its files under a distinct artifact name, since `actions/upload-artifact` fails when an artifact of that name exists already. A `merge` job then combines them into the one artifact that the `release` job takes as its `artifact` input. This example builds a native gem on Linux, macOS, and Windows runners:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  package:
    needs: cut
    if: needs.cut.outputs.commit != ''
    strategy:
      matrix:
        os: [ubuntu-24.04, macos-15, windows-2025]
    runs-on: ${{ matrix.os }}
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.cut.outputs.commit }}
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
    needs: [test, cut, package, merge]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.0
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

The `merge` action takes these inputs, as its [`action.yml`](https://github.com/actions/upload-artifact/blob/cf430e030ddbb5b0abf93d22962f4752f3646cd9/merge/action.yml) lists them:

| Input | What it does | In this example |
| - | - | - |
| `name` | The name of the merged artifact. The default is `merged-artifacts`. | `release`, the value of the `release` job's `artifact` input. |
| `pattern` | A glob that selects the artifacts to merge. The default, `*`, selects every artifact of the run. | `release-*`, which selects each platform's artifact and not the merged `release`. |
| `separate-directories` | With `true`, each artifact goes in a folder named for it. With `false`, the default, all go in one folder. | Left at `false`: each native gem's file name holds its platform, so no two files share a name. |
| `delete-merged` | With `true`, the artifacts that were merged are deleted. The default is `false`. | Left at `false`. |
| `retention-days`, `compression-level`, `include-hidden-files` | Retention, Zlib level, and whether hidden files are included, as for `actions/upload-artifact`. | Left at their defaults. |

Check these when you adapt the example:

- **Name every file apart.** With `separate-directories: false`, a file with the same path in two artifacts is overwritten, and with `true`, Cutter stops the release for two files with one name in different folders: [`artifact`](../reference/release.md#artifact). Put the platform in each file's name.
- **Keep the pattern to the per-platform artifacts.** The merge matches `pattern` against the names of every artifact the run has, so the default, `*`, takes in any artifact another job uploaded too, the `cutter-version` of Cutter's own job among them, and the release would publish its files. `release-*` takes in only the platforms' artifacts.
- **The per-platform artifacts stay by default.** They remain in the run, and count toward your storage until their retention ends. Cutter downloads only the artifact you give as `artifact`, so leaving them doesn't affect the release. Set `delete-merged: true` to delete them once merged.
- **Put `merge` in the `release` job's `needs:`.** A failed platform job then keeps `merge` from running, and `release` stops the release, since a job that GitHub skipped didn't pass ([step 4](../reference/release.md#what-a-run-does)).
- **Where it works.** The merge reads only artifacts that `actions/upload-artifact` v4 or later made in the same run, and it isn't supported on GitHub Enterprise Server: [its README](https://github.com/actions/upload-artifact/blob/cf430e030ddbb5b0abf93d22962f4752f3646cd9/merge/README.md).

## Make the release job wait for every job

Put every job that builds or tests in the `release` job's `needs:`, `cut` included. A job that needs `release` can't be one of them: GitHub creates it after `release` has ended. Cutter also checks that every other job of the run passed, so a job you leave out of `needs:` still stops the release when it fails, but `release` may then start before it ends and stop for that reason:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, cut, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v2.12.0
```
<!-- SPDX-SnippetEnd -->

## What this guide doesn't cover

- A project with no files to publish, such as a plugin that people install from its git tag, leaves the `artifact` input out of the `release` job, and its release has its notes and no files: [`artifact`](../reference/release.md#artifact). It needs no `cut` job when a job calls the version workflow, since the `release` job then writes the version: [Keep the version files of a project installed from its tag in step](check-version-file.md).
- Publishing to a package registry. For RubyGems.org, a job after `release` calls Cutter's RubyGems.org workflow, which pushes the gems of each release: [Push your gem to RubyGems.org](push-gems.md). For npm, a job after `release` calls Cutter's npm workflow, which publishes packages from another artifact: [Publish your packages to npm](publish-to-npm.md). For PyPI, a job after `release` has Cutter's PyPI action as its step, which uploads wheels: [Publish your wheels to PyPI](publish-to-pypi.md). For Homebrew, a job after `release` calls Cutter's Homebrew workflow, which puts each release in a formula: [Publish your program through Homebrew](publish-to-homebrew.md). For Scoop, a job after `release` calls Cutter's Scoop workflow, which puts each release in a manifest: [Publish your program through Scoop](publish-to-scoop.md). For WinGet, a job after `release` calls Cutter's WinGet workflow, which proposes each release to Microsoft: [Publish your app to WinGet](publish-to-winget.md). For any other registry, a job you write after `release` can publish the same files. It starts after a run for a tag that stopped and filed an issue too, so give it `if: needs.release.outputs.published == 'true'`, and read `needs.release.outputs.tag` ([Outputs](../reference/release.md#outputs)).
