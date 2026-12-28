# How to set up a project

This guide shows you how to have Cutter release a project you already have. When you're done, a change you push with a line in the changelog is released once its tests pass, and a change that breaks trunk is taken back.

If you've never used Cutter, do [Getting started](../getting-started.md) first. It takes a practice project through two releases. If your project runs on Cutter 2, [upgrade it](upgrade-from-2.md) instead.

You need:

- a repository on GitHub, and the right to push to its main branch;
- a GitHub Actions workflow that tests every push to that branch;
- `cutter`, Cutter's command line: [Get the command line](get-cutter.md).

The examples are of a Ruby gem, `invoice`, whose main branch is `main`.

## Start with a changelog

Cutter works out what to release from `CHANGELOG.md`, in the form that [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) describes. If you have none, create it with an empty section:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Changelog

## [Unreleased]
```
<!-- SPDX-SnippetEnd -->

If you have one, check two things:

- It has the heading `## [Unreleased]`, with your unreleased changes under it.
- Your newest release has a heading of its own, such as `## [0.3.2] - 2026-11-02`, and a tag, such as `v0.3.2`. Cutter counts on from your highest tag. Without a tag, your first release is 0.1.0.

## Write Cutter's files

In your project's folder, run:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init
```
<!-- SPDX-SnippetEnd -->

```text
Wrote .config/cutter.yml.
Wrote .github/workflows/build-cop.yml.

Add these jobs to .github/workflows/test.yml, which runs your tests:

  prepare:
    uses: setdef/Cutter/.github/workflows/prepare.yml@v3.0.0
    permissions:
      contents: write
      actions: read
      issues: write

  release:
    needs: [prepare, test]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v3.0.0
    permissions:
      contents: write
      actions: write
      issues: write

Next, give each of your jobs there needs: prepare, and its checkout step ref: ${{ needs.prepare.outputs.commit }}. Then run cutter lint.
```

`.config/cutter.yml` has the name of your main branch, which Cutter calls trunk. `build-cop.yml` is the workflow that takes back a change that breaks trunk. You don't have to change either.

If your repository has several packages that are released apart, `cutter init` asks about them: [Release several packages from one repository](release-packages.md).

## Add the jobs to your workflow

Open the workflow that runs your tests. `cutter init` shows two jobs, `prepare` and `release`, with your own listed under `needs:`. Your jobs go between them:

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
    uses: setdef/Cutter/.github/workflows/prepare.yml@v3.0.0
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
    uses: setdef/Cutter/.github/workflows/release.yml@v3.0.0
    permissions:
      contents: write
      actions: write
      issues: write
```
<!-- SPDX-SnippetEnd -->

1. Under `on:`, use the triggers from the example, with your trunk's name in place of `main`. Your workflow may have others too, such as `pull_request`.
2. In each of your jobs, add `needs: prepare`, and give the checkout step the line `ref: ${{ needs.prepare.outputs.commit }}`.
3. If one of your jobs has an `if:` that is false for some pushes, put the condition on the job's steps instead, or move the job to another workflow. Cutter releases nothing from a run in which GitHub skipped a job: [Leave out work that a change doesn't need](leave-out-work.md).
4. When you add a job later, list it under the `needs:` of `release` too. `cutter lint` finds one that you forgot.

> [!WARNING]
> **Every checkout step needs the `ref` line.** Cutter writes the version number in a commit of its own. A job without the line tests or builds the commit before it, and nothing fails to tell you so. `cutter lint` finds such a job.

To put files on each release, such as a gem or an archive, follow [Publish files with your releases](publish-files.md).

## Let Cutter push

Cutter pushes to trunk as `github-actions[bot]`. If a rule on your trunk asks for pull requests or passing checks before a push, let Cutter past it: [Let Cutter push to trunk](../reference/README.md#let-cutter-push-to-trunk).

## Check, and push

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint
```
<!-- SPDX-SnippetEnd -->

```text
No problems in .config/cutter.yml, CHANGELOG.md, .github/workflows/test.yml.
```

Commit the files, and push them to trunk. If your changelog lists something under `## [Unreleased]`, that push is your first release with Cutter: [Release a version](release.md) shows how to follow it.

GitHub runs the build cop only from your default branch, so make sure that trunk is the default, under **Settings**, **Default branch**. A change to `build-cop.yml` then takes effect when you push it. From 1.0.0 on, `stable` may take trunk's place: [Choose your default branch](release-1.0.md#choose-your-default-branch).

## Related

- What Cutter does with the version number in your files, and in which files it finds one: [Version files](../reference/version-files.md).
- To have releases go to a package registry too: [RubyGems.org](push-gems.md), [npm](publish-to-npm.md), [PyPI](publish-to-pypi.md), [Homebrew](publish-to-homebrew.md), [Scoop](publish-to-scoop.md), or [WinGet](publish-to-winget.md).
- Every setting: [Settings](../reference/settings.md).
