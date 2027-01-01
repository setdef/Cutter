# The command line

`cutter` is Cutter's command line. It has three commands for a project: `cutter init` sets it up, `cutter lint` checks it, and `cutter connect` has it publish to a package registry or a package manager. Cutter's workflows don't need it. [Get the command line](../how-to/get-cutter.md) shows how to install it.

`cutter` reads your repository's files on disk, and asks git for its files, tags, and branches. Only `cutter connect` uses the network, and only it needs `gh`.

This page describes the `cutter` that these pages came with. `cutter --version` shows yours, and `cutter --help` its help.

## Usage

```text
cutter COMMAND [OPTION...]
```

| Command | What it does |
| - | - |
| [`cutter init`](#cutter-init) | Writes Cutter's files for a project, and shows the jobs to add |
| [`cutter lint`](#cutter-lint) | Checks the settings, the changelog, the version files, and your workflow |
| [`cutter connect CHANNEL`](#cutter-connect) | Sets up a package registry or a package manager |
| [`cutter help [COMMAND]`](#cutter-help) | Shows help |

Options go before or after the command. Write each one in full: `cutter` doesn't take abbreviations, and stops at an option that the command doesn't have.

## Options

| Option | What it does |
| - | - |
| `-C DIR`, `--directory DIR` | Runs as if `cutter` started in DIR |
| `--format FORMAT` | Writes the answer as `text`, the default, or `json`, and for `cutter lint` also as `github` |
| `--json` | The same as `--format json` |
| `-q`, `--quiet` | Leaves out the line that sums up the answer |
| `--no-color` | Writes without color |
| `-h`, `--help` | Shows help, and does nothing else |
| `--version` | Shows the version, and does nothing else |
| `--debug` | Shows each git command that `cutter` runs, and the trace of an unexpected error |

## `cutter init`

```text
cutter init [OPTION...]
```

Sets a project up, as [Set up a project](../how-to/cutter-init.md) shows. It writes two files:

- `.config/cutter.yml`, with the name of your trunk if it isn't `trunk`, and your packages if there are several;
- `.github/workflows/build-cop.yml`, the [build cop](build-cop.md).

Then it shows the `prepare` and `release` jobs, for you to add to the workflow that runs your tests. When one of the two is there already, it leaves that one alone and says so.

| Option | What it does |
| - | - |
| `-n`, `--dry-run` | Shows what it would write, and writes nothing |
| `--workflow FILE` | Says which workflow runs your tests, such as `test.yml` |
| `--changelog PATH` | Says that the repository has one project, with this changelog |
| `--package PREFIX=CHANGELOG` | Says that the repository has several packages, and gives one of them. Repeat it for each. |
| `--no-input` | Asks nothing. When it needs an answer, it stops and says which option gives it. |

`cutter init` finds most of this out:

- **Your trunk** is the default branch of `origin`, unless a branch is called `trunk`.
- **Your workflow** is the one that runs on pushes to trunk. When there are several, `cutter init` asks. When there is none, it writes the build cop for `release.yml`.
- **Your packages:** with one `CHANGELOG.md`, there is one project. With several, or with tags such as `invoice/v0.1.0`, it asks:

  ```text
  Does it release
    1  one project, with CHANGELOG.md
    2  packages apart: invoice/ with gems/invoice/CHANGELOG.md, receipt/ with gems/receipt/CHANGELOG.md
  Answer 1 or 2:
  ```

The jobs are pinned at the release that your `cutter` came from.

### Example

Set up a repository of two gems, and ask nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init --package invoice/=gems/invoice/CHANGELOG.md --package receipt/=gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

## `cutter lint`

```text
cutter lint [FILE...] [OPTION...]
```

Checks your project by the rules that Cutter's workflows apply, before you push. It exits with 1 when it finds a problem.

| It checks | For |
| - | - |
| `.config/cutter.yml`, or each FILE | Everything that would [stop a run](settings.md#what-cutter-cant-use) |
| Each changelog | A missing `## [Unreleased]`, and headings below it that Cutter doesn't know |
| The [version files](version-files.md) you listed | A file or a line that is gone, or a number that Cutter can't read |
| Each gem's `Gemfile.lock` | One that your `version-files` leaves out, which would break a frozen install |
| Your workflow | In a job before `release`, a checkout step without [`ref: ${{ needs.prepare.outputs.commit }}`](prepare.md#calling-it), or a job that has it without `needs: prepare` |
| | A job that `release` doesn't wait for |
| Every workflow | Pins of Cutter that differ |

| Option | What it does |
| - | - |
| `--places` | Also lists each line where Cutter will write the next version number |
| `--config FILE` | Reads the settings from FILE, or from standard input for `-` |

Each problem has its place, so that an editor can jump to it:

```text
CHANGELOG.md:10:1: has ### Improved under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, ### Removed, ### Fixed, ### Security
.github/workflows/release.yml:31:9: the job test checks out the commit you push, not Cutter's: add ref: ${{ needs.prepare.outputs.commit }} under with:
2 problems in 2 files.
```

`cutter lint` learns your last release from your clone's tags. In a clone without them, as `actions/checkout` makes, run `git fetch --tags --unshallow` first.

### Examples

See where Cutter will write the next version number:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint --places
```
<!-- SPDX-SnippetEnd -->

```text
lib/invoice/version.rb:2:14: 0.4.0
Gemfile.lock:4:14: 0.4.0
No problems in .config/cutter.yml, CHANGELOG.md, .github/workflows/release.yml.
```

Show each problem on the run's page, in a step of a workflow that has `cutter`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - run: cutter lint --format github
```
<!-- SPDX-SnippetEnd -->

Read the problems in a script:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint --json | jq -r '.problems[] | .file + ": " + .message'
```
<!-- SPDX-SnippetEnd -->

## `cutter connect`

```text
cutter connect CHANNEL [PACKAGE...] [OPTION...]
```

Sets up a package registry or a package manager to take your releases. CHANNEL is `rubygems`, `npm`, `pypi`, `homebrew`, `scoop`, or `winget`. You run it once for a project, and again after you add a package or rename your workflow.

Add the channel's job to your workflow first, since the command reads the job for what it needs. Then:

1. It shows its plan. With `-n` or `--dry-run`, it stops there.
2. It asks you for what the channel needs, such as a password.
3. It sets up one package after another, and says how each went. One that fails doesn't stop the others.

Run it again after a problem: it does only what is missing. It asks in the terminal, so it doesn't run in GitHub Actions. However it ends, it keeps none of your passwords or logins.

It reads GitHub and acts there through [`gh`](https://cli.github.com), as the account that you're logged in with, or the one whose token is in `GH_TOKEN`. `cutter` never sees the token. That account has to be allowed to change your project's settings.

When `gh` has no login, `cutter` says so, and reads GitHub without one. That is enough for the plan of `--dry-run` for Homebrew, Scoop, and WinGet. GitHub allows 60 such requests an hour from one address, and then answers 403.

**The environment.** For each channel but Homebrew and Scoop, it makes the environment that the job names, such as `rubygems`, and allows only your trunk, your release branches, and your version tags in it. Without that, anybody who can push a branch could publish from it, so the command stops for a job that names none. An environment with rules of yours stays as it is.

### RubyGems.org

```text
cutter connect rubygems will, for acme/invoice and its workflow release.yml:
  environment rubygems  make it, for runs of main, release/*, v* alone
  invoice               create it with invoice-0.1.0.gem, and have RubyGems.org trust Cutter's rubygems.yml in this repository
```

It takes the gems of your newest GitHub release, pushes each one that RubyGems.org lacks, and has RubyGems.org trust the job. You can yank a push, but not undo it, so read the plan first.

It downloads the gems first, and then asks for your RubyGems.org login and second factor, since RubyGems.org gives a key for nothing else. The key works for 10 minutes.

When the command reaches [RubyGems.org's limit on pushes](rubygems.md#rubygemsorgs-limit-on-pushes), it pushes nothing more, says which files wait, and exits with 1. It has RubyGems.org trust the job for a gem only once all of the gem's files are there, so run it again after an hour or more, until every gem is set up.

For a private repository, add the publisher [by hand](rubygems.md#trusted-publisher).

### npm

```text
cutter connect npm will, for acme/invoice and its workflow release.yml:
  environment npm  make it, for runs of main, release/*, v* alone
  @acme/invoice    publish 0.4.0, and have npm trust release.yml to publish the next ones
```

npm trusts a workflow only for a package that it has. So for a new package, the command publishes your newest release itself, with the `.tgz` file that the release's run built. That one has no provenance statement, since it comes from your computer. Every later one comes from your workflow.

Before each upload, the command shows the package's size. npm sends a third more bytes than that, and gets 60 seconds and the time that those bytes take at 20 kB a second: about 68 minutes for a package of 60 MB. It tries an upload that ran out of time once more, and then the command says that npm failed.

npm forgets a workflow that publishes nothing for 2 days. If that happens, run the command again. It leaves alone a package that your workflow has published before.

It takes the packages that the run of your newest release built, from the artifact that the job names. GitHub keeps an artifact for 90 days unless you say otherwise. To set up only some of the packages, name them. It needs npm 11.15.0 or later, and asks you to confirm in your browser. Before your first release, there is nothing to publish, so it stops and says to come back.

### PyPI

```text
cutter connect pypi will, for acme/invoice and its workflow release.yml:
  environment pypi  make it, for runs of main, release/*, v* alone
  invoice           wait while you open your account's page on PyPI, paste 5 values, and click Add
```

PyPI adds a trusted publisher only on its website, so you do that step, and `cutter` gives you the page and each value. It asks for no password. It can't see what PyPI has, so it takes your word.

It takes the project's name from `pyproject.toml`, or from the wheels in `dist/`. You can also name it. PyPI takes one new project at a time for a workflow: release the first, and run the command again for the next.

### Homebrew

```text
cutter connect homebrew will, for acme/invoice and its workflow release.yml:
  acme/homebrew-tap   make the public repository
  Formula/invoice.rb  write it for 0.4.0
```

It makes the tap if there is none, and writes your first formula, if your newest release has the archives for one. It asks before it does either. At the end, it shows you the page on which you install [your GitHub App](github-app.md) on the tap. It can't tell whether the App is there already.

### Scoop

```text
cutter connect scoop will, for acme/invoice and its workflow release.yml:
  acme/scoop-bucket    make the public repository
  bucket/invoice.json  write it for 0.4.0
```

The same as for Homebrew, with a bucket and a manifest.

### WinGet

```text
cutter connect winget will, for acme/invoice and its workflow release.yml:
  environment winget    make it, for runs of main, release/*, v* alone
  acme-bot/winget-pkgs  fork microsoft/winget-pkgs there, as the account
  WINGET_TOKEN          keep the token of acme-bot as this secret of the environment
```

It asks for a [classic token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#personal-access-tokens-classic) of the account that proposes your versions, and shows the page that makes one, with the form filled in. It refuses a token that reaches more than it needs, and one of an account that can write to your project.

### Example

See what the command would do, and change nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect npm --dry-run
```
<!-- SPDX-SnippetEnd -->

## `cutter help`

```text
cutter help [COMMAND]
```

Shows the help of `cutter`, or of COMMAND, on standard output, and exits with 0. `cutter --help` and `cutter COMMAND --help` show the same. It refuses, with exit status 2, a word that isn't a command's name, more than one word, and `--format` and `--json`, since it doesn't write a document: `cutter help --json` stops with `cutter: help takes no --json; run cutter help help to see its options`.

## Exit statuses

| Status | Meaning |
| - | - |
| 0 | Everything is right, or done |
| 1 | `cutter lint` found a problem, or `cutter connect` couldn't set up a package |
| 2 | `cutter` couldn't do what you asked: a mistyped command or option, no git repository, a file it can't read, a question it can't ask, a login that a channel refused, or an unexpected error |
| 130 | You interrupted it |
| 141 | The program that read its output stopped reading, as `head -1` does |

## Output

The answer goes to standard output, and everything else, such as questions and errors, to standard error. An error is one line that says what `cutter` found and what to do.

`cutter` writes color only to a terminal. `--no-color` or `NO_COLOR` turns it off, and `FORCE_COLOR` turns it on everywhere.

A name from your repository with a character that a terminal would act on is shown in quotes, with that character escaped.

## JSON

With `--json`, each command writes one document, and every key is always there. A run that ends with status 2 writes none.

`cutter lint`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "files": [".config/cutter.yml", "CHANGELOG.md", ".github/workflows/release.yml"],
  "problems": [
    {
      "file": "CHANGELOG.md",
      "line": 10,
      "column": 1,
      "message": "has ### Improved under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, ### Removed, ### Fixed, ### Security"
    }
  ],
  "places": null
}
```
<!-- SPDX-SnippetEnd -->

| Key | What it holds |
| - | - |
| `files` | Each file that it read |
| `problems` | Each problem, with its `file`, its `message`, and its `line` and `column`, counted from 1, or `null` when it is about a whole file |
| `places` | With `--places`, each line's `file`, `line`, `column`, and `version`, and its `package`, or `null` for one project. Without it, `null`. |

`cutter init`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "written": [".config/cutter.yml", ".github/workflows/build-cop.yml"],
  "kept": [],
  "workflow": ".github/workflows/test.yml",
  "jobs": "  prepare:\n    uses: setdef/Cutter/.github/workflows/prepare.yml@v3.0.0\n"
}
```
<!-- SPDX-SnippetEnd -->

| Key | What it holds |
| - | - |
| `written` | The files that it wrote, or with `--dry-run` would write |
| `kept` | The files that were there already |
| `workflow` | The workflow to add the jobs to, or `null` |
| `jobs` | The jobs, indented to go under `jobs:` |

`cutter connect`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "channel": "rubygems",
  "project": "acme/invoice and its workflow release.yml",
  "packages": [
    {
      "package": "invoice",
      "todo": "create it with invoice-0.1.0.gem, and have RubyGems.org trust Cutter's rubygems.yml in this repository",
      "done": true,
      "problem": null
    }
  ],
  "next": [
    "Cutter publishes every later release to RubyGems.org, and nobody does anything for one."
  ]
}
```
<!-- SPDX-SnippetEnd -->

| Key | What it holds |
| - | - |
| `channel`, `project` | What it set up |
| `packages` | Each `package`, what there was `todo`, whether it is `done`, and the `problem` that stopped it, or `null` |
| `next` | What to do next |
