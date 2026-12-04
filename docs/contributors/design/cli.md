# The command line's design

This page is for the people who change `cutter`, Cutter's command line, which a project runs in its CI and on a person's machine ([setdef/Cutter#88](https://github.com/setdef/Cutter/issues/88)). It explains how its parts fit, why they are shaped as they are, its traps, and what it deliberately leaves undone. `cutter lint` checks `.config/cutter.yml` and each changelog it lists by the rules Cutter's workflows apply to them, so that a file `lint` passes is one the workflows can use. `cutter init` writes `.config/cutter.yml` for a project that has none, from what it finds in the repository, and writes no other file. It rests on [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md): Cutter's Ruby, with the standard library alone. The contract of each class is in its doc comments in `sig/cutter/command_line.rbs`, and `init`'s in `sig/cutter/command_line_init.rbs`.

## The parts

| Part | Where | What it holds |
| - | - | - |
| The script | `exe/cutter` | Wiring alone: it hands `ARGV`, `ENV`, and the three standard streams to `Program`. |
| The program | `CommandLine::Program` | The exit status for each way a command line ends: an answer, a `Refusal`, an interrupt, or an unexpected error. |
| The dispatcher | `Dispatch`, `OptionTable`, `Flags`, `Options`, `Words`, `Help`, `Manual` | The options, the help, the version, and the choice of a command by its name. |
| The commands | `Topic`, `Command`, `Lint`, `LintRun`, `Init`, `InitRun` | A command is its help, the options it takes beyond the global ones, and what runs it for each command line. |
| What `lint` reads | `Repository`, `SettingsSources`, `DiskFile` | The root of the git repository, and the settings files and changelogs on disk. |
| What `lint` checks | `Inspection`, `SettingsLint`, `ChangelogLint` | The workflows' code applied to what `lint` read, and the problems it finds, as `Finding`s in a `Report`. |
| What `lint` writes | `Formats`, `TextFormat`, `JsonFormat`, `GitHubFormat`, `Console`, `Palette` | The answer in the format given with `--format`, and the colors of each stream. |
| What `init` reads | `Survey`, `LayoutChoice`, `Question`, `Choices`, `WorkflowCalls`, `WorkflowFile`, `CutterCall`, `CallerInput`, `InputValue` | The changelogs git tracks, the tags' prefixes, the answer to its question, and the inputs of the jobs that call Cutter's workflows. |
| What `init` decides | `Draft`, `InputMoves`, `SoleLayout`, `PackagesLayout`, `PackageProposal` | The settings the file holds, and which inputs move and which stay. |
| What `init` writes | `WrittenSettings`, `YamlLines`, `TargetChoice`, `SettingsTarget`, `Outcomes`, `InitAnswer`, `InputList`, `JobLines`, `Build`, `Pin` | The file, and the answer: the inputs to delete and to keep, and the jobs to add, pinned at a commit of Cutter. |
| The app | `build/`, `bin/app-source`, `AppSource`, `BuildStamp`, and the `app` and `release-files` jobs of `ci.yml` | Fledge's bundle, its Ruby, and its settings for the app; the folder Fledge builds from, with the version and the commit stamped in; and the archives a release publishes. |

## The workflows' code, not a second copy

`lint` reads the settings with `SettingsText`, the code each workflow step's `SettingsFile` wraps, and each changelog with `Changelog`, the release step's reader, and `CheckoutFile`, the record step's rule for a path from the caller's repository. It reads a file's bytes as `GitHub::RawText` gives the workflows a file from GitHub's API, with each byte that isn't UTF-8 replaced. A rule written twice drifts, and a file `lint` passed would then stop a tag's run.

The workflows' code took three changes for that, each landed apart, with the workflows' behavior unchanged:

- `SettingsText` gives the problem in the words of `SettingsYaml` and `SettingsCheck`, with no commit, and `SettingsFile` adds `at 4f2a9c1` for a run.
- `Changelog#problems` lists every problem, and `Changelog#problem`, which stops a run, is the first of them, so one run of `lint` finds what several pushes would.
- `CheckoutFile#problem` says why there is no file at a path, a symbolic link among the reasons, where the record step needs only to know there is none.

`RunnerLog` pauses the runner's workflow commands around a line that could start one, as the release step writes its summary lines, so `GitHubFormat` writes its lines the same way.

## Parsing a command line

`Flags` parses the options with Ruby's `OptionParser`, and `Dispatch` picks the command by its name, the first operand. `OptionParser` permutes, so a global option goes before or after the command, and every word after `--` is an operand. `DidYouMean::SpellChecker`, which Ruby's standard library ships, finds the command, option, or format closest to one a person mistyped, for the refusal's message. The options weighed:

- **`OptionParser`, with a dispatcher written for Cutter,** chosen. Both are in the standard library, so `exe/cutter` runs the workflows' code on any Ruby the workflows run on, and `test/support/child_ruby.rb` runs it as it runs the workflows' scripts, with no gem loadable.
- **A parsing gem, such as TTY's, Thor, or dry-cli.** It lost to ADR 0002 for the code `cutter` shares with the workflows, and to taking no gem at run time until an adapter needs one: with a gem, `cutter` would fail without the gems installed, where no other code of Cutter's does, for the dispatch of two commands.

`Flags` turns `OptionParser` from its defaults in three ways:

- **No abbreviations,** with `require_exact`. An abbreviation that works today, such as `--form`, means another option once a longer one starts the same way, and a script that used it breaks. The same holds for commands: `Dispatch` takes a command's whole name, and has no command that runs when the name is none of them.
- **None of `OptionParser`'s built-in options.** Its `--help`, `--version`, and completion options print and end the process, past `Program`'s exit statuses, so `Flags` empties `OptionParser`'s list of them and defines `-h`, `--help`, and `--version` itself.
- **A format checked by its whole name.** `OptionParser` given a list of values completes a prefix of one, `--format js` to `json`, even with `require_exact`, so `--format` takes any word, and `Options#checked` refuses one that isn't a format's name.

`Flags` parses every option of `OptionTable` on every command line, since `OptionParser` permutes the whole line before the command's name is known. `Topic#taking` then refuses an option that the command doesn't take, one in neither `OptionTable::GLOBAL` nor the command's list, so that `cutter lint --force` stops with a message where it would otherwise pass in silence, as bettercli.org warns. A command's help lists the global options, then its own.

A command's help also names the formats it writes, since `github` is `lint`'s alone, and `Topic#taking` refuses a format the command doesn't write, so that no help claims a format the command then refuses. The help of `cutter` itself names none, because the commands differ.

`-h` or `--help` shows help wherever it is on the line, ignoring the other words, as clig.dev says to, even a word `OptionParser` would refuse. `Words` finds it before `Flags` parses, and finds `--debug` and `--no-color` the same way, so that a line `cutter` refuses still gets its trace and its colors as asked. `Flags` finds `-h` in a cluster of short options, such as `-qh`, which `Words` doesn't read.

## Exit statuses

| Status | Meaning |
| - | - |
| 0 | No problem; for `init`, the file written, or shown with `--dry-run`. |
| 1 | A problem in a file `lint` checked; for `init`, a settings file that exists, without `--force`, or a file that would hold no setting. |
| 2 | `cutter` couldn't answer: a usage error, no git repository, a file it can't read or write, a question it can't ask, or an unexpected error. |
| 130 | Interrupted, with `Interrupted` on standard error. |

The options weighed:

- **Three statuses for an answer,** chosen, as `grep`, `diff`, and `cmp` give them. A project's CI tells "your settings are wrong" from "the check couldn't run", and clig.dev says to map a program's non-zero statuses to its most important failure modes.
- **Two, 0 and 1,** as bettercli.org says to when nothing calls for more. It lost because a CI job that runs `cutter lint` would then fail the same way for a typo in the job's workflow file as for a project's broken settings.
- **More, such as those of `sysexits.h`.** It lost because no reader of `cutter`'s status has a use for them.

## Errors

A `Refusal` is a failure a person or a script fixes, and `UsageError` is the kind that the command line itself causes. `Program` writes either as one line, `cutter:` and what it found and what to do, and returns the refusal's status: 2, or 1 for `Unwritten`, the refusal of `init` to write over a file that exists, or to write a file that would hold no setting. Any other error is unexpected: one line with its class, which says to run again with `--debug`, and with `--debug`, or `DEBUG` set and not empty, a line that says where to report it, and the trace. Without `--debug`, no line holds a token, or more of a file than a key's path: a refusal's message comes from the workflows' code, whose messages hold no more, or from words of the command line, and an unexpected error shows only its class.

## What `lint` reads

- **The root of the git repository,** from `git rev-parse --show-toplevel` in the folder given with `-C`, or the one `cutter` started in. Settings and changelog paths are from the root, as the workflows read them.
- **The settings:** each FILE operand, and the file given with `--config`, from that folder, as `git -C` reads its paths, or else `.config/cutter.yml` at the root. `-` reads standard input. A FILE or `--config` file it can't read is a `Refusal`; with no `.config/cutter.yml`, `lint` checks `CHANGELOG.md`, since `FileSettings` with no keys holds the defaults of the workflows' inputs. A `.config/cutter.yml` that is a symbolic link, or is in a folder that is one, is a `Refusal` too, as `CheckoutFile#linked?` judges it: the link could take the read outside the repository, and one to something that isn't a file would read as no file, and check the defaults in silence. A file named with `--config` or as an operand goes where the person chose.
- **Each changelog the settings list,** once, the changelog of each package for `packages`. Settings `lint` can't use list no changelog, since the workflows stop before they read one. A file of the build cop's settings alone lists `CHANGELOG.md`, the default of the inputs the workflows then read. `lint` can't read a caller's inputs, so it can't check a changelog that only a workflow's `with:` lists.
- **A changelog's problems,** in order: `CheckoutFile#problem`, which stops the rest, since a symbolic link could take the read outside the repository; then that it isn't UTF-8, which the record step refuses; then `Changelog#problems` of its text as the release step reads it.

It asks git one question and GitHub none, and runs no command the settings give, such as the `record-command`.

## What `lint` writes

- **Text,** the default: `FILE: message` for each problem, in the words of the workflows where they have one, then a line that counts the problems and the files they are in. With no problem, a line that lists the files it read. `-q` leaves out that last line. No line has a line or a column: neither the settings check nor the changelog reader keeps a problem's place apart from its words, and the YAML reader gives a place inside a sentence, `at line 3, column 5`, which `lint` writes as it is.
- **JSON,** for `--format json` or `--json`: one document, `{"files": [...], "problems": [{"file", "line", "column", "message"}]}`, which `-q` leaves whole. `line` and `column` are `null` where the reader keeps no place, so a script's parser takes a number there with no change. The shape has two keys, and every key is always there, so a script reads it without asking which keys exist.
- **GitHub,** for `--format github`: each problem as `::error file=FILE::message`, with the escapes GitHub's runner decodes in a message, and in a property's value the colon and the comma too, so that a name from the repository can't end the property or start a command. The line that sums up goes through `RunnerLog`, since it holds names of files from the repository.

`cutter` colors its output as clig.dev and no-color.org say: on a stream that a terminal shows, `TextFormat` marks each file with a problem in bold and the line that sums up in green or red, and `Program` marks `cutter:` in red on a refusal. `Console#palette` judges each stream apart, so standard error keeps its color while standard output goes to a pipe. `--no-color`, and `NO_COLOR` when it isn't empty, turn color off; `FORCE_COLOR`, when it isn't empty, turns it on for any stream, as force-color.org says; and `TERM=dumb` turns it off otherwise. JSON and GitHub's log get no color, since a reader there parses the text.

Answers go to standard output, and refusals, traces, and git commands to standard error. There are no log levels, no pager, and no spinner.

## What `init` reads

- **The root of the git repository,** as `lint` finds it.
- **Each `CHANGELOG.md` that git tracks,** from `git ls-files -z`, so that a vendored gem's changelog in an ignored folder counts for nothing, and a path keeps every character it holds. A path that isn't UTF-8 can't be a setting, and `Survey` leaves it out.
- **The prefixes of the repository's tags,** from `git tag --list`: each name that ends in `v` and a version, as `Tag::VERSION` matches it, with a prefix before it that `TagPrefix` takes.
- **Each workflow in `.github/workflows`,** `.yml` and `.yaml` alike, since GitHub runs both. `SettingsYaml` reads it, by YAML 1.2's core schema, as it reads the settings file, so a value in `with:` is what an editor shows. `init` takes from a job whose `uses:` holds the path of one of Cutter's three workflows, `setdef/Cutter/.github/workflows/{release,version,build-cop}.yml@REF`, the owner's and the repository's names in any case, as GitHub reads them, the inputs that the settings file replaces. A file `SettingsYaml` can't read, such as one with an anchor, or one over 64 KiB, counts for nothing, unless its text holds the path of one of Cutter's workflows; then `init` stops with exit 2, since it would otherwise write a file beside inputs it never read. A workflow that is a symbolic link, or is in a folder that is one, stops it with exit 2 before it reads anything, as `CheckoutFile#linked?` judges a path: the link could take the read outside the repository, to a file that never ends, and skipping it could leave inputs unread.
- **An answer from a person,** only when it needs one, only when standard input is a terminal, and never with `--no-input`.

It asks git three questions, the root, the files, and the tags, and in a checkout of Cutter a fourth: the commit `exe/cutter` runs from. It asks GitHub nothing.

### What the repository releases

A repository with one changelog or none, and no tag with a prefix, is one project, and `init` asks nothing. With several changelogs, or tags with a prefix, it asks one question: one project, with the changelog at the root, or packages that release apart, each changelog in a folder with a tag prefix. `PackageProposal` matches a prefix from the tags to the changelog whose folder's path or name is the prefix's title, so `invoice/v1.0.0` and `invoice-v1.0.0` go with `gems/invoice/CHANGELOG.md`, and gives a changelog that matches no tag's prefix its folder's name and `/`, or its whole path and `/` when two folders share a name. `--changelog PATH` and `--package PREFIX=CHANGELOG`, which may be given more than once, answer instead. The options weighed:

- **One question, with flags that answer it,** chosen, as clig.dev says: never require a prompt, and fail with the flag to pass when there is no terminal.
- **A question for each changelog.** Lost: a repository of a dozen packages would take a dozen answers, where the tags usually say which prefix goes with which changelog.
- **No question, and a refusal that lists the flags.** Lost: a person at a terminal gets the answer in one keystroke instead of a command line to type.

A repository whose workflows call the release or version workflow says what it releases already, in their inputs, and `init` moves those, asks nothing, and refuses `--changelog` and `--package`, which would change what the repository releases where `init` only moves its settings.

## What `init` writes

- **One file:** `.config/cutter.yml` at the root, or the file given with `--config`, from the folder given with `-C`, as `lint` reads it. It writes no workflow: a workflow runs with the project's tokens, so adding one, or changing one, is the maintainer's deliberate act, and clig.dev says to ask before changing configuration that isn't the program's. `--config -` is refused, since the file `init` writes is no stream; `--dry-run` shows it. A `.config` that is a symbolic link stops it with exit 2, since the file would land wherever the link points, outside the repository too; a file given with `--config` goes where the person chose.
- **Through a file beside it, renamed,** so that an interrupted `init` leaves the settings file whole or absent. `SettingsTarget` makes the new file with `File::EXCL`, so it opens no file another program made, and `File::BINARY`, so each line ends in a line feed alone on every system, and deletes it when the rename fails. It makes the file's folder when it is missing, and makes no other.
- **Only the project's choices.** Each setting at the default of the input it replaces stays out, so the file says what is particular to the project. A file of no setting is `{}`, since Cutter refuses a file that holds no YAML document.
- **The YAML text by hand, from a fixed layout,** never with `Psych.dump`. Psych follows YAML 1.1, and Cutter reads YAML 1.2's core schema: with Ruby 4.0.9 and Psych 5.5.0, `Psych.dump` writes the strings `0o17` and `1e3` plain, which YAML 1.2 reads as the numbers 15 and 1000.0, so Cutter would refuse a title it was given. `YamlLines` quotes every string as JSON does, which YAML 1.2 reads as the same string, and escapes the characters JSON leaves as they are but YAML can't hold in a quoted string, or a reader of YAML 1.1 takes for a line break: DEL, the C1 controls, U+2028, U+2029, U+FEFF, U+FFFE, and U+FFFF. `WrittenSettingsTest` holds that the text reads back to the settings it meant, for a table of values and 200 random strings.
- **A first line that points editors at the schema:** `# yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/COMMIT/schema/cutter.schema.json`. The commit is the one every job that calls Cutter pins, when they pin one full SHA, since the schema should be the one of the Cutter that reads the file; otherwise the build's. Without a commit, the line is left out.
- **Nothing the workflows would stop on.** Before it writes, `init` reads the text back with `SettingsText`, the workflows' check, and refuses, with exit 2, a file they couldn't use, as one `--changelog ../CHANGELOG.md` would give.

### The inputs that move

The settings file replaces eight inputs: the release and version workflows' `changelog`, `packages`, `record-command`, `title`, and `release-without-tag`, and the build cop's `branches`, `per-push-workflow`, and `days`. `init` takes each from a job's `with:` in the type the file holds: `packages`' lines as a list of mappings, `branches`' patterns as a list. Two jobs that give one setting two values stop it, with exit 2, naming both, since it can't know which the project means. Each input that moves is listed to delete, by file and job.

Cutter reads the release settings all from the file or all from the inputs, once the file holds any of them, and the build cop's three the same way, under `build-cop` ([The settings file](release.md#the-settings-file), and [the build cop's](build-cop.md#the-settings-file)). So an input that can't move keeps its whole group on the inputs: an expression, `${{ ... }}`, which GitHub works out only in a run, a value of the wrong type, or `packages` that Cutter can't read. The other group still moves. Each input of a group that stays is listed to keep, with the reason by the one that can't move. When no group moves and nothing else would go in the file, `init` writes no file, and stops with exit 1 and the reason, since a file of no setting would leave the project as it is. The options weighed:

- **Keeping the whole group of an input that can't move,** chosen.
- **Moving the others, and listing the one that can't move as one to keep.** Lost: once the file holds any key of a group, Cutter ignores every input of that group, the kept one included, so the project would lose its value with no warning.
- **Refusing the whole run.** Lost: the build cop's group, or a repository's layout, could still move.

A repository whose workflows call none of Cutter's gets the version and release jobs to add, as `docs/getting-started.md` shows them, with `if: ${{ !cancelled() }}` on the release job, each `uses:` pinned at the build's commit with its version in a comment: `v` and the version for a release, the commit's first seven characters for an app no release names, and `unreleased` for a checkout. One whose workflows call Cutter gets none, since it has them.

### The commit `init` pins

`Build` gives the commit: `Dispatch::COMMIT`, which the app's build sets with `Dispatch::VERSION` ([How the app is built and published](#how-the-app-is-built-and-published)), or, in a checkout, `git rev-parse HEAD` of the folder that holds `exe/cutter`, when that folder is the root of its repository. A copy of Cutter's code inside another repository would otherwise give that repository's commit, which pins no Cutter. Without either, `init` pins nothing, and says where `docs/getting-started.md` shows the jobs. The options weighed:

- **A constant the build sets, and git in a checkout,** chosen: a release's build sets its commit with no git at hand, and a checkout's pin is the code that runs.
- **The newest release's tag, from GitHub.** Lost: `init` asks GitHub nothing.

### The answer

Text by default: the file written, or for `--dry-run` the file it would write, indented, then the inputs to delete, the inputs to keep, the jobs to add, and a line that says what to do next: run `cutter lint`, commit, and push, as clig.dev says to tell a person what changed and suggest the commands to run next. `-q` leaves out that last line. With `--format json`, or `--json`, one document, every key always there:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```json
{
  "path": ".config/cutter.yml",
  "written": true,
  "text": "the file's text",
  "delete": [{"file": ".github/workflows/ci.yml", "job": "release", "input": "title"}],
  "keep": [{"file": ".github/workflows/ci.yml", "job": "release", "input": "title", "reason": "its value is an expression, which GitHub works out only in a run"}],
  "add": "the jobs' lines, or null"
}
```
<!-- SPDX-SnippetEnd -->

`written` is `false` for `--dry-run`. A `keep` item's `reason` is `null` for an input that stays only because another of its group can't move. `add` is `null` when the workflows call Cutter or the build has no commit. `--format github` is refused: `init` finds no problem to annotate.

## Text from the repository

A path, a job's name, or a changelog's heading comes from a repository `cutter` doesn't trust, and can hold a character that a terminal acts on instead of showing, such as an escape that moves the cursor, or a line break after which GitHub's runner reads a workflow command. In text, `Printable` quotes a name that holds one, as `KeyPath` quotes a key in the workflows' messages and as git quotes a path, and escapes each one in a message, so a person sees what the repository holds. JSON escapes the control characters below U+0020, and a program reads it; GitHub's format escapes what the runner decodes.

## The environment

`cutter` reads `DEBUG`, `NO_COLOR`, `FORCE_COLOR`, and `TERM`, and no variable whose name starts with `CUTTER_`: the workflows' steps set those, and a `record-command` that runs `cutter` inherits them, so reading one would make `cutter` answer differently there than on a person's machine. git, which `cutter` starts, inherits the environment as any child does.

## How the app is built and published

`cutter` ships as a [Fledge](https://github.com/setdef/Fledge) app: a folder that holds the launcher `cutter` (`cutter.exe` on Windows), a Ruby, and a copy of the program, in an archive for each platform, which the release step publishes with each release. Fledge builds for the computer it runs on, so CI's `app` job runs once for each platform, on a runner of that platform: `x86_64-linux` on `ubuntu-24.04`, `aarch64-linux` on `ubuntu-24.04-arm`, `arm64-darwin` on `macos-15`, as Fledge's CI builds its Mac apps, and `x64-mingw-ucrt` on `windows-2025`. It needs the version job and both gates.

- **The folder Fledge builds from.** `bin/app-source` writes it outside the checkout: `exe/cutter`, `lib/`, `LICENSES/`, and `fledge.yml`, which is `build/fledge.yml` with the release's version added, since Fledge v0.17.0 reads its settings from `fledge.yml` at the root of the project it builds. `AppSource` stamps two lines of the copy's `lib/cutter/command_line/dispatch.rb`: `Dispatch::VERSION`, the version job's version, or the commit's first seven characters when the job outputs none, as the package job names its archive, and `Dispatch::COMMIT`, the commit's full SHA. The repository's `dispatch.rb` holds `unreleased` and no commit, so `cutter` run from a checkout never shows a release's version.
- **No gem in the app.** The folder has no `Gemfile`, so Fledge ships no gem, and the app's launcher starts the program without Bundler, with the runtime's standard library alone, as the workflows run Cutter's code.
- **Fledge's bundle and Ruby.** `build/Gemfile` holds Fledge v0.17.0, the newest release, apart from Cutter's `Gemfile`, as Fledge's guide to smaller apps shows. Fledge needs Ruby 4.1, and the app carries the Ruby that builds it, so `build/mise.toml` pins Ruby 4.1.0-preview1 for that folder, and the `app` job's setup-ruby reads it there. On Windows, the job takes setup-ruby's `head`, RubyInstaller's build of Ruby's development branch, since RubyInstaller builds no preview; Fledge v0.17.0 checks only that the Ruby it runs on is a 4.1.
- **A check of each app.** Before it uploads the archive, the job runs the built `cutter --version` from the folder Fledge leaves beside it, and fails unless it shows the stamped version, then `cutter lint` on Cutter's changelog.
- **Publishing.** Each `app` job uploads its archive alone, as `release-PLATFORM`, and the package job its source archive, as `release-source`. The `release-files` job gathers them into the one artifact, `release`, that the release workflow publishes, with the `SHA256SUMS` it writes for every file. A release holds `cutter-VERSION.tar.gz`, the source, and `cutter-x86_64-linux.tar.gz`, `cutter-aarch64-linux.tar.gz`, `cutter-arm64-darwin.tar.gz`, and `cutter-x64-mingw-ucrt.zip`, named as Fledge names them, with no version: the release step refuses two files of one name in one artifact, and GitHub keeps each release's files apart from every other release's.

The options weighed:

- **Fledge v0.17.0, from a bundle in `build/`, apart from Cutter's,** chosen. Fledge in Cutter's `Gemfile` lost: Fledge requires Ruby 4.1, so Cutter's bundle would stop resolving on Ruby 4.0.9, the Ruby the workflows install. Fledge's trunk lost: it is unreleased, and reads `fledge.kdl` in place of `fledge.yml`.
- **A copy with no `Gemfile`,** chosen. Building the checkout, as the guide's `fledge build ..` does, lost: Fledge ships every gem `bundle exec` sets up, and Cutter's `Gemfile` holds development gems alone, in no group that Bundler's `without` setting could leave out, locked for Ruby 4.0, so the app would carry RuboCop and Steep, compiled for Ruby 4.1.
- **Stamping a copy,** chosen, as the package job writes the version only into what it builds. Stamping the checkout lost: a stamp written into the checkout could end up in a commit.
- **Cutter's Ruby pin stays on 4.0.9,** chosen. Moving it to 4.1.0-preview1 lost: the workflows install that pin on every caller's runner, where a preview Ruby is risk with no gain.
- **setup-ruby's `head` on Windows,** chosen. mise installs no Ruby preview on Windows, and pinning RubyInstaller's head build of one day, as Fledge's `mise.toml` does, lost for now: it takes the build's archive and two MSYS2 packages for the DLLs it lacks, each by its SHA-256, and `RUBY_DLL_PATH`, which no run of Cutter's has tried.
- **One job that gathers the archives,** chosen, since the release workflow takes one artifact. Changing the release workflow to take several lost: its `artifact` input is a contract with every caller.
- **Four platforms.** musl Linux and Windows on ARM64, which Fledge also builds for, wait for a later slice.

## Traps

- **`OptionParser`'s built-in options.** A new `OptionParser` has `--help`, `--version`, and completion options that print and call `exit`. `Flags` removes them; a second parser made elsewhere would have them again.
- **A test of one file and coverage.** SimpleCov, which `test/test_helper.rb` starts, holds every file of `lib/` to 100% coverage, so after a run of one test file it reports the rest of `lib/` below it. Read a test run's result by its failures, and coverage only from the whole suite.
- **`exe/cutter` has no coverage.** SimpleCov covers `lib/`, `tasks/`, and `test/support/` in the tests' process, and a child Ruby runs `exe/cutter`, so everything `cutter` decides is in `lib/cutter/command_line/`, where the tests reach it in their process.
- **The rescued error's type.** Steep gives `$ERROR_INFO` the type `Exception | nil`, so the methods that take it, `UsageError.of` and `Refusal.unreadable`, declare it `untyped`, and `Program#unexpected` takes `Exception?`.
- **Paths on Windows.** A changelog path with a backslash means another file there, which is why `CheckoutFile#problem` refuses it, and making a symbolic link there takes a right that a Windows account may lack. Run the tests of both on Windows when you change them.
- **Line endings on Windows.** Ruby on Windows writes a text-mode file with a carriage return before each line feed. `SettingsTarget` writes with `File::BINARY`, and the tests' repositories write their files with `File.binwrite`, so a test that compares a file's bytes compares what `init` or the test meant. A test fixture written with `File.write` fails there.
- **Renaming on Windows.** `--force` renames the new file over the old one. Run `init`'s file tests on Windows when you change how `SettingsTarget` writes or renames.
- **A check, then a rename.** `init` checks that the settings file is absent, then writes, so a file that another program makes between the two is replaced. A hard link would refuse to replace it, but not every file system takes one.
- **`--force` forgets the file it replaces.** `init` reads the workflows' inputs and the repository, never the file it writes over, so settings a person moved into the file by hand, and then deleted from the workflows, are lost. `--dry-run` shows what the new file would hold.
- **A workflow whose pin of Cutter predates the settings file.** Cutter reads the release settings from the file from 0.4.9 on, and the build cop's from 0.5.0 on. Before 0.6.2, a file with none of the release settings put the release on its inputs' defaults, and before 0.5.1, a file with no `build-cop` key did the same to the build cop. `init` can't learn a pin's version without asking GitHub, so it can't warn a project pinned before those versions, which loses the moved settings once it deletes the inputs.
- **The two stamped lines.** `AppSource` replaces `VERSION = "unreleased"` and `COMMIT = nil` in `dispatch.rb` as whole lines, and stops the build when either is missing or there twice. Rename or move either constant and change `AppSource` with it; `AppSourceTest` runs the stamped copy's `cutter`, so it fails first.
- **The build's bundle inside the repository.** On a runner, setup-ruby installs Fledge's bundle in `build/vendor/bundle`. On your computer, install it with `BUNDLE_PATH` outside the repository, as for Cutter's bundle: RuboCop and `reuse lint` read gems in any folder inside it. Lock `build/Gemfile` on Ruby 4.1, whose Bundler writes the lockfile.
- **setup-ruby's `head` moves.** RubyInstaller builds Ruby's development branch every day, and Fledge v0.17.0 builds only on a Ruby 4.1. Once that branch's version is 4.2, the Windows job fails until it takes RubyInstaller's 4.1.0, or a pin of one build. The Windows app carries Fledge's runtime, RubyInstaller's head build of 2026-11-10, whatever Ruby built it.
- **Ruby 4.1.** The app runs Cutter's code on Ruby 4.1, and CI runs Cutter's tests on Ruby 4.0.
- **What only a release shows.** Only CI's runners build the Windows and `aarch64-linux` apps and gather the archives, and only a release publishes them: so only a release shows that the release step publishes the five files with a `SHA256SUMS` that lists them, and that GitHub stores each file under the name it was sent. No job runs an app on a computer other than the runner that built it.

## What it doesn't do

- `init` writes no workflow file, and no file but the settings file.
- `init` reads no settings file it writes over, and moves no input but those the settings file replaces.
- It asks GitHub nothing, and needs no token.
- It runs nothing the settings give.
- It installs nothing. Cutter's releases hold the app's archives, and how a project installs one is an open question in [setdef/Cutter#95](https://github.com/setdef/Cutter/issues/95). `cutter --version` shows `unreleased` in a checkout, and `init` pins the commit the checkout has checked out.
- It gives no line or column for a problem.
