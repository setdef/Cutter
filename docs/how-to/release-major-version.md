# How to let people try a major version first

This guide shows you how to put out betas of your next major version, such as `2.0.0-beta.1`, before the version itself. Without this, Cutter releases 2.0.0 as soon as a breaking change passes its tests.

It is for projects from 1.0.0 on. The examples follow 1.4.0.

## Start the betas

Add this to `.config/cutter.yml`, and push it to trunk before the first breaking change, or with it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
breaking: pre-release
```
<!-- SPDX-SnippetEnd -->

Then work as before. The first breaking entry releases `v2.0.0-beta.1`, and each later change with an entry releases the next beta. GitHub marks each one as a pre-release, and package managers give it only to people who ask for it.

Your changelog keeps every entry under `## [Unreleased]`, so that 2.0.0's notes list everything that changed since 1.4.0.

While the betas go on, fixes still reach 1.4: [Release a fix for an older version](patch-release.md).

## Release the major version

When it's ready, take the line `breaking: pre-release` out, and push. Cutter releases 2.0.0 once the tests pass.

## Related

- How Cutter numbers the betas: [Betas of a major version](../explanation/versions.md#betas-of-a-major-version).
