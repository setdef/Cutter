# Settings

`.config/cutter.yml`, at your repository's root, holds every setting of Cutter's. [`cutter init`](cli.md#cutter-init) writes it, and [`cutter lint`](cli.md#cutter-lint) checks it. A project whose trunk is called `trunk` can do without the file.

The settings are what Cutter can't find out about your project.

| Key | What it says | Default |
| - | - | - |
| [`trunk`](#trunk) | The name of your main branch | `trunk` |
| [`stable`](#stable) | The name of the branch at your highest release | `stable` |
| [`changelog`](#changelog) | Where your changelog is | `CHANGELOG.md` |
| [`packages`](#packages) | The packages that are released apart | One project |
| [`version-files`](version-files.md) | The files with your version number | The ones that Cutter finds |
| [`record-command`](#record-command) | A command of yours that updates other files for a release | None |
| [`breaking`](#breaking) | Whether betas come before a major version | `auto-release` |
| [`backports`](backports.md) | Which older versions take fixes | The newest ones, from 1.0 on |
| [`per-push-workflow`](#per-push-workflow) | The workflow with your fastest checks | None |
| [`winget`](winget.md#settings) | Your app and your account on WinGet | None |

A run reads the file at the commit it is for. A run for a release branch takes `trunk` and `stable` from your default branch, so renaming one doesn't mean changing every release branch.

## `trunk`

The branch that everyone commits to:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
```
<!-- SPDX-SnippetEnd -->

If GitHub has no branch of that name, Cutter releases nothing and files an issue.

## `stable`

The branch that Cutter keeps at your highest release from 1.0.0 on. Cutter moves it whatever is on it, so don't give the name of a branch that you use for something else.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
stable: production
```
<!-- SPDX-SnippetEnd -->

`trunk` and `stable` take any name that git takes, except:

- the other one's, or a name below it, such as `main/stable` beside `main`;
- a name that Cutter needs: `release` and `bisect`, those below `bisect/`, and those of release branches, such as `release/1.0`;
- a version's tag, such as `v1.0.0`.

## `changelog`

The path of your changelog, from the repository's root:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
changelog: docs/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

## `packages`

A list of the packages that are released apart from each other:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
packages:
  - prefix: invoice/
    changelog: gems/invoice/CHANGELOG.md
  - prefix: receipt/
    changelog: gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

| Key | What it is |
| - | - |
| `prefix` | What each of the package's tags starts with, before the `v`. It has letters, digits, `.`, `_`, `-`, and `@`, in parts between slashes, and at least one letter or digit. |
| `changelog` | The path of its changelog |
| `version-files` | Its [version files](version-files.md), if Cutter doesn't find them |
| `winget` | Its [identifier on WinGet](winget.md#settings) |

`changelog` has no effect beside `packages`. [Release several packages from one repository](../how-to/release-packages.md) shows the workflow that goes with it.

## `record-command`

A shell command that updates files of yours for a release, when Cutter can't do it by writing the version number. This one writes the date and the number into a man page:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
record-command: bin/man-page "$CUTTER_VERSION" > man/invoice.1
```
<!-- SPDX-SnippetEnd -->

[`prepare`](prepare.md) runs it with `bash`, at the root of a checkout of the branch, after it has written the version number and dated the changelog. Whatever the command changes goes into Cutter's commit, and your tests run on that. In a repository of several packages, it runs once for each package that is released.

| Variable | What it holds |
| - | - |
| `CUTTER_VERSION` | The version number, such as `0.4.0` |
| `CUTTER_PREVIOUS_VERSION` | The one before it, or empty for the first release |
| `CUTTER_CHANGELOG` | The changelog's path |
| `CUTTER_TAG_PREFIX` | The package's prefix, such as `invoice/`. Not set for one project. |

- **If it fails,** or changes a file in `.github/workflows/`, Cutter doesn't commit or release anything, and files an issue.
- **It runs before your tests,** so it may meet code that doesn't work.
- **It has no token of Cutter's,** and the first `ruby` on its `PATH` is the one that Cutter runs on.

Use [`version-files`](version-files.md) for a version number. Cutter writes those by itself, and `cutter lint` can check them.

## `breaking`

What a breaking change releases from 1.0.0 on:

| Value | The release |
| - | - |
| `auto-release` | The next major version, such as 2.0.0 |
| `pre-release` | A beta of it, such as 2.0.0-beta.1 |

[Let people try a major version first](../how-to/release-major-version.md) shows how to use it. Before 1.0.0, both do the same.

Taking the setting out ends the betas: Cutter then releases the major version.

## `per-push-workflow`

The file name of a second workflow, which tells the build cop sooner which commit broke trunk: [The per-push workflow](build-cop.md#the-per-push-workflow).

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
per-push-workflow: per-push.yml
```
<!-- SPDX-SnippetEnd -->

## What Cutter can't use

Every run fails, and says what is wrong and where, for a file that:

- isn't YAML, or is over 512 KiB;
- has a key that isn't a setting, or a value of the wrong kind;
- has an alias, or a value that Ruby's YAML reader makes an object of, such as a date without quotes.

Cutter reads YAML 1.1, in which `no`, `off`, and `1:30` aren't text. Put such values in quotes.

## In your editor

Cutter publishes a [JSON Schema](https://json-schema.org/) for the file. The first line that `cutter init` writes points editors at it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/v3.5.0/schema/cutter.schema.json
```
<!-- SPDX-SnippetEnd -->
