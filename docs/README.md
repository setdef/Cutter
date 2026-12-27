# Cutter's documentation

These pages are for maintainers who call Cutter's workflows from their repositories. Each kind of page does one job:

| Kind | For | Pages |
| - | - | - |
| Tutorial | Your first release with Cutter, step by step | [Getting started](getting-started.md) |
| How-to guides | One task each, once Cutter is set up | [Release a version](how-to/release.md), [Stop a release](how-to/stop-a-release.md), [Publish what your CI builds](how-to/publish-ci-artifacts.md), [Put a red trunk right](how-to/build-cop.md), [Release 1.0.0](how-to/release-1.0.md), [Release the major version after pre-releases](how-to/release-major-version.md), [Release a fix for an older version](how-to/patch-release.md), [Fix a release that broke compatibility](how-to/fix-a-breaking-release.md), [Keep the version files of a project installed from its tag in step](how-to/check-version-file.md), [Release one package of several](how-to/release-packages.md), [Push your gem to RubyGems.org](how-to/push-gems.md), [Publish your packages to npm](how-to/publish-to-npm.md), [Publish your wheels to PyPI](how-to/publish-to-pypi.md), [Publish your program through Homebrew](how-to/publish-to-homebrew.md), [Publish your program through Scoop](how-to/publish-to-scoop.md), [Publish your app to WinGet](how-to/publish-to-winget.md), [Rename trunk or `stable`](how-to/rename-a-branch.md), [Get the command line](how-to/get-cutter.md), [Set up a project with `cutter init`](how-to/cutter-init.md) |
| Reference | Every input, output, permission, and reason a run stops, and every command and option of the command line | [Reference](reference/README.md): [the release workflow](reference/release.md), [the cut workflow](reference/cut.md), [the version workflow](reference/version.md), [the proven-commit workflow](reference/proven.md), [the build cop](reference/build-cop.md), [the RubyGems.org workflow](reference/rubygems.md), [the npm workflow](reference/npm.md), [the PyPI action](reference/pypi.md), [the Homebrew workflow](reference/homebrew.md), [the Scoop workflow](reference/scoop.md), [the WinGet workflow](reference/winget.md), and [the command line](reference/cli.md) |
| Explanations | Why Cutter works the way it does | [How Cutter picks a version](explanation/versions.md), [Why a release is a tag on a proven commit](explanation/releases.md), [Why the build cop reverts](explanation/build-cop.md), [Tokens and permissions](explanation/security.md) |

**New to Cutter?** Start with [Getting started](getting-started.md). It takes a Ruby gem from no release workflow to its first release, and the steps carry over to other kinds of project.

**Already releasing with another tool?** Read [Why a release is a tag on a proven commit](explanation/releases.md) first: Cutter takes each version from your changelog and your tags, and commits it to any files that state it, so moving to it changes where your version number lives.

## Getting help

Ask on the [Cutter forum](https://forum.setdef.com/c/cutter), or email `replies+cutter@forum.setdef.com`. For a problem with a run, include the workflow that went wrong, the tag or commit it ran on, and the run's log.

When a page here is wrong or unclear, say so on the forum, with the page and what you expected it to say. Report a vulnerability privately instead: [SECURITY.md](../SECURITY.md).
