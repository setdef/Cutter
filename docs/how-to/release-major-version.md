# Release the major version after pre-releases

In this guide, you release the major version that your pre-releases lead to, such as `2.0.0` after `v2.0.0-beta.3`. With [`breaking: pre-release`](../reference/release.md#breaking), Cutter releases each pre-release from trunk, and never releases the major version itself. You release it by pushing its tag, as you release 1.0.0.

You need a project with `breaking: pre-release` in `.config/cutter.yml` that has released at least one pre-release, and an account that may push tags to it. The examples use a gem, `invoice`, whose last release without a prerelease part is `v1.4.0`, and whose last pre-release is `v2.0.0-beta.3`. Its trunk is `main`: where a command has that name, use your trunk's.

## Raise the version files, then tag that commit

1. Make a commit on trunk that writes `2.0.0` into every file that states your project's version: the files your settings file lists under [`version-files`](../reference/release.md#version-files), or the ones Cutter finds when it lists none. For each pre-release, Cutter wrote its version into them in a version commit, in each file's spelling, such as `2.0.0.pre.beta.3` in `lib/invoice/version.rb` and in both of the gem's lines in `Gemfile.lock` ([Declarations](../reference/release.md#declarations)). Write `2.0.0` alike in every file, and leave none at the pre-release's version.
2. Tag that commit, and push the commit and the tag:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```zsh
   git tag -a v2.0.0 -m "v2.0.0"
   git push --atomic origin main v2.0.0
   ```
   <!-- SPDX-SnippetEnd -->

   The run for the tag builds your project as 2.0.0, since the version job outputs the tag's version, and its `release` job publishes the release. Its notes list every entry since `v1.4.0`, the pre-releases' entries included, since Cutter recorded none of the pre-releases. Cutter then records the release in your changelog and moves `stable` to it, as for any release from 1.0.0 on.

You can push the commit before the tag instead. The run for trunk at that commit releases no pre-release: its version files state `2.0.0`, higher than any pre-release of it, and Cutter never lowers a version ([A version higher than the preview](../reference/release.md#a-version-higher-than-the-preview)).

From then on, each passing run for trunk releases as before. The next breaking entry calls for 3.0.0, and so for `v3.0.0-beta.1`.

With [`tags-without-v`](../reference/release.md#tags-without-v), the tag is `2.0.0`. In a repository of several [packages](../reference/release.md#packages), it is the package's tag prefix and the version, such as `invoice/v2.0.0`, and you write `2.0.0` into that package's files alone.

## Tagging a pre-release's commit

Cutter released each pre-release from a commit whose run passed, so the last pre-release's commit looks like the one to tag as 2.0.0. It isn't: its version files state the pre-release's version, and a release's tagged tree has to state the tag's version.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
# Wrong: 4f2a9c1 is the commit of v2.0.0-beta.3, whose version files state 2.0.0.pre.beta.3.
git tag -a v2.0.0 -m "v2.0.0" 4f2a9c1
git push origin v2.0.0
```
<!-- SPDX-SnippetEnd -->

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
# Right: the tag goes on a new commit that writes 2.0.0 into every version file.
git tag -a v2.0.0 -m "v2.0.0"
git push --atomic origin main v2.0.0
```
<!-- SPDX-SnippetEnd -->

The run for the wrong tag stops before it publishes anything, with `the version files at 4f2a9c1 don't all state 2.0.0: lib/invoice/version.rb states 2.0.0.pre.beta.3; tag the next version on a commit whose version files state it`, and files the release's issue ([A run for a tag you push](../reference/release.md#a-run-for-a-tag-you-push)).

> [!WARNING]
> **A tag on a pre-release's commit uses 2.0.0 up, and the next pre-release is of 3.0.0.** Cutter counts a tag whose run stopped as the release before each commit after it, so 2.0.0 is taken. The breaking entries are still under `## [Unreleased]`, since Cutter recorded none of the pre-releases, so the next passing run for trunk with something new to release calls for 3.0.0, and releases `v3.0.0-beta.1`.

## What this guide doesn't cover

- Turning pre-releases on, and what each one is: [`breaking`](../reference/release.md#breaking).
- How Cutter numbers the pre-releases, and why they are no release of the major version: [Pre-releases toward a major version](../explanation/versions.md#pre-releases-toward-a-major-version).
- Releasing 1.0.0: [Release 1.0.0](release-1.0.md).
- Having Cutter publish elsewhere than on GitHub, 2.0.0 included: [Push your gem to RubyGems.org](push-gems.md), [Publish your packages to npm](publish-to-npm.md), [Publish your wheels to PyPI](publish-to-pypi.md), [Publish your program through Homebrew](publish-to-homebrew.md), [Publish your program through Scoop](publish-to-scoop.md), [Publish your app to WinGet](publish-to-winget.md). The pre-releases go to the package registries too, and not to Homebrew, Scoop, or WinGet.
