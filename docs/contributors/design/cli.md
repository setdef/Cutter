# The command line's design

This page is for the people who change `cutter`, Cutter's command line, which a project runs in its CI and on a person's machine ([setdef/Cutter#88](https://github.com/setdef/Cutter/issues/88)). It explains how its parts fit, why they are shaped as they are, its traps, and what it deliberately leaves undone. `cutter lint` checks `.config/cutter.yml` and each changelog it lists by the rules Cutter's workflows apply to them, so that a file `lint` passes is one the workflows can use. It rests on [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md): Cutter's Ruby, with the standard library alone. The contract of each class is in its doc comments in `sig/cutter/command_line.rbs`.

## The parts

| Part | Where | What it holds |
| - | - | - |
| The script | `exe/cutter` | Wiring alone: it hands `ARGV`, `ENV`, and the three standard streams to `Program`. |
| The program | `CommandLine::Program` | The exit status for each way a command line ends: an answer, a `Refusal`, an interrupt, or an unexpected error. |
| The dispatcher | `Dispatch`, `Flags`, `Options`, `Words`, `Help`, `Manual` | The global options, the help, the version, and the choice of a command by its name. |
| The commands | `Command`, `Lint`, `LintRun` | A command is its help and a runner, which makes one run of it for each command line. |
| What `lint` reads | `Repository`, `SettingsSources`, `DiskFile` | The root of the git repository, and the settings files and changelogs on disk. |
| What `lint` checks | `Inspection`, `SettingsLint`, `ChangelogLint` | The workflows' code applied to what `lint` read, and the problems it finds, as `Finding`s in a `Report`. |
| What `lint` writes | `Formats`, `TextFormat`, `JsonFormat`, `GitHubFormat`, `Console`, `Palette` | The answer in the format given with `--format`, and the colors of each stream. |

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

`-h` or `--help` shows help wherever it is on the line, ignoring the other words, as clig.dev says to, even a word `OptionParser` would refuse. `Words` finds it before `Flags` parses, and finds `--debug` and `--no-color` the same way, so that a line `cutter` refuses still gets its trace and its colors as asked. `Flags` finds `-h` in a cluster of short options, such as `-qh`, which `Words` doesn't read.

## Exit statuses

| Status | Meaning |
| - | - |
| 0 | No problem. |
| 1 | A problem in a file `lint` checked. |
| 2 | `cutter` couldn't answer: a usage error, no git repository, a file it can't read, or an unexpected error. |
| 130 | Interrupted, with `Interrupted` on standard error. |

The options weighed:

- **Three statuses for an answer,** chosen, as `grep`, `diff`, and `cmp` give them. A project's CI tells "your settings are wrong" from "the check couldn't run", and clig.dev says to map a program's non-zero statuses to its most important failure modes.
- **Two, 0 and 1,** as bettercli.org says to when nothing calls for more. It lost because a CI job that runs `cutter lint` would then fail the same way for a typo in the job's workflow file as for a project's broken settings.
- **More, such as those of `sysexits.h`.** It lost because no reader of `cutter`'s status has a use for them.

## Errors

A `Refusal` is a failure a person or a script fixes, and `UsageError` is the kind that the command line itself causes. `Program` writes either as one line, `cutter:` and what it found and what to do, and returns 2. Any other error is unexpected: one line with its class, which says to run again with `--debug`, and with `--debug`, or `DEBUG` set and not empty, a line that says where to report it, and the trace. Without `--debug`, no line holds a token, or more of a file than a key's path: a refusal's message comes from the workflows' code, whose messages hold no more, or from words of the command line, and an unexpected error shows only its class.

## What `lint` reads

- **The root of the git repository,** from `git rev-parse --show-toplevel` in the folder given with `-C`, or the one `cutter` started in. Settings and changelog paths are from the root, as the workflows read them.
- **The settings:** each FILE operand, and the file given with `--config`, from that folder, as `git -C` reads its paths, or else `.config/cutter.yml` at the root. `-` reads standard input. A FILE or `--config` file it can't read is a `Refusal`; with no `.config/cutter.yml`, `lint` checks `CHANGELOG.md`, since `FileSettings` with no keys holds the defaults of the workflows' inputs.
- **Each changelog the settings list,** once, the changelog of each package for `packages`. Settings `lint` can't use list no changelog, since the workflows stop before they read one. A file of the build cop's settings alone lists `CHANGELOG.md`, the default of the inputs the workflows then read. `lint` can't read a caller's inputs, so it can't check a changelog that only a workflow's `with:` lists.
- **A changelog's problems,** in order: `CheckoutFile#problem`, which stops the rest, since a symbolic link could take the read outside the repository; then that it isn't UTF-8, which the record step refuses; then `Changelog#problems` of its text as the release step reads it.

It asks git one question and GitHub none, and runs no command the settings give, such as the `record-command`.

## What `lint` writes

- **Text,** the default: `FILE: message` for each problem, in the words of the workflows where they have one, then a line that counts the problems and the files they are in. With no problem, a line that lists the files it read. `-q` leaves out that last line. No line has a line or a column: neither the settings check nor the changelog reader keeps a problem's place apart from its words, and the YAML reader gives a place inside a sentence, `at line 3, column 5`, which `lint` writes as it is.
- **JSON,** for `--format json` or `--json`: one document, `{"files": [...], "problems": [{"file", "line", "column", "message"}]}`, which `-q` leaves whole. `line` and `column` are `null` where the reader keeps no place, so a script's parser takes a number there with no change. The shape has two keys, and every key is always there, so a script reads it without asking which keys exist.
- **GitHub,** for `--format github`: each problem as `::error file=FILE::message`, with the escapes GitHub's runner decodes in a message, and in a property's value the colon and the comma too, so that a name from the repository can't end the property or start a command. The line that sums up goes through `RunnerLog`, since it holds names of files from the repository.

`cutter` colors its output as clig.dev and no-color.org say: on a stream that a terminal shows, `TextFormat` marks each file with a problem in bold and the line that sums up in green or red, and `Program` marks `cutter:` in red on a refusal. `Console#palette` judges each stream apart, so standard error keeps its color while standard output goes to a pipe. `--no-color`, and `NO_COLOR` when it isn't empty, turn color off; `FORCE_COLOR`, when it isn't empty, turns it on for any stream, as force-color.org says; and `TERM=dumb` turns it off otherwise. JSON and GitHub's log get no color, since a reader there parses the text.

Answers go to standard output, and refusals, traces, and git commands to standard error. There are no log levels, no pager, and no spinner.

## The environment

`cutter` reads `DEBUG`, `NO_COLOR`, `FORCE_COLOR`, and `TERM`, and no variable whose name starts with `CUTTER_`: the workflows' steps set those, and a `record-command` that runs `cutter` inherits them, so reading one would make `cutter` answer differently there than on a person's machine. git, which `cutter` starts, inherits the environment as any child does.

## Traps

- **`OptionParser`'s built-in options.** A new `OptionParser` has `--help`, `--version`, and completion options that print and call `exit`. `Flags` removes them; a second parser made elsewhere would have them again.
- **A test of one file and coverage.** SimpleCov, which `test/test_helper.rb` starts, holds every file of `lib/` to 100% coverage, so after a run of one test file it reports the rest of `lib/` below it. Read a test run's result by its failures, and coverage only from the whole suite.
- **`exe/cutter` has no coverage.** SimpleCov covers `lib/`, `tasks/`, and `test/support/` in the tests' process, and a child Ruby runs `exe/cutter`, so everything `cutter` decides is in `lib/cutter/command_line/`, where the tests reach it in their process.
- **The rescued error's type.** Steep gives `$ERROR_INFO` the type `Exception | nil`, so the methods that take it, `UsageError.of` and `Refusal.unreadable`, declare it `untyped`, and `Program#unexpected` takes `Exception?`.
- **Paths on Windows.** A changelog path with a backslash means another file there, which is why `CheckoutFile#problem` refuses it, and making a symbolic link there takes a right that a Windows account may lack. Run the tests of both on Windows when you change them.

## What it doesn't do

- It doesn't write `.config/cutter.yml`.
- It asks GitHub nothing, and needs no token.
- It runs nothing the settings give.
- It installs nothing, and no release of Cutter holds a build of it; `cutter --version` shows `unreleased` in a checkout.
- It gives no line or column for a problem.
