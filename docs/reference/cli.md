# The command line

`cutter` is Cutter's command line, which you run on your computer or in your CI. `cutter lint` checks `.config/cutter.yml`, the settings file Cutter's workflows read, and each changelog it lists, by the rules those workflows apply to them, so that a file `cutter lint` passes is one the workflows can use. `cutter init` writes `.config/cutter.yml` for a project that has none, and lists the inputs to delete from your workflows, or the jobs to add to them. `cutter connect` sets up a package registry, Homebrew, Scoop, or WinGet to take your releases from your CI workflow. Cutter publishes `cutter` as an archive for each platform with each release: [Get the command line](../how-to/get-cutter.md).

`cutter` reads your repository's files on disk, and asks git for the repository's root, its files, its tags, and, for `cutter connect`, the address of its remote `origin` and whether a file has a package's name. `cutter connect` is the one command that uses the network. No command needs a GitHub token. The same rules apply on a person's computer and in a CI job.

This page describes the `cutter` of the release whose documentation you are reading. `cutter --version` shows which release yours came from, and `cutter --help`, or `cutter help COMMAND`, shows the help of yours.

## Usage

```text
cutter COMMAND [OPTION...]
```

| Command | What it does |
| - | - |
| [`cutter lint [FILE...]`](#cutter-lint) | Checks `.config/cutter.yml` and each changelog it lists. |
| [`cutter init`](#cutter-init) | Writes `.config/cutter.yml` for a project that has none. |
| [`cutter connect CHANNEL [PACKAGE...]`](#cutter-connect) | Sets up a package registry or package manager to take your releases. |
| [`cutter help [COMMAND]`](#cutter-help) | Shows the help of `cutter`, or of COMMAND. |

- **An option goes before or after the command,** so `cutter --json lint` and `cutter lint --json` do the same. Every word after `--` is an operand, not an option.
- **Write each command and option in full.** `cutter` doesn't accept abbreviations, so `cutter lint --form json` stops with `unknown option --form; did you mean --format?`, and exit status 2. An abbreviation would mean another option once a longer one starts the same way.
- **A command refuses an option it doesn't take,** such as `cutter lint --force`, with exit status 2, so that no option you give passes in silence.
- **`-h` or `--help` anywhere before `--`** shows the help of the command on the line, or of `cutter`, on standard output, and runs nothing, whatever else the line holds. The help of a command starts with example command lines, then says what the command does, its usage, its options, and the exit statuses, and ends with a link to the command's section of this page. The help of `cutter` ends with a link to this page, and with where to ask questions and report a problem. `--version` shows the version, and runs nothing.
- **`cutter` with no command** shows brief help on standard error, and exits with 2. It says what `cutter` does, gives two example command lines, lists the commands, and says to run `cutter --help` for every option.

## Options

Every command takes these, except that `cutter help` doesn't take `--format` or `--json`:

| Option | What it does |
| - | - |
| `-C DIR`, `--directory DIR` | Runs as if `cutter` started in DIR. `cutter` finds the git repository that holds DIR, and reads the paths you give, FILE and `--config FILE`, from DIR, as `git -C` does. |
| `--config FILE` | Uses FILE as the settings file, in place of `.config/cutter.yml` at the repository's root. `cutter lint` reads `-` as standard input; `cutter init` writes FILE, and refuses `-`. |
| `--format FORMAT` | Writes the answer in FORMAT: `text`, the default, or `json`, and for `cutter lint` also `github`. A command refuses a format it doesn't write. |
| `--json` | Does what `--format json` does. |
| `-q`, `--quiet` | Leaves out the line that sums up the answer. A JSON document stays whole. |
| `--no-color` | Writes without color, as when `NO_COLOR` is set. |
| `-h`, `--help` | Shows the help of `cutter`, or of the command, and runs nothing. |
| `--version` | Shows `cutter` and the version of the release it came from, and runs nothing. In a copy of Cutter's repository, it shows `cutter unreleased`. |
| `--debug` | Writes each git command `cutter` runs on standard error, and, after an unexpected error, its trace. |

`cutter lint` takes one more, `--places`, which [Places Cutter keeps in step](#places-cutter-keeps-in-step) describes. `cutter connect` takes `-n` or `--dry-run`. `cutter init` takes five more, which [`cutter init`](#cutter-init) describes: `--force`, `-n` or `--dry-run`, `--changelog PATH`, `--package PREFIX=CHANGELOG`, and `--no-input`.

## `cutter lint`

```text
cutter lint [FILE...] [OPTION...]
```

Checks a settings file, and each changelog it lists, by the rules Cutter's workflows apply to them, with the code those workflows run. It writes each problem it finds on standard output, and exits with 1 when it finds one, and with 0 when it finds none.

**The settings file** is, of these, the first that applies:

1. Each FILE you give, and the file you give with `--config`, read from the folder you give with `-C`, or the folder `cutter` started in. `--config -` reads standard input, which `cutter lint` calls `(standard input)`.
2. `.config/cutter.yml` at the root of the git repository.
3. No file. With none, `cutter lint` checks `CHANGELOG.md`, the changelog the workflows read when you give no other path in an input or setting.

**Each changelog the settings list,** once, by its path from the repository's root: the `changelog` setting, or each package's changelog in `packages`. With a settings file that holds only a `build-cop` key, `cutter lint` checks `CHANGELOG.md`, the default of the release and version workflows' `changelog` input.

Each problem is in the words of Cutter's workflows, where they have one, so the message `cutter lint` writes is the one a run would stop with:

- **In a settings file,** each reason [The settings file](release.md#the-settings-file) gives for a file Cutter can't use, and each reason [the build cop's section](build-cop.md#the-settings-file) adds. For a settings file Cutter can't use, `cutter lint` doesn't check a changelog, since the workflows stop before they read one.
- **In a changelog,** that it doesn't exist, is a symbolic link, or isn't UTF-8, and otherwise every problem the release workflow's reader finds, such as a heading under `## [Unreleased]` that Cutter doesn't read, all in one run, where a run of the release workflow stops at the first.

**The version files the settings list,** as they are on disk, committed or not. `cutter lint` fails a file that [a release run](release.md#version-files) would stop at, so that you learn of a paragraph you rewrapped or a file you moved before a release does. A problem, at the place of the entry, is:

- a file with a `path` that isn't there or is a symbolic link, that has no line its entry describes, or whose line states a version Cutter can't read, such as `1.02.0` ([A version higher than the preview](release.md#a-version-higher-than-the-preview) lists the ones it reads);
- an entry with `paths`, or one that [every package shares](release.md#entries-every-package-shares), that covers no place in any package; and
- entries with `paths` that match more files than Cutter reads in one run: [Places in many files](release.md#places-in-many-files).

A version higher than your last release passes, since you may have raised it on purpose. A project that declares no `version-files`, or an empty list, gets none of these problems, since Cutter leaves out a file it finds by itself when the line is gone.

Each message says which file or entry it is about, what is wrong, in the words of a release run where one has them, and the texts Cutter looked for:

```text
.config/cutter.yml:3:5: README.md has no line its declaration describes: Cutter looks for a version after "tag: \"v" and before "\"", below a line that starts with "## Install"
```

**A gem's `Gemfile.lock` left out of `version-files`** is a problem too, at the place of `version-files`. `cutter lint` reports it when a declared file is a gem's version file, a `.gemspec` or a `lib/NAME/version.rb`, and git tracks a `Gemfile.lock` whose `PATH` section locks that gem, and no entry writes the gem's line there. Bundler refuses to install from such a file once Cutter raises the version. [Version files](release.md#version-files) shows how to declare it. A project that declares no `version-files` has its lockfile found by Cutter, so `cutter lint` reports none for it.

`cutter lint` doesn't read any workflow. A changelog whose path appears only in a workflow's `with:`, as in `changelog: docs/CHANGELOG.md`, isn't checked; with no settings file, `cutter lint` checks `CHANGELOG.md` in its place.

It refuses, with exit status 2, a folder in no git repository, a FILE or `--config` file it can't read, and a `.config/cutter.yml` that is a symbolic link, or is in a folder that is one, since the link could take the read outside the repository. A FILE or `--config` file may be anywhere you choose.

### Places Cutter keeps in step

For each entry of `version-files` with `paths`, and each that every package shares, `cutter lint` writes a line that says how many places it covers, after the problems:

```text
version-files[1], whose paths are docs/**/*.md, covers 14 places in 9 files.
No problems in .config/cutter.yml, CHANGELOG.md.
```

With `--places`, it lists every place Cutter would write your next version in, before those lines: the lines you list with a `path`, the places your entries cover, the pins in a `Gemfile.lock`, and, when you list no `version-files`, the lines Cutter finds, whether or not you have a settings file. Each is `FILE:LINE:COLUMN:`, the name of the package in a repository of several, and the version the place states:

```text
gems/invoice/lib/invoice/version.rb:2:14: invoice 0.4.0
Gemfile.lock:4:14: invoice 0.4.0
Gemfile.lock:10:18: invoice 0.4.0
gems/receipt/needs.yml:3:11: invoice 0.4.0
```

`cutter lint` reads the files on disk, and learns each project's last release from the tags of your clone on the commit you have checked out and those before it. A run learns it from GitHub's tags in the same way, before the commit it is for. In a clone without the tags, as `actions/checkout` makes by default, `cutter lint` goes by the version that the files with a `path` state, counts every version for an entry when no file states one, and doesn't find any file by itself. Fetch the tags for the exact answer: `git fetch --tags --unshallow`.

### What `cutter lint` writes

**Text,** the default: each problem as `FILE:LINE:COLUMN: message` when it has a place, `FILE:LINE: message` when it has a line alone, and `FILE: message` when it has neither ([A problem's place](#a-problems-place)), then a line that states how many problems there are and in how many files. With no problem, a line that lists the files it read. `-q` leaves out that last line and the counts of [the places entries cover](#places-cutter-keeps-in-step), so a check that passes writes nothing, but for the places you ask for with `--places`:

```text
CHANGELOG.md:10:1: has ### Improved under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, ### Removed, ### Fixed, ### Security
1 problem in 1 file.
```

```text
No problems in .config/cutter.yml, CHANGELOG.md.
```

On a terminal, `cutter lint` writes each file with a problem in bold, and the last line in green or red: [Color](#color).

**JSON,** with `--format json` or `--json`: one document, which [JSON documents](#json-documents) describes, even with `-q`.

**GitHub,** with `--format github`: each problem as a workflow command that makes an error annotation in a GitHub Actions job, `::error file=FILE,line=LINE,col=COLUMN::message`, leaving out the properties the problem's place lacks, then, as plain text, the places `--places` asks for, and, unless `-q`, the counts of the entries and the line that states how many problems there are:

```text
::error file=CHANGELOG.md,line=10,col=1::has ### Improved under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, ### Removed, ### Fixed, ### Security
1 problem in 1 file.
```

#### A problem's place

A place is a line and a column, each an integer counted from 1. `cutter lint` gives one where the file it read has it:

- **In a changelog,** the line of the `###` heading Cutter doesn't read, or of the first entry that comes before the first heading, at column 1, where the reader finds a heading and an entry. Lines are counted in the file as it is, so a line inside a comment or a code block counts.
- **In the settings file, for a file that isn't YAML,** the line and column where the YAML reader stopped, which its message also gives, as `at line 2 column 3`.
- **In the settings file, for any other problem,** the place of the key the problem is about: that key for a problem about a value, and the item for a problem about an item of a list. Where a key is given twice, the last, whose value Cutter reads.
- **Nowhere else.** A problem about a whole file, such as `does not exist`, `has no ## [Unreleased] heading`, or `it is not a mapping`, has no place.

The text gives `FILE:LINE:COLUMN:` as compilers and linters do, so an editor, or the page that shows a CI log, can jump to the problem.

### Examples

Check the settings file and the changelog of the repository you are in, before you push:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint
```
<!-- SPDX-SnippetEnd -->

Check a project in another folder:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint -C path/to/invoice
```
<!-- SPDX-SnippetEnd -->

Check settings an editor or a script holds, before you save them, from standard input:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
printf 'title: 3\n' | cutter lint --config -
```
<!-- SPDX-SnippetEnd -->

```text
(standard input):1:1: title is not a string
1 problem in 1 file.
```

It exits with 1. It still needs a git repository: it reads the changelogs the settings list from that repository's root.

See which lines Cutter will write your next version in, before you release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint --places
```
<!-- SPDX-SnippetEnd -->

In a step of a GitHub Actions job, with `cutter` on the job's `PATH`, annotate each problem, and fail the step when there is one:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - run: cutter lint --format github
```
<!-- SPDX-SnippetEnd -->

In a script, read the problems from JSON, here with `jq`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint --json | jq -r '.problems[] | .file + ": " + .message'
```
<!-- SPDX-SnippetEnd -->

## `cutter init`

```text
cutter init [OPTION...]
```

Writes `.config/cutter.yml` at the root of the git repository, or the file you give with `--config`, for a project that has none, with each setting in which the project differs from the defaults of Cutter's workflows. It takes the settings from the inputs your workflows give Cutter's workflows, and from what the repository holds. It doesn't write any other file or change any workflow: it lists the inputs to delete, and, for a project whose workflows call none of Cutter's, shows the jobs to add.

[Set up a project with `cutter init`](../how-to/cutter-init.md) walks through a run.

`cutter init` takes these beyond the [options](#options) every command takes:

| Option | What it does |
| - | - |
| `--force` | Writes over a settings file that exists, and keeps each setting of it that no input holds: `trunk`, `stable`, `backports`, `version-files`, `tags-without-v`, `tag-tested-commits-only`, and `breaking`. Refuses, with exit status 2, a file Cutter can't use. |
| `-n`, `--dry-run` | Shows the file it would write, and the rest of its answer, and doesn't write any file or make any folder. |
| `--changelog PATH` | Takes your answer that the repository releases one project, with the changelog at PATH, from the repository's root, and doesn't ask. |
| `--package PREFIX=CHANGELOG` | Takes your answer that the repository releases packages apart, one of them with the tag prefix PREFIX and the changelog at CHANGELOG, and doesn't ask. Give one for each package. |
| `--no-input` | Doesn't ask, and stops with exit status 2 when it needs an answer. |

It doesn't take an operand: `cutter init extra` stops with exit status 2.

### What `cutter init` reads

- **Each `.yml` and `.yaml` file in `.github/workflows`,** and in each, the jobs whose `uses:` holds the path of one of Cutter's three workflows, `setdef/Cutter/.github/workflows/release.yml`, `version.yml`, or `build-cop.yml`, at any ref, with the owner's and the repository's names in any case. From each such job, it takes the inputs the settings file replaces: the release and version workflows' `changelog`, `packages`, `record-command`, `title`, and `release-without-tag`, and the build cop's `branches`, `per-push-workflow`, and `days`.
- **Each `CHANGELOG.md` that git tracks,** and the repository's tags, to learn what the repository releases, when no workflow says.
- **The branches your clone knows,** to learn the name of your trunk: those of the remote `origin`, or, when it knows none of them, the clone's local branches.

It reads the settings file it would write over only with `--force`, for the settings that no input holds: `trunk`, `stable`, `backports`, `version-files`, `tags-without-v`, `tag-tested-commits-only`, and `breaking`.

### The name of your trunk

`cutter init` passes over a branch called `stable`, and each whose name [`trunk`](release.md#trunk-and-stable) can't have, such as `release/1.0`. Of the branches that are left:

| The branches | The `trunk` key it writes |
| - | - |
| One is called `trunk` | None, since that is the default |
| One is the default branch of `origin`, as the clone has it | That one's name |
| There is only one | That one's name |
| There are several, and none of them is the default branch of `origin` | None: add the key yourself, such as `trunk: main` |

It never writes the `stable` key.

### What the repository releases

When a job calls the release or version workflow, its inputs say what the repository releases, and `cutter init` moves them; it then refuses `--changelog` and `--package`, with exit status 2, since either would change what the repository releases.

Otherwise, a repository with one `CHANGELOG.md` or none, and no tag with a prefix, such as `invoice/v0.1.0`, releases one project, and `cutter init` asks nothing. With several changelogs, or tags with a prefix, it asks on a terminal whether the repository releases one project or packages apart, and proposes for each changelog in a folder the prefix of the tags whose prefix is the folder's path or name, or else the folder's name and `/`, except that when another changelog's folder has the same name, as `a/x` and `b/x` do, it proposes the folder's whole path and `/`:

```text
The repository has 3 changelogs, and tags with the prefixes invoice/ and receipt-:
  CHANGELOG.md
  gems/invoice/CHANGELOG.md
  gems/receipt/CHANGELOG.md
Does it release
  1  one project, with CHANGELOG.md
  2  packages apart: invoice/ with gems/invoice/CHANGELOG.md, receipt- with gems/receipt/CHANGELOG.md
Answer 1 or 2:
```

It asks again after an answer that isn't a choice's number. You can answer with `--changelog` or `--package` instead. Where standard input isn't a terminal, as in CI, or with `--no-input`, it doesn't ask, and stops with exit status 2, saying which flags to pass.

### What `cutter init` writes

**The file:** `.config/cutter.yml`, or the file you give with `--config`, read from the folder you give with `-C`. `cutter init` makes each folder of the path that is missing. It writes the file under another name beside it and then renames it, so an interrupted `cutter init` leaves the settings file whole or absent. The file holds:

- a first line that holds the address of Cutter's JSON Schema for editors, `schema/cutter.schema.json`, at the release's tag or the commit's full SHA that every job that calls Cutter pins, when they all pin the same one, and otherwise at the tag of the release `cutter` came from. A `cutter` that came from no release uses the commit it was built from, and with no such commit, the line is left out;
- `trunk`, when [the clone's branches](#the-name-of-your-trunk) give it a name to write;
- each setting whose value differs from the default of the input it replaces, every string in double quotes; and
- `{}`, when no setting differs.

When the file exists, `cutter init` doesn't write it, and exits with 1, unless you give `--force`. With `--force`, `cutter init` reads the file first, and keeps every setting of it but the release settings and the build cop's: `trunk`, `stable`, `backports`, `version-files`, `tags-without-v`, `tag-tested-commits-only`, and `breaking`. A name that the file has under `trunk` stays, whatever the clone's branches are called. The file it writes holds the others after the settings `cutter init` writes, each string in double quotes. When it writes `packages`, each package keeps the `version-files` of the file's entry with the same `prefix`, and a package the list it writes lacks loses its entry with them. When Cutter can't use the file, `cutter init` stops with exit status 2, since replacing it would drop a setting that Cutter can't read: fix the file, or delete it, and run `cutter init` again. Before it writes, it checks the file by the workflows' rules, and refuses, with exit status 2, a file they couldn't use, such as one with `--changelog ../CHANGELOG.md`. It stops with exit status 2, and doesn't write, when `.config` is a symbolic link, and at a workflow that is one, or is in a folder that is one, since the link could take the read or the write outside the repository.

**The inputs that move.** Cutter reads the release and version workflows' settings all from the file or all from their inputs, and the build cop's the same way, as [The settings file](release.md#the-settings-file) says. So when one input of a group can't move, every input of that group stays on the workflows, and `cutter init` lists them to keep, with the reason by the one that can't. An input can't move when its value is an expression, `${{ ... }}`, which GitHub works out only in a run, when its value is of the wrong type, or when it is a `packages` input Cutter can't read. The other group still moves. When no group can move, and the file would hold nothing else, `cutter init` doesn't write a file, and exits with 1, with the reason.

When two jobs give one setting two values, `cutter init` stops with exit status 2 and a message that lists both: `the release job in .github/workflows/ci.yml gives title "Invoice", and the release job in .github/workflows/other.yml gives "Receipt"`.

**The jobs to add,** for a repository whose workflows call none of Cutter's: the cut job and the release job, with `if: ${{ !cancelled() }}` on the release job, each `uses:` pinned at the tag of the release `cutter` came from. [Getting started](../getting-started.md) shows the jobs in a whole CI workflow. `cutter` run from a copy of Cutter's repository pins the full SHA of the commit checked out there, with `unreleased` in a comment.

### What `cutter init` answers

Text, by default, on standard output: which file it wrote, or with `--dry-run` the file it would write, indented; the inputs to delete; the inputs to keep; the jobs to add; and a line that says what to run next, which `-q` leaves out. For a project whose CI workflow gives the release workflow `title` and `record-command`:

```text
Wrote .config/cutter.yml.

Delete these inputs from your workflows, which .config/cutter.yml holds now:
  .github/workflows/ci.yml, job release: title, record-command

Next, delete those inputs, run cutter lint to check .config/cutter.yml, then commit your changes and push them.
```

With `--format json`, or `--json`, one document, which [JSON documents](#json-documents) describes. `cutter init` doesn't write annotations, and refuses `--format github`.

### Examples

See what `cutter init` would write, and write nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init --dry-run
```
<!-- SPDX-SnippetEnd -->

Write the file for a repository of two gems that release apart, each with its tag prefix, and ask nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init --package invoice/=gems/invoice/CHANGELOG.md --package receipt/=gems/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

In a repository whose trunk is called `trunk`, the file then holds, after the line for editors:

```yaml
packages:
  - prefix: "invoice/"
    changelog: "gems/invoice/CHANGELOG.md"
  - prefix: "receipt/"
    changelog: "gems/receipt/CHANGELOG.md"
```

Write the file somewhere else:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init --config tmp/cutter.yml
```
<!-- SPDX-SnippetEnd -->

Cutter's workflows read only `.config/cutter.yml` at the root, so a file elsewhere is one to read or compare, not one they use.

## `cutter connect`

```text
cutter connect CHANNEL [PACKAGE...] [OPTION...]
```

Sets up CHANNEL, a package registry or a package manager, to take your project's releases from your CI workflow, so that nobody does anything for a version. You run it once for a project, and again after you add a package. CHANNEL is `homebrew`, for [Homebrew](#homebrew), `npm`, for [npm](#npm), `pypi`, for [PyPI](#pypi), `rubygems`, for [RubyGems.org](#rubygemsorg), `scoop`, for [Scoop](#scoop), or `winget`, for [WinGet](#winget).

It takes what it needs from your clone: the repository, from the remote `origin`, and the job that calls Cutter's workflow for the channel, or has Cutter's action for it as a step, from the files in `.github/workflows`, as these files are on disk, committed or not. Each channel's section says where it finds your packages. When several jobs do, they have to be in one workflow, with the same environment, inputs under `with:`, and secrets. With no such job, it stops, and says to add one.

1. It shows its plan: each package, and what it will do for it.
2. It asks for what the channel needs from you, such as a password, and starts. It asks whether to go on only for Homebrew and Scoop, where nothing else would ask you. With `-n` or `--dry-run`, it stops after the plan, and asks for nothing.
3. It sets up one package after another, and says for each what holds, or what stopped it. A package that it can't set up doesn't stop the others.
4. It says what to do next.

It reads your workflows' [YAML anchors and aliases](https://docs.github.com/en/actions/reference/workflows-and-actions/reusing-workflow-configurations#yaml-anchors-and-aliases) as GitHub does, and so does [`cutter init`](#cutter-init). It stops at a workflow that names Cutter's when one of its aliases refers to what holds it, or its aliases would add more than 512 KiB to it.

For Homebrew, Scoop, and WinGet, `cutter` acts on GitHub through `gh`, GitHub's command line. It runs `gh` with its input and output captured, so a `gh` that needs a terminal doesn't work there. When `gh auth status` fails, `cutter` stops and shows what `gh` wrote on standard error, with `[secret]` in place of each GitHub token, each password in an address, and what follows `Authorization:`.

Run it again after a problem: it does only what is missing, and changes nothing for a package that is set up. It writes each request on standard error before it makes it. However it ends, it keeps no login or key.

### Homebrew

```text
cutter connect homebrew
```

It makes what Cutter's [Homebrew workflow](homebrew.md) needs of GitHub: the tap, the right to push there, and your project's first formula. It takes no PACKAGE, since one key serves every package of the project. [Publish your program through Homebrew](../how-to/publish-to-homebrew.md) walks through a run.

```text
cutter connect homebrew will, for acme/invoice and its workflow ci.yml:
  acme/homebrew-tap     make the public repository
  environment homebrew  make or limit it for runs of trunk, release/*, v* alone, unless it has branch rules
  HOMEBREW_TAP_KEY      make a deploy key that may write to acme/homebrew-tap, and keep it as this secret, unless both are there
  Formula/invoice.rb    write it for 0.4.0
```

**What it takes from the job** that calls Cutter's workflow: the `tap`, or `homebrew-tap` of your repository's owner; the `environment`; and the name of the secret, from `tap-key: ${{ secrets.HOMEBREW_TAP_KEY }}`. When the job passes no secret so, it stops.

**The tap** is made as a public repository with a README, when GitHub doesn't show one. A private tap counts as none, and then the command can't make it, since the name is taken.

**The environment** that the job names is made when GitHub has none of that name, and takes runs of your trunk, your `release/*` branches, and your version tags alone. In a repository of several packages, those are each package's. One that every branch may use, as GitHub makes it for a job that runs first, gets the same rules, and keeps its wait timer and reviewers. One with branch rules keeps them. When the rules can't be set, the command doesn't store the secret there. It doesn't store the secret in one that takes protected branches alone either, unless your trunk has a [branch protection rule](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches): with no such rule in the repository, GitHub lets every branch in, and a ruleset doesn't count here. Without an environment, the secret goes into the repository, and the plan says that a workflow on any branch can read it.

**The key** is a deploy key of the tap titled `Cutter, for the Homebrew releases of acme/invoice`, which may write there. `ssh-keygen` on your computer makes it, in a folder that is deleted again. When the tap has such a key and the project has the secret, both stay. When one is missing, or the key may only read, `cutter` makes another key and deletes the one with that title. It can't tell whether a secret that is there is the right one: when the job says that the key is gone, delete the secret, and run the command again.

**A key with the title `Cutter, for the releases of acme/invoice`** is from an earlier `cutter`, which gave it to the keys of both Homebrew and Scoop. The command treats it as a key of its own, and deletes it where it makes another, unless the tap may be Scoop's too: your project's `scoop` job names it, it has a manifest of your project, or its name is the usual one of a bucket, `scoop-bucket`. There, the command makes a key of its own, and leaves the earlier one until Scoop has a key of its own too. It says so when it does.

**The formula** is [the first one](homebrew.md#the-first-formula), for the highest version that your GitHub releases have, or that of each package. There is none in the plan when the tap has a formula with an address of your releases, or when no release has an archive for it. When only [the version in their names](homebrew.md#the-first-formula) keeps the archives out, the plan says so. Homebrew doesn't have to be on your computer, and nothing checks this one formula with it. `cutter` writes only what `brew audit` takes.

**What it asks for** is one `y`, after the plan. It acts through `gh`, GitHub's command line, as the account that `gh` is logged in with, and never sees the login. That account has to be allowed to create a repository for the owner, to change the tap's deploy keys, and to change your repository's environments and secrets. It writes each command of `gh`'s on standard error first, and gives each 60 seconds.

> [!NOTE]
> **An organization may not allow deploy keys.** GitHub says so only to an owner whose login may read the organization's settings. `cutter` then stops before it makes anything, and says where to allow them. For anyone else, GitHub refuses the key itself, after the tap is there, and the command ends with status 1. Allow deploy keys, and run it again: it goes on from there.

It needs a terminal, so it doesn't run in CI. It can't set up a private repository, since Homebrew downloads files with no login.

### npm

```text
cutter connect npm [PACKAGE...]
```

For each package, it has npm trust your CI workflow to publish it, as Cutter's [npm workflow](npm.md) needs. A package that npm doesn't have gets a placeholder first, since npm trusts a workflow only for a package that it has. [Publish your packages to npm](../how-to/publish-to-npm.md) walks through a run.

```text
cutter connect npm will, for acme/invoice and its workflow ci.yml:
  @acme/invoice-linux-x64  put a placeholder on npm, and have npm trust ci.yml to publish it
  @acme/invoice            have npm trust ci.yml to publish it
```

**The packages** are the first of these that applies:

1. Each PACKAGE you give: a package's name, or the `.tgz` file of an app's main package, from which `cutter` also takes the packages of its platforms.
2. The `package.json` at the repository's root, unless it has `"private": true`.
3. The `.tgz` files in `dist/`, where `fledge build` writes them. `cutter` takes those with the highest version, which have to be one main package and the packages it needs. Its name has to be in a file that git tracks, other than Markdown, so that an old build doesn't put a name on npm that your project gave up.

Otherwise, it stops, and says to build first or to give a name. The packages that a package needs are those it requires, in `dependencies` or `optionalDependencies`, at exactly its own version.

**The placeholder** is version `0.0.0-setup` of the package. Its description and its page say that no version is out yet. It depends on a version of itself that doesn't exist, so npm, pnpm, and Yarn stop with an error instead of installing it. Your first release becomes `latest` in its place. Anyone may see it.

**A restricted package,** which only some accounts may install, `cutter` doesn't set up, since the workflow [can't publish one](npm.md#restricted-packages). It stops when the `publishConfig.access` of the package it reads is `restricted`. For one that npm shows only to you, it says so once you are logged in, and changes nothing, though the plan lists a placeholder for it.

**The trusted publisher** has your repository's name as GitHub writes it, the file name of the workflow that calls Cutter's, and the job's `environment`. It may publish a version directly, so none waits for an approval. npm forgets one through which nothing is published within 2 days, and its list doesn't say which are past. So `cutter` replaces a publisher for your workflow that no version has come from, which starts the 2 days again, and leaves alone one that a version came from. It never touches a publisher for another workflow, repository, or environment.

**What it asks for** is your second factor, which npm wants before it changes anything. `cutter` shows a link to open in your browser within 10 minutes. After that, it sets up no further package. Choose there to skip it for the next 5 minutes, or npm asks again for each request. An account whose second factor is an authenticator app may get a question for a code instead.

**Your login** stays as it is when you are logged in to npm on this computer, and the plan says so. When you aren't, `npm login` opens in the terminal, and `cutter` logs you out again at its end, also when you stop it. That login is in a folder that only you can open and that `cutter` deletes, never in your `.npmrc`.

It runs the `npm` on your computer, which has to be 11.15.0 or later, and it writes each command of npm's on standard error first. npm reads your settings, but not those of the project. On Windows, `cutter` refuses a workflow file or an `environment` whose name has a `"`, a `%`, or a `^`, on which Windows acts when it starts npm. For a private repository, GitHub doesn't show `cutter` the name, so it takes the one in the address of your remote, and says so: check that its letters' case is GitHub's.

> [!WARNING]
> **A placeholder stays on npm.** When npm takes it and then refuses the trusted publisher, the package is there with nothing in it until you run the command again and release a version.

### PyPI

```text
cutter connect pypi [PROJECT...]
```

For each project, it shows you the page of pypi.org where you add your CI workflow as a trusted publisher, as Cutter's [PyPI action](pypi.md) needs, with each value to enter, and waits until you say that you did. [Publish your wheels to PyPI](../how-to/publish-to-pypi.md) walks through a run.

```text
cutter connect pypi will, for acme/invoice and its workflow ci.yml:
  invoice          wait while you open your account's page on PyPI, paste 4 values, and click Add
  invoice-reports  wait while you open its page on PyPI, with the values filled in, and click Add
```

**The projects** are the first of these that applies:

1. Each PROJECT you give: a project's name, or one of its `.whl` files.
2. The `name` below `[project]` in the `pyproject.toml` at the repository's root, on a line such as `name = "invoice"`.
3. The projects of the `.whl` files in `dist/`, where `uv build` and `fledge build` write them. A project's name has to be in a file that git tracks, other than Markdown, so that an old build doesn't bring back a name that your project gave up.

Otherwise, it stops, and says to build first or to give a name. It writes and compares names as PyPI does, in lowercase and with `-` for `_` and `.`.

**What you do** depends on whether PyPI has the project, which `cutter` asks PyPI. For one that is there, the link opens a form with the values filled in. For one that isn't, you paste them on your account's page: PyPI takes none from a link there. Press Enter once PyPI lists the workflow. When you type anything else, the project counts as not set up.

**Several projects that PyPI doesn't have:** PyPI takes one at a time for a workflow and environment. `cutter` sets the first one up, and leaves the others, with exit status 1. Release the first, and run the command again.

**What it can't check.** PyPI tells nobody which publishers a project has. So exit status 0 means that you said of each project that it is set up. `cutter` asks PyPI for no password or token.

When the job has no `continue-on-error`, the plan says so: [Using it](pypi.md#using-it). It needs a terminal, so it doesn't run in CI. For a private repository, GitHub doesn't show `cutter` the name, so it takes the one in the address of your remote, and says so: check that its letters' case is GitHub's.

### RubyGems.org

```text
cutter connect rubygems [GEM...]
```

For each gem, or each GEM you give, it creates the gem on RubyGems.org if need be, and adds Cutter's [RubyGems.org workflow](rubygems.md) to the gem's trusted publishers. [Push your gem to RubyGems.org](../how-to/push-gems.md) walks through a run.

```text
cutter connect rubygems will, for acme/invoice and its workflow ci.yml:
  invoice  create it with invoice-0.1.0.gem, and have RubyGems.org trust Cutter's rubygems.yml in this repository
```

**The gems** are those in the newest GitHub release of your project, or of each package that your settings list, which is the one of its highest version. Drafts and pre-releases don't count, and neither do the releases of a package that your settings no longer list, as after you renamed it. You can yank a push, but not undo it, so read the plan before you type your password. Before your first release with a gem, `cutter connect rubygems` stops, asks for nothing, and says to come back after it.

**What it publishes** is each `.gem` file of that release that RubyGems.org lacks, one for each platform, once its SHA-256 digest is the one GitHub gives for the file. It pushes a gem for the platform `ruby` only once RubyGems.org has each other file of that gem in the release, by [the workflow's rule](rubygems.md#the-gem-for-the-platform-ruby), and knows only the files that the release has. It adds the trusted publisher once RubyGems.org has every file. The publisher has the job's `environment`. A publisher that is there already stays, also one for another environment.

**What it asks for** is your RubyGems.org username or email, your password, which it doesn't show, and a second factor if your account has one: a code from your authenticator app, or a security key, for which it shows a link to open in your browser within 2 minutes. RubyGems.org gives a key only for these, as `gem signin` does. The account has to be an owner of each gem that RubyGems.org has.

> [!WARNING]
> **The key works for 10 minutes, whoever has it.** It can push gems, and add or remove trusted publishers, for every gem of your account. `cutter` sends it and your password to rubygems.org alone, writes neither to a file or a message, and forgets both at its end. RubyGems.org has no request that deletes a key, so delete `cutter connect` at [rubygems.org/profile/api_keys](https://rubygems.org/profile/api_keys) if you want it gone sooner.

It needs a terminal, so it doesn't run in CI. It reads your releases without a token, so it can't set up a private repository: [Set up a gem on the website](../how-to/push-gems.md#set-up-a-gem-on-the-website).

### Scoop

```text
cutter connect scoop
```

It makes what Cutter's [Scoop workflow](scoop.md) needs of GitHub: the bucket, the right to push there, and your project's first manifest. It takes no PACKAGE, since one key serves every package of the project. [Publish your program through Scoop](../how-to/publish-to-scoop.md) walks through a run.

```text
cutter connect scoop will, for acme/invoice and its workflow ci.yml:
  acme/scoop-bucket    make the public repository
  environment scoop    make or limit it for runs of trunk, release/*, v* alone, unless it has branch rules
  SCOOP_BUCKET_KEY     make a deploy key that may write to acme/scoop-bucket, and keep it as this secret, unless both are there
  bucket/invoice.json  write it for 0.4.0
```

**What it takes from the job** that calls Cutter's workflow: the `bucket`, or `scoop-bucket` of your repository's owner; the `environment`; and the name of the secret, from `bucket-key: ${{ secrets.SCOOP_BUCKET_KEY }}`. When the job passes no secret so, it stops.

**The bucket** is made as a public repository with a README, when GitHub doesn't show one. A private bucket counts as none, and then the command can't make it, since the name is taken.

**The environment** that the job names is made when GitHub has none of that name, and takes runs of your trunk, your `release/*` branches, and your version tags alone. In a repository of several packages, those are each package's. One that every branch may use, as GitHub makes it for a job that runs first, gets the same rules, and keeps its wait timer and reviewers. One with branch rules keeps them. When the rules can't be set, the command doesn't store the secret there. It doesn't store the secret in one that takes protected branches alone either, unless your trunk has a [branch protection rule](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches): with no such rule in the repository, GitHub lets every branch in, and a ruleset doesn't count here. With no `environment` in the job, the secret goes to the repository, and the plan says who can then read it.

**The key** is a deploy key of the bucket titled `Cutter, for the Scoop releases of acme/invoice`, which may write there, and doesn't end. `ssh-keygen` on your computer makes it, in a folder that is deleted again. When the bucket has such a key and the project has the secret, both stay. When one is missing, or the key may only read, `cutter` makes another key and deletes the one with that title.

**A key with the title `Cutter, for the releases of acme/invoice`** is from an earlier `cutter`, which gave it to the keys of both Scoop and Homebrew. The command treats it as a key of its own, and deletes it where it makes another, unless the bucket may be Homebrew's too: your project's `homebrew` job names it, it has a formula of your project, or its name is the usual one of a tap, `homebrew-tap`. There, the command makes a key of its own, and leaves the earlier one until Homebrew has a key of its own too. It says so when it does.

**The manifest** is [the first one](scoop.md#the-first-manifest), for the highest version that your GitHub releases have, or that of each package. There is none in the plan when the bucket has a manifest with an address of your releases, or when no release has a zip for it. When only [the version in their names](scoop.md#the-first-manifest) keeps the zips out, the plan says so. `cutter` writes it without Scoop's check, which its first manifest passes.

**What it asks for** is one `y`, after the plan. It acts through `gh`, GitHub's command line, as the account that `gh` is logged in with, and never sees the login. That account has to be allowed to create a repository for the owner, to change the bucket's deploy keys, and to change your repository's environments and secrets. It writes each command of `gh`'s on standard error first, and gives each 60 seconds.

> [!NOTE]
> **An organization may not allow deploy keys.** GitHub says so only to an owner whose login may read the organization's settings. `cutter` then stops before it makes anything, and says where to allow them. For anyone else, GitHub refuses the key itself, after the bucket is there, and the command ends with status 1. Allow deploy keys, and run it again: it goes on from there.

It needs a terminal, so it doesn't run in CI. It can't set up a private repository, since Scoop downloads files with no login.

### WinGet

```text
cutter connect winget
```

It makes what Cutter's [WinGet workflow](winget.md) needs of GitHub: a fork of Microsoft's repository, and a secret with a token of the account that proposes your releases. It takes no PACKAGE, since one account proposes every package of the project, and it opens no request: the job does. [Publish your app to WinGet](../how-to/publish-to-winget.md) walks through a run.

```text
cutter connect winget will, for acme/invoice and its workflow ci.yml:
  environment winget    make or limit it for runs of trunk, release/*, v* alone, unless it has branch rules
  acme-bot/winget-pkgs  fork microsoft/winget-pkgs there, as the account
  WINGET_TOKEN          keep the token of acme-bot as this secret of the environment winget
```

**What it takes from the clone:** the `account`, from [`winget`](winget.md#settings) in `.config/cutter.yml`; and from the job that calls Cutter's workflow, the `environment`, and the name of the secret, from `account-token: ${{ secrets.WINGET_TOKEN }}`. When the settings or the job aren't there, it stops, and shows what to add. It stops for a job with no environment too, since a workflow on any branch could read the token then.

**What you need first** is a GitHub account that can't write to your project. Only a person can sign up for one. Only a person can also agree to Microsoft's Contributor License Agreement as that account, which Microsoft asks for on the first request, once for all your projects, and `cutter` never agrees for you. The plan says both, and when no workflow calls Cutter's build cop with `revert: true`, it also says that nothing will tell you what Microsoft answers.

**What it asks for** is a token of that account, with the terminal's echo off. It shows the address of GitHub's page for a [classic token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#personal-access-tokens-classic), with the form filled in, and how to be signed in there as the account while you stay signed in as yourself. When the secret is there already, press Enter to keep it, or paste another token to replace it. It can't tell whether a secret that is there still works. Nothing changes before you answer.

It refuses:

- a token of another account than the settings give;
- a token with any other scope than `public_repo`, which is all that a request needs;
- a token of an account that can write to your project, since whoever had the token could release your project.

**The fork** is made with the token, with the default branch alone. `cutter` waits up to 5 minutes for GitHub to make it. A repository `winget-pkgs` that the account has already stays as it is.

**The environment** takes runs of your trunk, your `release/*` branches, and your version tags alone. In a repository of several packages, those are each package's. The command makes it when GitHub has none of that name. One that every branch may use, as GitHub makes it for a job that runs first, gets the same rules, and keeps its wait timer and reviewers. One with branch rules keeps them. When the rules can't be set, the command doesn't store the token there. It doesn't store the token in one that takes protected branches alone either, unless your trunk has a [branch protection rule](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches): with no such rule in the repository, GitHub lets every branch in, and a ruleset doesn't count here.

It acts in your project through `gh`, GitHub's command line, as the account that `gh` is logged in with, which has to be allowed to change your repository's environments and secrets. It needs a terminal, so it doesn't run in CI. It can't set up a private repository, since WinGet downloads files with no login.

### Examples

See what `cutter connect` would do on npm, and change nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect npm --dry-run
```
<!-- SPDX-SnippetEnd -->

Set up an app and its platforms from the main package that you built:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect npm dist/invoice-0.4.0.tgz
```
<!-- SPDX-SnippetEnd -->

See what `cutter connect` would make for Homebrew, and make nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect homebrew --dry-run
```
<!-- SPDX-SnippetEnd -->

See what `cutter connect` would make for Scoop, and make nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect scoop --dry-run
```
<!-- SPDX-SnippetEnd -->

See what `cutter connect` would do for WinGet, and do nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect winget --dry-run
```
<!-- SPDX-SnippetEnd -->

Set up one project on PyPI:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect pypi invoice
```
<!-- SPDX-SnippetEnd -->

See what `cutter connect` would do on RubyGems.org, and change nothing:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect rubygems --dry-run
```
<!-- SPDX-SnippetEnd -->

Set up one gem of a repository of several:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect rubygems invoice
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
| 0 | No problem. For `cutter init`, the file written, or shown with `--dry-run`. |
| 1 | `cutter lint` found a problem in a file it checked. `cutter init` didn't write the file, since the settings file exists and you gave no `--force`, or since no input could move and the file would hold no setting. `cutter connect` couldn't set up a package. |
| 2 | `cutter` couldn't answer: a mistyped command or option, an option or format the command doesn't take, no git repository, a file it can't read or write, a question it can't ask, settings `cutter init` would write that Cutter's workflows couldn't use, a settings file `cutter init --force` would write over that Cutter can't use, a channel or a repository that `cutter connect` can't use, a login that a channel refused, or an unexpected error. |
| 130 | Interrupted, with `Interrupted` on standard error. |
| 141 | The program that reads `cutter`'s standard output stopped reading, as `head -1` does, and `cutter` stopped, without a message. |

A CI job that runs `cutter lint` can tell your files' problems, 1, from a mistake in the job's command line, 2.

In `cutter lint | head -1`, bash and zsh show 141 for `cutter`, as they do for `grep` and `git` there.

## Messages and errors

`cutter` writes its answer on standard output, and everything else on standard error: a question, the brief help of `cutter` with no command, what `--debug` shows, and the message that stops it.

A refusal is one line, `cutter:` and what `cutter` found and what to do, such as `cutter: no git repository at /; run cutter lint in one, or name one with -C DIR`. For a command, option, or format `cutter` lacks, it names the closest one, when one is close, and otherwise says which help lists them. For a format, that is the help of the command, since the commands write different formats: `cutter lint --format yaml` stops with `cutter: unknown format yaml; run cutter help lint to see the formats`.

An unexpected error is one line that gives its class and says to run `cutter` again with `--debug`. With `--debug`, or `DEBUG` set and not empty, the line says to report it on the [Cutter forum](https://forum.setdef.com/c/cutter), with its address, and the error's trace follows. The help of `cutter` gives the same address for questions and problems.

Without `--debug`, no message that stops `cutter` holds more of a file than a key's path, or the words of the command line: a refusal's message comes from Cutter's workflows, whose messages hold no more, and an unexpected error shows only its class. A trace from `--debug` can hold more.

### Text from your repository

A path, a job's name, or a changelog's heading can hold a character that a terminal acts on instead of showing, such as an escape that moves the cursor, or a line break, after which GitHub's runner reads a workflow command. In text, `cutter` writes a name that holds such a character in double quotes, with every character but printable ASCII escaped, as `"bad\ename.md"`, and escapes such a character in a message. In JSON, it escapes the character as JSON does. In the `github` format, it escapes what GitHub's runner decodes, and in the file's name the colon and the comma too.

## Color

`cutter` writes color only in text, and only on a stream that a terminal shows, each stream judged apart, so standard error keeps its color while standard output goes to a pipe. `cutter` follows the first of these that applies:

1. `--no-color`, or `NO_COLOR` set and not empty: no color.
2. `FORCE_COLOR` set and not empty: color, on any stream.
3. `TERM=dumb`: no color.

JSON and the `github` format never hold color.

## JSON documents

Each command but `cutter help` writes one document on standard output, with every key always there, so a script reads it without checking which keys exist. A run that stops with a message on standard error, with exit status 2, or `cutter init`'s 1, doesn't write a document.

### `cutter lint`

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "files": [
    ".config/cutter.yml",
    "CHANGELOG.md"
  ],
  "problems": [
    {
      "file": "CHANGELOG.md",
      "line": 10,
      "column": 1,
      "message": "has ### Improved under ## [Unreleased], where Cutter reads only ### Added, ### Changed, ### Deprecated, ### Removed, ### Fixed, ### Security"
    }
  ],
  "entries": [
    {
      "entry": "version-files[1]",
      "pattern": "docs/**/*.md",
      "places": 14,
      "files": 9
    }
  ],
  "places": null
}
```
<!-- SPDX-SnippetEnd -->

| Key | Value |
| - | - |
| `files` | The name of each file `cutter lint` read: the settings files, then the changelogs. |
| `problems` | Each problem, in the order the text lists them: an empty list when there is none. |
| `problems[].file` | The name of the file the problem is in. |
| `problems[].line`, `problems[].column` | The problem's place, each an integer counted from 1, or `null` when the problem has none: [A problem's place](#a-problems-place). |
| `problems[].message` | The problem, in the words that follow `FILE: ` in the text. |
| `entries` | Each entry whose places `cutter lint` counts, in the settings' order: an empty list when there is none. |
| `entries[].entry` | The entry's place in the settings, such as `version-files[1]` or `packages[0].version-files[2]`, counted from 0. |
| `entries[].pattern` | The entry's `paths`, or its `path`. |
| `entries[].places`, `entries[].files` | How many places the entry covers, and in how many files. |
| `places` | With `--places`, each place Cutter would write a version in: its `file`, `line`, and `column`, the `version` it states, and the `package`, or `null` in a repository of one project. Without it, `null`. |

`cutter lint` writes the document with exit status 0 or 1.

### `cutter init`

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "path": ".config/cutter.yml",
  "written": false,
  "text": "# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/v2.12.3/schema/cutter.schema.json\nbuild-cop:\n  days: 5\n",
  "delete": [
    {
      "file": ".github/workflows/build-cop.yml",
      "job": "build-cop",
      "input": "days"
    }
  ],
  "keep": [
    {
      "file": ".github/workflows/ci.yml",
      "job": "release",
      "input": "title",
      "reason": "its value is an expression, which GitHub works out only in a run"
    }
  ],
  "add": null
}
```
<!-- SPDX-SnippetEnd -->

| Key | Value |
| - | - |
| `path` | The settings file's name, as you gave it with `--config`, or `.config/cutter.yml`. |
| `written` | `true` when `cutter init` wrote the file, and `false` with `--dry-run`. |
| `text` | What the file holds, or with `--dry-run` would hold. |
| `delete` | Each input to delete from your workflows, since the file holds it: its workflow's `file`, its `job`, and the `input`'s name. |
| `keep` | Each input to keep, with the same keys, and `reason`: why it can't move, or `null` for an input that stays only because another of its group can't. |
| `add` | The lines of the jobs to add to your CI workflow, indented to go under `jobs:`, as one string; or `null` when your workflows call Cutter, or `cutter` has no release or commit to pin. |

### `cutter connect`

The plan, and how each package went, are on standard error, for the person who answers the questions.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "channel": "rubygems",
  "project": "acme/invoice and its workflow ci.yml",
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

| Key | Value |
| - | - |
| `channel` | The channel, as you gave it. |
| `project` | The repository and its workflow, in words. |
| `packages` | Each package, in the order `cutter connect` takes them. |
| `packages[].package` | The package's name. |
| `packages[].todo` | What the plan says for it, in words. |
| `packages[].done` | `true` when the package is set up, on PyPI by your word, and `false` when it isn't, or with `--dry-run`. |
| `packages[].problem` | What stopped it, or `null`. |
| `next` | The lines that say what to do next. |

`cutter connect` writes the document with exit status 0 or 1.

## Environment

| Variable | Effect |
| - | - |
| `DEBUG` | When set and not empty, `cutter` does what `--debug` does. |
| `NO_COLOR` | When set and not empty, `cutter` turns color off: [Color](#color). |
| `FORCE_COLOR` | When set and not empty, `cutter` turns color on, on any stream, unless color is off. |
| `TERM` | With `dumb`, `cutter` turns color off, unless `FORCE_COLOR` is set and not empty. |

`cutter` doesn't read any variable whose name starts with `CUTTER_`. The workflows' steps set those, and a `record-command` that runs `cutter` inherits them, so `cutter` answers there as on your computer. git, which `cutter` runs, reads the environment as it always does.

## What it doesn't do

- It doesn't use the network, except for `cutter connect`, and doesn't need a GitHub token.
- `cutter connect` doesn't write a workflow or commit anything, and doesn't remove a trusted publisher that a version came from. On npm, it replaces one of your workflow's that none did.
- It doesn't run anything your settings hold, such as the `record-command`.
- `cutter init` doesn't write a workflow, or any file but the settings file and the folders on its path. It moves only the inputs whose settings Cutter's workflows can read from the settings file.
- It doesn't give a line or column for a problem about a whole file.
- It doesn't install or update anything, itself included.

## Limits

- **`cutter lint` checks by the rules of the release it came from.** A `cutter` newer than the release your workflows pin can pass a setting that those workflows refuse, such as a key they don't read. Use the `cutter` of the release you pin: [Get the command line](../how-to/get-cutter.md).
- **`--force` replaces the release settings and the build cop's in the file it writes over.** `cutter init` builds those from your workflows and your repository, so a setting you put in the file by hand, and then deleted from your workflows, is gone from the file it writes. It keeps `trunk`, `stable`, `backports`, `version-files`, `tags-without-v`, `tag-tested-commits-only`, each package's `version-files` for a package it writes, by its `prefix`, and any other setting it doesn't write. Run it with `--dry-run` first, and compare.
- **Workflows pinned before v0.6.2 read the file in other ways.** Cutter reads the release settings from the file from v0.4.9 on, and the build cop's from v0.5.0 on, and before v0.6.2, when a file held none of the release settings, the release and version workflows used their inputs' defaults. `cutter init` doesn't check which release you pin, so it doesn't warn you. Pin v0.6.2 or later before you delete the inputs it lists.
- **A file another program makes at the path while `cutter init` runs is replaced.** `cutter init` checks that the path is free, and then renames its file over it.
