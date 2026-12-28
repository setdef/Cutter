# Cutter's documentation

**New to Cutter?** [Getting started](getting-started.md) takes a practice project through two releases, step by step.

**Have a project to release?** [Set it up](how-to/cutter-init.md).

## How to

Use Cutter day to day:

- [Set up a project](how-to/cutter-init.md)
- [Upgrade from version 2](how-to/upgrade-from-2.md)
- [Release a version](how-to/release.md)
- [Stop a release](how-to/stop-a-release.md)
- [What to do when trunk is red](how-to/build-cop.md)
- [Release a fix for an older version](how-to/patch-release.md)
- [Fix a release that broke compatibility](how-to/fix-a-breaking-release.md)

Reach a milestone:

- [Release 1.0.0](how-to/release-1.0.md)
- [Let people try a major version first](how-to/release-major-version.md)

Fit Cutter to your project:

- [Publish files with your releases](how-to/publish-files.md)
- [Release several packages from one repository](how-to/release-packages.md)
- [Leave out work that a change doesn't need](how-to/leave-out-work.md), to save time and runner minutes
- [Keep the version number in your pages up to date](how-to/version-numbers-in-other-files.md)
- [Rename trunk or `stable`](how-to/rename-a-branch.md)
- [Get the command line](how-to/get-cutter.md)

Publish to more places than GitHub:

- [RubyGems.org](how-to/push-gems.md), [npm](how-to/publish-to-npm.md), and [PyPI](how-to/publish-to-pypi.md)
- [Homebrew](how-to/publish-to-homebrew.md), [Scoop](how-to/publish-to-scoop.md), and [WinGet](how-to/publish-to-winget.md)
- [See what Cutter would publish](how-to/preview-publishing.md), before you release

## Explanations

Why Cutter works the way it does, for when you have time to read:

- [Why Cutter releases the way it does](explanation/releases.md)
- [How Cutter picks a version](explanation/versions.md)
- [Why the build cop reverts](explanation/build-cop.md)
- [Tokens and permissions](explanation/security.md)

## Reference

[Every workflow, setting, and command](reference/README.md), for when you need to look something up.

## Getting help

Ask on the [Cutter forum](https://forum.setdef.com/c/cutter), or email `replies+cutter@forum.setdef.com`. For a problem with a run, say which project and which run it was, and include the run's log.

If a page here is wrong or unclear, say so there too. Report a vulnerability privately: [SECURITY.md](../SECURITY.md).
