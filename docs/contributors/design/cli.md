# The command line's design

This page is for the people who change `cutter`, Cutter's command line, which a project runs in its CI and on a person's machine ([setdef/Cutter#88](https://github.com/setdef/Cutter/issues/88)). It explains how its parts fit, why they are shaped as they are, its traps, and what it deliberately leaves undone. `cutter lint` checks `.config/cutter.yml` and each changelog it lists by the rules Cutter's workflows apply to them, so that a file `lint` passes is one the workflows can use. `cutter init` writes `.config/cutter.yml` for a project that has none, from what it finds in the repository, and writes no other file. It rests on [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md): Cutter's Ruby, with the standard library alone.

What a caller can rely on is elsewhere: each command, option, exit status, and JSON document in [The command line](../../reference/cli.md), and the contract of each class in its doc comments in `sig/cutter/command_line.rbs`, and `init`'s in `sig/cutter/command_line_init.rbs`.

## How the pieces fit

`exe/cutter` is wiring alone: it hands the words, the environment, and the three standard streams to the program in `lib/cutter/command_line/`, which decides everything, so the tests reach every decision in the tests' process. The program turns each way a command line ends, an answer, a refusal, an interrupt, or an unexpected error, into an exit status. A dispatcher parses the options, answers `--help` and `--version`, and picks a command by its name. A command is its help, the options it takes beyond the global ones, and a runner that makes one run of it for each command line.

A run of either command reads the git repository and files on disk, judges them with the workflows' code, and hands its answer to a writer for the format asked for. Nothing it decides depends on where it runs, so a run in a project's CI answers as a run on a person's machine.

## The workflows' code, not a second copy

`lint` reads the settings with the code each workflow step reads them with, a changelog with the release step's reader, a changelog's path with the record step's rule for a path from the caller's repository, and a file's bytes as the workflows get them from GitHub's API, with each byte that isn't UTF-8 replaced. A rule written twice drifts, and a file `lint` passed would then stop a tag's run. `init` checks the file it would write with the same code before it writes it.

The workflows' code gives what the command line needs and a run doesn't, with the workflows' behavior unchanged: the settings check gives its problem with no commit, which a run adds; the changelog reader lists every problem, and a run stops at the first, so one run of `lint` finds what several pushes would; and the rule for a path says why there is no file there, a symbolic link among the reasons. The `github` format writes its lines through the code that pauses the runner's workflow commands around the release step's summary lines.

## Parsing a command line

The options are parsed with Ruby's `OptionParser`, and a dispatcher written for Cutter picks the command by its name, the first operand. `OptionParser` permutes, so a global option goes before or after the command, and every word after `--` is an operand. `DidYouMean::SpellChecker`, which Ruby's standard library ships, finds the command, option, or format closest to one a person mistyped, for the refusal's message. The options weighed:

- **`OptionParser`, with a dispatcher written for Cutter,** chosen. Both are in the standard library, so `exe/cutter` runs the workflows' code on any Ruby the workflows run on, and `test/support/child_ruby.rb` runs it as it runs the workflows' scripts, with no gem loadable.
- **A parsing gem, such as TTY's, Thor, or dry-cli.** It lost to ADR 0002 for the code `cutter` shares with the workflows, and to taking no gem at run time until an adapter needs one: with a gem, `cutter` would fail without the gems installed, where no other code of Cutter's does, for the dispatch of two commands.

`cutter` turns `OptionParser` from its defaults in three ways:

- **No abbreviations,** with `require_exact`. An abbreviation that works today, such as `--form`, means another option once a longer one starts the same way, and a script that used it breaks. The same holds for commands: a command is taken by its whole name, and no command runs when the name is none of them.
- **None of `OptionParser`'s built-in options.** Its `--help`, `--version`, and completion options print and end the process, past the program's exit statuses, so `cutter` empties `OptionParser`'s list of them and defines `-h`, `--help`, and `--version` itself.
- **A format checked by its whole name.** `OptionParser` given a list of values completes a prefix of one, `--format js` to `json`, even with `require_exact`, so `--format` takes any word, and `cutter` refuses one that isn't a format's name.

Every option of every command is parsed on every command line, since `OptionParser` permutes the whole line before the command's name is known. The command then refuses an option it doesn't take, so that `cutter lint --force` stops with a message where it would otherwise pass in silence, as bettercli.org warns. A command's help lists the global options, then the command's, and the formats the command writes, since `github` is `lint`'s alone; the command refuses a format it doesn't write, so that no help claims a format the command then refuses. It refuses a word that is no format at all as well, and points to its own help, which lists the formats it writes: the parser can't, since it doesn't know the command yet. The help of `cutter` itself lists none, because the commands differ. `help` is a command like the others, so it takes neither `--format` nor `--json`, since it writes no document, and refuses them as `lint` refuses `--force`.

`-h` or `--help` shows help wherever it is on the line, ignoring the other words, as clig.dev says to, even a word `OptionParser` would refuse. So `cutter` looks for it in the words before it parses them, and looks for `--debug` and `--no-color` the same way, so that a line `cutter` refuses still gets its trace and its colors as asked. `-h` in a cluster of short options, such as `-qh`, is found by the parser instead.

## Exit statuses

`cutter` tells three answers apart, which [Exit statuses](../../reference/cli.md#exit-statuses) gives. The options weighed:

- **Three statuses for an answer,** chosen, as `grep`, `diff`, and `cmp` give them. A project's CI tells "your settings are wrong" from "the check couldn't run", and clig.dev says to map a program's non-zero statuses to its most important failure modes.
- **Two, 0 and 1,** as bettercli.org says to when nothing calls for more. It lost because a CI job that runs `cutter lint` would then fail the same way for a typo in the job's workflow file as for a project's broken settings.
- **More, such as those of `sysexits.h`.** It lost because no reader of `cutter`'s status has a use for them.

`init`'s refusal to write over a file that exists, or to write a file that would hold no setting, ends with 1, as a problem `lint` finds does: the command line was right, and what stops it is in the repository.

A reader that stops reading, as `head -1` does in `cutter lint | head -1`, ends `cutter` quietly, with 141, which a shell reports for a program that SIGPIPE ended. What was checked, on macOS 27.2.1 with Ruby 4.0.9 and Git 2.54.0: `yes | head -1`, BSD grep on a large file, a Ruby script that raised `Errno::EPIPE` uncaught, and Git writing into a pipe whose reader had closed it each ended by SIGPIPE, so a shell reported 141. On Windows, with Ruby 4.1.0dev, a write to a closed pipe raises `Errno::EPIPE` as well, and a script whose short output was still in its buffer when it ended exited with 0, so the program flushes standard output itself, where it can turn a failure into a status. The options weighed:

- **141,** chosen, as the programs checked end. A script that runs `cutter` under `set -o pipefail` sees the pipeline fail as it does for them, and no message reaches a person who asked for less of the answer.
- **The message of an unexpected error, with 2,** which `cutter` gave before. It lost: it tells a person to report a problem that is none.
- **0.** It lost: a status of 0 says the answer was whole, and `cutter lint`'s answer was cut.
- **Ending by the signal itself,** as the programs checked do. It lost: the tests run `cutter` in their own process, where a decision reaches only as a status, and the script on Windows ended with 0, not by a signal.

## Errors

A refusal is a failure a person or a script fixes, and a usage error is the kind the command line itself causes. The program writes either as one line, `cutter:` and what it found and what to do. Any other error is unexpected: one line with its class, which says to run again with `--debug`, and with `--debug` the trace. Without `--debug`, no line holds a token, or more of a file than a key's path: a refusal's message comes from the workflows' code, whose messages hold no more, or from words of the command line, and an unexpected error shows only its class.

## What `lint` reads, and why

- **The root of the git repository,** from git, since settings and changelog paths are from the root, as the workflows read them.
- **A settings file that is no symbolic link.** A `.config/cutter.yml` that is one, or is in a folder that is one, is refused: the link could take the read outside the repository, and one to something that isn't a file would read as no file, and check the defaults in silence. A file named with `--config` or as an operand goes where the person chose.
- **No settings file at all** reads as the workflows' inputs' defaults, so `lint` checks `CHANGELOG.md`, as a run would.
- **Each changelog the settings list,** and none for settings `lint` can't use, since the workflows stop before they read one. `lint` can't read a caller's inputs, so it can't check a changelog that only a workflow's `with:` lists.
- **A symbolic link first, in a changelog,** which stops the rest, since it could take the read outside the repository; then whether it is UTF-8, which the record step refuses; then its text, as the release step reads it.

It asks git one question and GitHub none, and runs no command the settings give, such as the `record-command`.

## What `lint` writes, and why

- **A place beside the words.** A problem is its words, as the workflows print them, and a place travels beside them as data: a line, and a column, which a problem may lack. The text is `FILE:LINE:COLUMN: message`, `FILE:LINE: message`, or `FILE: message`; JSON has `line` and `column` as integers counted from 1, or `null`, with every key always there; GitHub's annotation gives `line` and `col`, and leaves out what the problem lacks. Compilers and linters write the place first in that form, so editors and CI logs link it, and it puts what a person needs to find the problem where the eye starts, as clig.dev and bettercli.org ask of an error. Words that held the place would make every reader parse a sentence.
- **A changelog's problem is at column 1.** The reader finds a `###` heading and an entry by patterns anchored at the start of a line, so the column is known, not guessed. A problem about the whole file has no line. The reader keeps each line's place in the file, hidden lines included, so a line number is the one an editor shows.
- **A settings problem's place is found in the text, apart from the check.** The values come from `Psych.safe_load` as before. The settings check gives its problem with the key path it is about, as the keys and indexes it goes through, and `lint` reads the same text with `Psych.parse_stream` to find the node of that path, for a place alone and never to build a value. A problem about a value is at its key, and one about an item at the item, so an editor lands where the person has to change something; where a key is given twice, it is at the last, since that value is the one Cutter reads. A problem with no key path, about the whole file, has no place. A syntax error gives the line and column Psych's error carries, as data, and its words keep `at line 3 column 5`: the workflows' annotations and summaries print the same words and have no other place, so removing the place from the sentence would take it from them. `lint` shows it twice, in the place and in the sentence. The options weighed:
  - **Walking the parse tree for a place, beside `safe_load`,** chosen. Psych is the standard library's YAML reader, so no parser is written ([Reuse before you build](../../../CONTRIBUTING.md#writing-code)), and ADR 0002 holds.
  - **Building the settings from the parse tree, with places on every value.** Lost: it would be a second reader of YAML values beside `safe_load`, and the two could disagree on what a file says.
  - **A place inside each message, as the YAML reader's is.** Lost: every reader would parse a sentence, and the check would have to know the text.
- **In GitHub's format, `lint` escapes** what GitHub's runner decodes in a message, and in a property's value the colon and the comma too, so that a name from the repository can't end the property or start a command. The line that sums up goes through the code that pauses the runner's commands, since it holds names of files from the repository.
- **Color as clig.dev and no-color.org say,** with `FORCE_COLOR` as force-color.org says, judged for each stream apart, so standard error keeps its color while standard output goes to a pipe. JSON and GitHub's log get none, since a reader there parses the text.
- **Answers on standard output,** and refusals, traces, questions, and git commands on standard error. There are no log levels, no pager, and no spinner.

## What `init` reads, and why

- **The changelogs git tracks,** from `git ls-files -z`, so that a vendored gem's changelog in an ignored folder counts for nothing, and a path keeps every character it holds. A path that isn't UTF-8 can't be a setting, and is left out.
- **The prefixes of the repository's tags,** each name that ends in `v` and a version with a prefix the `packages` input would take.
- **Each workflow in `.github/workflows`,** `.yml` and `.yaml` alike, since GitHub runs both, read as the settings file is read, by Psych's `safe_load`. A job whose `uses:` holds the path of one of Cutter's three workflows, with the owner's and the repository's names in any case, as GitHub reads them, gives the inputs the settings file replaces. A file that `safe_load` refuses counts for nothing, unless its text holds the path of one of Cutter's workflows; then `init` stops, since it would otherwise write a file beside inputs it never read. A workflow that is a symbolic link, or is in a folder that is one, stops it before it reads anything: the link could take the read outside the repository, to a file that never ends, and skipping it could leave inputs unread.
- **The settings file it writes over,** only with `--force`, and only for the settings `init` doesn't write: the keys outside `InputMoves::WRITTEN`, `backports` today. The file is read as the workflows read it, so a file Cutter can't use stops `init` before it writes.
- **An answer from a person,** only when it needs one, only when standard input is a terminal, and never with `--no-input`.

It asks git for the root, the files, and the tags, and in a checkout of Cutter for the commit `exe/cutter` runs from. It asks GitHub nothing.

### What the repository releases

A repository with one changelog or none, and no tag with a prefix, is one project, and `init` asks nothing. Otherwise it asks one question: one project, with the changelog at the root, or packages that release apart, each changelog in a folder with a tag prefix. The packages it proposes match a prefix from the tags to the changelog whose folder's path or name is the prefix's title, so `invoice/v1.0.0` and `invoice-v1.0.0` go with `gems/invoice/CHANGELOG.md`, and give a changelog that matches no tag's prefix its folder's name and `/`, or its whole path and `/` when two folders share a name. `--changelog` and `--package` answer instead. The options weighed:

- **One question, with flags that answer it,** chosen, as clig.dev says: never require a prompt, and fail with the flag to pass when there is no terminal.
- **A question for each changelog.** Lost: a repository of a dozen packages would take a dozen answers, where the tags usually say which prefix goes with which changelog.
- **No question, and a refusal that lists the flags.** Lost: a person at a terminal gets the answer in one keystroke instead of a command line to type.

A repository whose workflows call the release or version workflow says what it releases already, in their inputs, so `init` moves those, asks nothing, and refuses `--changelog` and `--package`, which would change what the repository releases where `init` only moves its settings.

## What `init` writes, and why

- **One file, and no workflow.** A workflow runs with the project's tokens, so adding one, or changing one, is the maintainer's deliberate act, and clig.dev says to ask before changing configuration that isn't the program's. `init` lists the inputs to delete and the jobs to add instead. `--config -` is refused, since the file `init` writes is no stream; `--dry-run` shows it.
- **No file through a link.** A `.config` that is a symbolic link stops it, since the file would land wherever the link points, outside the repository too. A file given with `--config` goes where the person chose, and `init` makes each missing folder on its path.
- **Through a file beside it, renamed,** so that an interrupted `init` leaves the settings file whole or absent. The new file is made with `File::EXCL`, so `init` opens no file another program made, and `File::BINARY`, so each line ends in a line feed alone on every system, and is deleted when the rename fails.
- **Only the project's choices.** Each setting at the default of the input it replaces stays out, so the file says what is particular to the project. A file of no setting is `{}`, since Cutter refuses a file that holds no YAML document.
- **The YAML text by hand, from a fixed layout,** never with `Psych.dump`. Psych follows YAML 1.1, and the editors that check the file against the schema follow YAML 1.2: with Ruby 4.0.9 and Psych 5.5.0, `Psych.dump` writes the strings `0o17` and `1e3` plain, which Psych reads back as strings and YAML 1.2 reads as the numbers 15 and 1000.0, so an editor would flag a title it was given. Every string is quoted as JSON quotes it, which YAML 1.1 and 1.2 read as the same string, with the characters escaped that JSON leaves as they are but YAML can't hold in a quoted string, or a reader of YAML 1.1 takes for a line break: DEL, the C1 controls, U+2028, U+2029, U+FEFF, U+FFFE, and U+FFFF. `WrittenSettingsTest` holds that the text reads back to the settings it meant, for a table of values and 200 random strings.
- **A first line that points editors at the schema,** at the commit every job that calls Cutter pins, when they pin one full SHA, since the schema should be the one of the Cutter that reads the file; otherwise at the build's commit; with neither, no line.
- **Nothing the workflows would stop on.** Before it writes, `init` reads the text back with the workflows' check, and refuses a file they couldn't use.

### The file `--force` writes over

`init` builds the release settings and the build cop's from the workflows and the repository, so it writes over those keys of an old file, and keeps the rest of the old file's settings: `backports`, which no input gives, so that nothing could rebuild it. Cutter reads the release settings all from the file or all from the inputs, so a release setting kept from an old file could put a project's release on a file that holds only what `init` kept, and leave its workflows' inputs unread. `backports` is read whichever of the two holds the other settings, so keeping it changes no group. The options weighed:

- **Keep the settings `init` doesn't write, and refuse an old file Cutter can't use,** chosen. A file Cutter can't use could hold a `backports` policy with a typo, and writing over it would drop the policy where its owner would find no trace; deleting the file is the deliberate way to start again.
- **Keep every setting of the old file.** Lost: a release setting kept from the old file takes the project's release off the workflows' inputs, as above, and `init` would have to choose between the file's value and the workflow's for every key it writes.
- **Keep nothing,** as `--force` did. Lost: a person's `backports` policy, which nothing else holds, is gone with no warning.
- **Write over a file Cutter can't use, and keep nothing of it.** Lost, as above: the policy in it would go without a word.

`--dry-run` with `--force` reads the old file too, so that it shows what `--force` would write, and refuses what `--force` would.

### The inputs that move

The settings file replaces eight inputs, and `init` takes each from a job's `with:` in the type the file holds. Two jobs that give one setting two values stop it, naming both, since it can't know which the project means.

Cutter reads the release settings all from the file or all from the inputs, once the file holds any of them, and the build cop's three the same way ([The settings file](../../reference/release.md#the-settings-file), and [the build cop's](../../reference/build-cop.md#the-settings-file)). So an input that can't move keeps its whole group on the inputs: an expression, `${{ ... }}`, which GitHub works out only in a run, a value of the wrong type, or `packages` that Cutter can't read. The other group still moves. When no group moves and nothing else would go in the file, `init` writes no file, since a file of no setting would leave the project as it is. The options weighed:

- **Keeping the whole group of an input that can't move,** chosen.
- **Moving the others, and listing the one that can't move as one to keep.** Lost: once the file holds any key of a group, Cutter ignores every input of that group, the kept one included, so the project would lose its value with no warning.
- **Refusing the whole run.** Lost: the build cop's group, or a repository's layout, could still move.

A repository whose workflows call none of Cutter's gets the version and release jobs to add, as `docs/getting-started.md` shows them, pinned at the build's commit. One whose workflows call Cutter gets none, since it has them.

### The commit `init` pins

A release's build stamps the commit it was built from into the copy of Cutter's code it ships ([How the app is built and published](#how-the-app-is-built-and-published)). A checkout has none, so `init` asks git for the commit checked out, only when the folder that holds `exe/cutter` is the root of its repository: a copy of Cutter's code inside another repository would otherwise give that repository's commit, which pins no Cutter. Without either, `init` pins nothing, and says where `docs/getting-started.md` shows the jobs. The options weighed:

- **A constant the build sets, and git in a checkout,** chosen: a release's build sets its commit with no git at hand, and a checkout's pin is the code that runs.
- **The newest release's tag, from GitHub.** Lost: `init` asks GitHub nothing.

## Text from the repository

A path, a job's name, or a changelog's heading comes from a repository `cutter` doesn't trust, and can hold a character that a terminal acts on instead of showing, such as an escape that moves the cursor, or a line break after which GitHub's runner reads a workflow command. In text, `cutter` quotes a name that holds one, as the workflows' messages quote a key and as git quotes a path, and escapes each one in a message, so a person sees what the repository holds. In JSON, it escapes the control characters below U+0020, and a program reads it; in GitHub's format, it escapes what the runner decodes.

## The environment

`cutter` reads no variable whose name starts with `CUTTER_`: the workflows' steps set those, and a `record-command` that runs `cutter` inherits them, so reading one would make `cutter` answer differently there than on a person's machine. git, which `cutter` starts, inherits the environment as any child does.

## How the app is built and published

`cutter` ships as a [Fledge](https://github.com/setdef/Fledge) app: a folder that holds the launcher `cutter` (`cutter.exe` on Windows), a Ruby, and a copy of the program, in an archive for each platform, which the release step publishes with each release. Fledge builds for the computer it runs on, so CI's `app` job runs once for each platform, on a runner of that platform, as Fledge's CI builds its Mac apps on `macos-15`. It needs the version job and both gates.

- **The folder Fledge builds from** is a copy of what the app needs, written outside the checkout, with Fledge's settings and the release's version added, since Fledge v0.17.0 reads its settings from `fledge.yml` at the root of the project it builds. The build stamps the copy with the version, or the commit's first seven characters when the version job outputs none, as the package job names its archive, and with the commit's full SHA. The repository's code holds `unreleased` and no commit, so `cutter` run from a checkout never shows a release's version.
- **No gem in the app.** The folder has no `Gemfile`, so Fledge ships no gem, and the app's launcher starts the program without Bundler, with the runtime's standard library alone, as the workflows run Cutter's code.
- **Fledge's bundle and Ruby.** `build/Gemfile` holds Fledge v0.17.0, apart from Cutter's `Gemfile`, as Fledge's guide to smaller apps shows. Fledge needs Ruby 4.1, and the app carries the Ruby that builds it, so `build/mise.toml` pins Ruby 4.1.0-preview1 for that folder. On Windows, the job takes setup-ruby's `head`, RubyInstaller's build of Ruby's development branch, since RubyInstaller builds no preview; Fledge v0.17.0 checks only that the Ruby it runs on is a 4.1.
- **A check of each app.** Before it uploads the archive, the job runs the built `cutter --version`, and fails unless it shows the stamped version, then `cutter lint` on Cutter's changelog.
- **One artifact for the release.** Each `app` job uploads its archive alone, and a job gathers them, with the source archive, into the one artifact the release workflow publishes. The archives are named as Fledge names them, with no version: the release step refuses two files of one name in one artifact, and GitHub keeps each release's files apart from every other release's.

The options weighed:

- **Fledge v0.17.0, from a bundle in `build/`, apart from Cutter's,** chosen. Fledge in Cutter's `Gemfile` lost: Fledge requires Ruby 4.1, so Cutter's bundle would stop resolving on Ruby 4.0.9, the Ruby the workflows install. Fledge's trunk lost: it is unreleased, and reads `fledge.kdl` in place of `fledge.yml`.
- **A copy with no `Gemfile`,** chosen. Building the checkout, as the guide's `fledge build ..` does, lost: Fledge ships every gem `bundle exec` sets up, and Cutter's `Gemfile` holds development gems alone, in no group that Bundler's `without` setting could leave out, locked for Ruby 4.0, so the app would carry RuboCop and Steep, compiled for Ruby 4.1.
- **Stamping a copy,** chosen, as the package job writes the version only into what it builds. Stamping the checkout lost: a stamp written into the checkout could end up in a commit.
- **Cutter's Ruby pin stays on 4.0.9,** chosen. Moving it to 4.1.0-preview1 lost: the workflows install that pin on every caller's runner, where a preview Ruby is risk with no gain.
- **setup-ruby's `head` on Windows,** chosen. mise installs no Ruby preview on Windows, and pinning RubyInstaller's head build of one day, as Fledge's `mise.toml` does, lost for now: it takes the build's archive and two MSYS2 packages for the DLLs it lacks, each by its SHA-256, and `RUBY_DLL_PATH`, which no run of Cutter's has tried.
- **One job that gathers the archives,** chosen, since the release workflow takes one artifact. Changing the release workflow to take several lost: its `artifact` input is a contract with every caller.
- **Four platforms.** musl Linux and Windows on ARM64, which Fledge also builds for, wait for a later slice.

## Traps

- **`OptionParser`'s built-in options.** A new `OptionParser` has `--help`, `--version`, and completion options that print and call `exit`. `cutter` removes them from its parser; a second parser made elsewhere would have them again.
- **A test of one file and coverage.** SimpleCov, which `test/test_helper.rb` starts, holds every file of `lib/` to 100% coverage, so after a run of one test file it reports the rest of `lib/` below it. Read a test run's result by its failures, and coverage only from the whole suite.
- **`exe/cutter` has no coverage.** SimpleCov covers `lib/`, `tasks/`, and `test/support/` in the tests' process, and a child Ruby runs `exe/cutter`, so everything `cutter` decides is in `lib/cutter/command_line/`, where the tests reach it in their process.
- **The rescued error's type.** Steep gives `$ERROR_INFO` the type `Exception | nil`, so the methods that take it declare it `untyped` or `Exception?`.
- **Paths on Windows.** A changelog path with a backslash means another file there, which is why the workflows' rule for a path refuses it, and making a symbolic link there takes a right that a Windows account may lack. Run the tests of both on Windows when you change them.
- **Line endings on Windows.** Ruby on Windows writes a text-mode file with a carriage return before each line feed. `init` writes in binary mode, and the tests' repositories write their files with `File.binwrite`, so a test that compares a file's bytes compares what `init` or the test meant. A test fixture written with `File.write` fails there.
- **Renaming on Windows.** `--force` renames the new file over the old one. Run `init`'s file tests on Windows when you change how it writes or renames.
- **A check, then a rename.** `init` checks that the settings file is absent, then writes, so a file that another program makes between the two is replaced. A hard link would refuse to replace it, but not every file system takes one.
- **`--force` forgets the settings of the file it replaces that `init` writes.** `init` reads those from the workflows' inputs and the repository, so settings a person moved into the file by hand, and then deleted from the workflows, are lost. It keeps the settings it doesn't write. `--dry-run` shows what the new file would hold.
- **A workflow whose pin of Cutter predates the settings file.** Cutter reads the release settings from the file from 0.4.9 on, and the build cop's from 0.5.0 on. Before 0.6.2, a file with none of the release settings put the release on its inputs' defaults, and before 0.5.1, a file with no `build-cop` key did the same to the build cop. `init` can't learn a pin's version without asking GitHub, so it can't warn a project pinned before those versions, which loses the moved settings once it deletes the inputs. The user documentation says to pin 0.6.2 or later first.
- **The two stamped lines.** The build replaces `VERSION = "unreleased"` and `COMMIT = nil` in the copy's `lib/cutter/command_line/dispatch.rb` as whole lines, and stops when either is missing or there twice. Rename or move either constant and change `tasks/app_source.rb` with it; `AppSourceTest` runs the stamped copy's `cutter`, so it fails first.
- **The build's bundle inside the repository.** On a runner, setup-ruby installs Fledge's bundle in `build/vendor/bundle`. On your computer, install it with `BUNDLE_PATH` outside the repository, as for Cutter's bundle: RuboCop and `reuse lint` read gems in any folder inside it. Lock `build/Gemfile` on Ruby 4.1, whose Bundler writes the lockfile.
- **setup-ruby's `head` moves.** RubyInstaller builds Ruby's development branch every day, and Fledge v0.17.0 builds only on a Ruby 4.1. Once that branch's version is 4.2, the Windows job fails until it takes RubyInstaller's 4.1.0, or a pin of one build. The Windows app carries Fledge's runtime, RubyInstaller's head build of 2026-11-10, whatever Ruby built it.
- **Ruby 4.1.** The app runs Cutter's code on Ruby 4.1, and CI runs Cutter's tests on Ruby 4.0.
- **What only a release shows.** Only CI's runners build the Windows and `aarch64-linux` apps and gather the archives, and only a release publishes them: so only a release shows that the release step publishes the five files with a `SHA256SUMS` that lists them, and that GitHub stores each file under the name it was sent. No job runs an app on a computer other than the runner that built it.
- **The Mac app is signed ad hoc.** macOS ends a launcher that a browser's download marked as from the internet before it prints anything, with exit status 137, so the user documentation says to remove the mark once the archive passes its check.

## What it doesn't do

- `init` writes no workflow file, and no file but the settings file and the folders on its path.
- `init` reads no settings file it writes over without `--force`, and from one with `--force` keeps only the settings it doesn't write. It moves no input but those the settings file replaces.
- It asks GitHub nothing, and needs no token.
- It runs nothing the settings give.
- It installs nothing. Cutter's releases hold the app's archives, and how a person installs a downloaded archive, with any tool, is that tool's business ([setdef/Cutter#95](https://github.com/setdef/Cutter/issues/95)). `cutter --version` shows `unreleased` in a checkout, and `init` pins the commit the checkout has checked out.
- It gives no line or column for a problem about a whole file.
