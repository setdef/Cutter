# Version files

Cutter writes each new version number into the files of your project that state it, in the commit that it releases. A project that states its version number nowhere needs none of this.

## Files that Cutter finds

With no setting, Cutter finds these by their names, when they state your last release's number:

| File | Its lockfile |
| - | - |
| `version.rb` | Each `Gemfile.lock` that locks the gem by its path |
| A `.gemspec` with the number in it | The same |
| `package.json` | `package-lock.json` beside it |
| `Cargo.toml` | `Cargo.lock`, in its folder or the nearest one above |
| `pyproject.toml` | `uv.lock`, in its folder or the nearest one above |

- **A file that states another number stays as it is,** such as a test fixture, or a placeholder that your build fills in.
- **Before your first release,** Cutter has no number to look for. Write `0.1.0` into your version file yourself, or list it.
- **For a package,** Cutter looks below the folder of the package's changelog, and finds lockfiles anywhere.
- **Above 100 files of these names** in a project's folder, Cutter finds none. List yours.

`cutter lint --places` lists every line that Cutter will write to.

## Files that you list

`version-files` in [`.config/cutter.yml`](settings.md) replaces what Cutter finds:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - path: Gemfile.lock
    kind: Gemfile.lock
    name: invoice
  - path: README.md
    below: "## Install"
    before: 'tag: "v'
    after: '"'
  - paths: docs/**/*.md
    before: 'tag: "v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

With an empty list, `[]`, Cutter writes the version number nowhere.

| Key | What it is |
| - | - |
| `path` | One file, from the repository's root |
| `paths` | In place of `path`, a pattern for many. `*` stands for anything but a slash, and `**` for any folders. |
| `kind` | One of the kinds in the next table, whose line Cutter knows |
| `name` | For `Gemfile.lock`, `Cargo.lock`, and `uv.lock`: your package's name |
| `before`, `after` | In place of `kind`, the text right before and right after the number, on the same line |
| `below` | Optional: how the line starts that the number comes after, such as `## Install`. Cutter looks as far as the next line that starts with the same character. |

Every text is compared letter for letter. None is a regular expression.

| `kind` | The line it finds |
| - | - |
| `version.rb` | `VERSION = "0.4.0"` |
| `gemspec` | `.version = "0.4.0"` |
| `package.json` | `"version": "0.4.0"` |
| `package-lock.json` | The project's own two lines |
| `Cargo.toml` | `version = "0.4.0"`, below `[package]` |
| `Cargo.lock`, `uv.lock` | `version = "0.4.0"`, below your package's name |
| `pyproject.toml` | `version = "0.4.0"`, below `[project]` |
| `Gemfile.lock` | Your gem's lines under `PATH` and `CHECKSUMS` |

### One file, or many

| | `path` | `paths` |
| - | - | - |
| Where Cutter writes | The first line that matches | Every match in every file |
| Which numbers it changes | Whichever is there | Your last release's, and no other |

So an example of an old version, in a page about upgrading, stays as it is. The files that all your `paths` match may be 200 at most.

### Files that every package shares

Beside [`packages`](settings.md#packages), an entry covers every package. `{package}` in it stands for a package's prefix without the slash:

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

An entry for one package goes in that package's `version-files`.

## Pins between your packages

When one gem in your repository requires another at exactly its version, `Gemfile.lock` has that number again, as in `invoice (= 0.4.0)`. Cutter changes it too. It leaves a requirement such as `~> 0.4` alone.

## How a beta is spelled

Each tool writes a beta in its own way, and Cutter follows it:

| Files | 2.0.0-beta.1 is written |
| - | - |
| `version.rb`, gemspecs, `Gemfile.lock` | `2.0.0.pre.beta.1` |
| `pyproject.toml`, `uv.lock` | `2.0.0b1` |
| All others, and those you list with `before` and `after` | `2.0.0-beta.1` |

## What stops a release

- **A file or a line that you listed is gone,** or an entry matches nothing. Cutter files an issue. `cutter lint` finds these before you push.
- **A file states a higher number than the next release,** or one that isn't three numbers or a beta. Cutter never lowers a number. So write 1.0.0 only in the commit that you tag: [Release 1.0.0](../how-to/release-1.0.md).
- **A file is a symbolic link, or a workflow.** Cutter writes to neither.
