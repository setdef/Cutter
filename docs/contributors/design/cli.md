# The command line's design

This page is for the people who change `cutter`, Cutter's command line ([setdef/Cutter#88](https://github.com/setdef/Cutter/issues/88)). Like the workflows, it runs Cutter's Ruby with the standard library alone ([ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md)).

## The workflows' code, not a second copy

`cutter lint` exists so that a file it passes is one the workflows can use. So it reads the settings, the changelogs, and their paths with the code the workflow steps use, and `cutter init` checks the file it would write with the same code. A rule written twice drifts, and a file `lint` passed would then stop a tag's run. Where the command line needs more than a run does, such as every problem of a changelog instead of the first, the workflows' code gained it without changing what a run does.

`exe/cutter` only wires the words, the environment, and the streams to `lib/cutter/command_line/`, so every decision runs inside the tests' process. A command never answers differently on a person's machine than in CI: it asks GitHub nothing, and never reads a variable whose name starts with `CUTTER_`, since the workflow steps set those and a `record-command` that runs `cutter` inherits them.

## Parsing a command line

Options are parsed with Ruby's `OptionParser`, and a dispatcher written for Cutter picks the command. A parsing gem such as Thor or dry-cli lost to ADR 0002: `cutter` would fail without gems installed, where no other code of Cutter's does, for the dispatch of two commands.

Every option of every command is parsed on every line, because `OptionParser` permutes the whole line before the command is known. The command then refuses an option it doesn't take, so `cutter lint --force` stops instead of passing in silence.

## Exit statuses

`cutter` tells three answers apart, as `grep` and `diff` do: no problem, a problem in the repository's files, and no answer at all, such as for a mistyped option. So a CI job tells a broken settings file from a typo in its own workflow. Two statuses would merge those; the statuses of `sysexits.h` have no reader who needs them. A refusal by `init` to write over a file, or to write a file with no setting, ends with 1: the command line was right, and the repository stops it.

A reader that stops reading, as `head -1` does, ends `cutter` with 141, the status a shell reports for a program SIGPIPE ended, as it does for git, grep, and a Ruby script. A script under `set -o pipefail` then sees what it sees for those programs. Ending by the signal itself lost because the tests run `cutter` in their own process, where only a status reaches them; 0 lost because the answer was cut short; 2, with the message of an unexpected error, lost because it asks a person to report a problem that isn't one.

## Where a problem is

`lint` writes a problem's place beside its words, as data, and never inside the sentence, so an editor or a CI log can link it and no reader has to parse a sentence. The place of a settings problem comes from reading the file again with `Psych.parse_stream` and finding the node of the key path the check names. Building the settings from that parse tree, with a place on every value, lost: it would be a second reader of YAML values beside `Psych.safe_load`, and the two could disagree on what a file says.

## What `init` writes

- **One settings file, and never a workflow.** A workflow runs with the project's tokens, so changing one is the maintainer's deliberate act. `init` lists the inputs to delete and the jobs to add instead.
- **Only the project's choices.** A setting at the default of the input it replaces stays out.
- **A group of inputs moves whole, or stays.** Cutter reads the release settings all from the file or all from the inputs, and the build cop's the same way, so an input that can't move, such as an expression GitHub works out only in a run, keeps its whole group on the inputs. Moving the rest would make Cutter ignore that input with no warning.
- **With `--force`, the old file's settings that no input gives survive:** `backports` and `version-files`. Nothing else could rebuild them. A file Cutter can't use stops `--force`, since it could hold a policy with a typo that a rewrite would drop without a trace.

## How the app is built

`cutter` ships as a [Fledge](https://github.com/setdef/Fledge) app per platform. Several files work together:

- `tasks/app_source.rb` writes a copy of what the app needs outside the checkout, with Fledge's settings, and stamps the copy with the version and commit. The copy has no `Gemfile`, so Fledge ships it without gems and the launcher starts the program without Bundler, as the workflows run it. Building the checkout lost: Fledge ships every gem `bundle exec` sets up, which would put RuboCop and Steep in the app.
- `build/` holds Fledge's own bundle and Ruby pin. Fledge needs Ruby 4.1, while the workflows install Cutter's 4.0 pin on every caller's runner, where a preview Ruby is risk with no gain.
- CI's `app` job builds on each platform's runner, since Fledge builds for the computer it runs on, and a later job gathers the archives into the one artifact the release workflow publishes.

## Traps

- **Coverage after one test file.** SimpleCov holds every file to 100%, so a run of one test file reports the rest below it. Read coverage only from the whole suite.
- **`exe/cutter` has no coverage.** A child Ruby runs it, outside SimpleCov, which is why it holds none of the decisions.
- **Windows.** A backslash in a changelog path names another file there, making a symbolic link needs a right an account may lack, and `--force` renames one file over another. Run the path, link, and file-writing tests on Windows when you change them.
- **A check, then a rename.** `init` checks that the settings file is absent, then renames its new file into place, so a file another program makes between the two is replaced.
- **The stamped lines.** The build replaces the `VERSION` and `COMMIT` lines of `lib/cutter/command_line/dispatch.rb` in the copy as whole lines, and stops when either is missing. Rename or move either and change `tasks/app_source.rb` with it.
- **setup-ruby's `head` on Windows moves.** RubyInstaller builds Ruby's development branch daily, and Fledge builds only on a Ruby 4.1, so the Windows job fails once that branch moves past 4.1.
- **What only a release shows.** Only CI's runners build the Windows and `aarch64-linux` apps, and only a release publishes the archives, so only a release shows that the release step publishes all of them with a `SHA256SUMS` that lists them.
