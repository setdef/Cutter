# Reference

What each part of Cutter does, takes, and gives. The parts run in this order:

| Part | What it does |
| - | - |
| [Prepare](prepare.md) | The first job of your workflow. Makes the commit that a run will release. |
| [Release](release.md) | The last job. Tags that commit once every other job has passed, and publishes the release. |
| [Build cop](build-cop.md) | A workflow of its own. Takes back a commit that breaks trunk. |
| [RubyGems.org](rubygems.md), [npm](npm.md), [PyPI](pypi.md), [Homebrew](homebrew.md), [Scoop](scoop.md), [WinGet](winget.md) | Jobs after `release`, one for each place you publish to. |

They share these:

| Page | What it covers |
| - | - |
| [Settings](settings.md) | Every key of `.config/cutter.yml` |
| [Version files](version-files.md) | Where Cutter writes the version number |
| [Backports](backports.md) | Which older versions take fixes, and what Cutter does with each fix |
| [Issues](issues.md) | What Cutter files an issue for, and when it closes one |
| [A GitHub App](github-app.md) | The few pushes that GitHub refuses Cutter, and how to allow them |
| [The command line](cli.md) | `cutter init`, `cutter lint`, and `cutter connect` |

## Words

| Word | What it means here |
| - | - |
| Trunk | The branch that everyone commits to, whatever yours is called |
| Version | A release that people can install, such as 0.4.0 |
| Version number | The text in a file that says which version it is |
| Version file | A file of your project that has the version number, such as `version.rb` |
| Release branch | A branch for fixes to one older version, such as `release/1.0` |

## Where it runs

Cutter runs on GitHub Actions on github.com. Its jobs run on GitHub's `ubuntu-24.04` runners, and the WinGet job on `windows-2025`. Your jobs may run anywhere.

## Pinning Cutter

Each line that calls Cutter ends in a release's tag, such as `prepare.yml@v3.5.1`. Use the same release in all of them. The examples in these pages pin the release that the pages came with.

Every release of Cutter from v0.10.0 on is [immutable](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases): nobody can move its tag, so the code you run changes only when you change the line. Don't pin a branch.

To upgrade, read [the changelog](https://github.com/setdef/Cutter/blob/trunk/CHANGELOG.md), then change every pin. From version 2, follow [Upgrade from version 2](../how-to/upgrade-from-2.md). A breaking change to a workflow's inputs, outputs, or permissions, or to the settings, raises the first number.

## Let Cutter push to trunk

Cutter pushes as `github-actions[bot]`, to trunk and to your release branches. If a rule on one of them asks for a pull request, a passing check, or a signed commit, GitHub refuses the push.

- **In a ruleset,** add the GitHub Actions app to the **Bypass list**, with **Always allow**.
- **In a tag ruleset** that covers your version tags, add the same app, unless the ruleset covers `v1.0.0` alone.
- **In a branch protection rule,** you can add the app to those who may push, but GitHub still holds it to the other requirements. Use a ruleset instead.

## Permissions

Give each job that calls Cutter the permissions in its example, and no others. GitHub then ignores your repository's default for that job. A job that grants less than the example can't start.
