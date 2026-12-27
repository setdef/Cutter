# The command line's design

This page is for the people who change `cutter`, Cutter's command line ([setdef/Cutter#88](https://github.com/setdef/Cutter/issues/88)). Like the workflows, it runs Cutter's Ruby with the standard library alone ([ADR 0018](../decisions/0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md)). What it doesn't do is in [the command line's reference](../../reference/cli.md#what-it-doesnt-do).

## The workflows' code, not a second copy

`cutter lint` exists so that a file it passes is one the workflows can use. So it reads the settings, the changelogs, and their paths with the code the workflow steps use, and `cutter init` checks the file it would write with the same code. A rule written twice drifts, and a file `lint` passed would then stop a tag's run. Where the command line needs more than a run does, such as every problem of a changelog instead of the first, the workflows' code gained it without changing what a run does.

Two problems `lint` reports are none a run stops at. The first is an entry that every package shares and whose places all state old versions: a run would have to ask GitHub for each package's last release to see it, where `lint` reads them all from the clone's tags. The second is a `Gemfile.lock` that a gem's `version-files` leaves out ([setdef/Cutter#176](https://github.com/setdef/Cutter/issues/176)). The run writes the version commit, and the project's locked install then fails on it. The same check in a run lost: it would ask GitHub for the commit's tree and each lockfile on every run, where `lint` reads the checkout. `PathGems` finds the gem in a lockfile by the folder its `PATH` section gives, so a gem in a folder below its lockfile counts, as with one lockfile at the root of a repository of several gems.

`lint` answers which places Cutter keeps in step with the code of a run, too, behind the port that a run reads GitHub's files and trees through. `WorkingTree` gives it the files on disk in place of a commit's, and `LocalNews` the release before from git's tags. A command of its own for the places lost: `lint` already reads the settings and the files, and a person who writes an entry wants the check and the count at once.

`exe/cutter` only wires the words, the environment, and the streams to `lib/cutter/command_line/`, so all the code that decides runs in the tests' process.

## Parsing a command line

Options are parsed with Ruby's `OptionParser`, and a dispatcher written for Cutter picks the command. A parsing gem such as Thor or dry-cli lost to ADR 0018: `cutter` would fail without gems installed, where no other code of Cutter's does, for the dispatch of two commands.

Every option of every command is parsed on every line, because `OptionParser` permutes the whole line before the command is known. The command then refuses an option it doesn't take, so `cutter lint --force` stops instead of passing in silence.

`cutter` shows help for `-h` or `--help` wherever it is on the line, as clig.dev says to, even beside a word `OptionParser` would refuse. So `cutter` looks for it among the words before it parses them, and for `--debug` and `--no-color` the same way, so that a line it refuses still gets the trace and the colors a person asked for. That look matches whole words, so the parser finds `-h` in a cluster of short options, such as `-qh`, instead.

## Setting up a channel

`cutter connect` has one frame, and each channel fills it in ([setdef/Cutter#278](https://github.com/setdef/Cutter/issues/278)). The reasons for how RubyGems.org fills it in ([setdef/Cutter#279](https://github.com/setdef/Cutter/issues/279)):

- **A password, not RubyGems.org's website.** A trusted publisher for a gem that isn't there yet can be made on the website alone, by filling in a form. It ends after 12 hours, and the push then has to name the owner, which would be one more setting. A signed-in account can create the gem by pushing it, and add a publisher that doesn't end.
- **A key of 10 minutes.** RubyGems.org asks for no second factor at each use of a key made to last less than 15, so a person gives it once. The other 5 are for a computer whose clock is wrong, since `cutter` says when the key ends.
- **The gems from the GitHub releases, not from the clone.** A gem's name is in its gemspec, which is Ruby code of the project's. Running it would run the caller's code, and reading it as text would guess. The clone's settings say whose releases count, though: a project's list of releases still has those of a package that it renamed, and a push of a gem under its old name can be yanked, but not undone.
- **The repository's name from GitHub.** RubyGems.org compares it with the one in the job's token, case included, and a clone's remote may spell it otherwise.
- **RubyGems' own listener for a security key.** RubyGems.org's page says that it took the key only once the person's computer has answered it on a local port. The listener comes with Ruby, though not as a documented API, so a new Ruby may move it. `cutter` takes the code from RubyGems.org's API alone, since Safari gives the listener none.

The reasons for how npm fills it in ([setdef/Cutter#280](https://github.com/setdef/Cutter/issues/280)):

- **A placeholder for a package that npm doesn't have.** npm trusts a workflow only for a package that is there, and forgets the trust when the workflow publishes nothing within 2 days. Publishing the real files from the person's computer lost: CI would have nothing left to publish, and the trust would end before the next release. `npm stage` lost: its placeholder is as public, and a person approves each version. The placeholder needs a version of itself that never comes, since that stops every package manager tried, where pnpm installed one for a system that no computer has.
- **The person's npm, not requests of Cutter's.** It has their login, and the login's requests aren't in npm's API reference. `npm trust` refuses an option it doesn't know, so npm gets its settings from its environment, which holds paths alone.
- **The second factor through npm's JSON answer.** npm asks on a terminal only when its output is one, where `cutter` has to read that output. Its JSON error has the link for the person and the address of the code instead. The code goes into a file that npm reads as its global settings, since a command line is open to other users.
- **A publisher that no version came from is replaced.** npm's list doesn't say which are past, and public package data has the ID of the publisher that each version came from. Replacing one that still counts only starts its 2 days again.
- **A look with the person's login before a placeholder.** npm answers a stranger that it doesn't have a package which only some accounts may install. A placeholder published with `--tag latest` would then take the `latest` of a package that is in use, since npm holds that tag back only from a version that gives no tag.
- **`dist/` only for a name that the project still has.** Old builds stay there, and a name on npm can't be taken back.

The reasons for how PyPI fills it in ([setdef/Cutter#281](https://github.com/setdef/Cutter/issues/281)):

- **The person's word.** PyPI has no request that adds a trusted publisher or lists one ([pypi/warehouse#14456](https://github.com/pypi/warehouse/issues/14456)). Signing in with a password and sending the website's forms lost: it rests on pages that PyPI promises nobody, and has people type their PyPI password into a terminal. An account's API token lost too: it uploads to every project of the account, and still can't add a publisher.
- **One new project at a time.** PyPI's table of publishers for projects that aren't there yet has one row for a repository, workflow, and environment, whatever the project. The first upload frees it.
- **The job itself, not a call of a workflow.** `CutterAction` and `CutterWorkflow` tell `ConnectingJobs` how to know a channel's job, and where its environment is.
- **Whether the job has `continue-on-error`.** The job is the project's, so Cutter can't give it the line, and a job without it looks right until GitHub fails to download the action.

The reasons for how Homebrew fills it in ([setdef/Cutter#282](https://github.com/setdef/Cutter/issues/282)), and Scoop the same way, with its manifests ([setdef/Cutter#283](https://github.com/setdef/Cutter/issues/283)):

- **The person's `gh`, not a login of Cutter's.** An OAuth app of Cutter's would need every organization's approval, and would get more rights than the command uses. `gh` has a login already, and encrypts a secret as GitHub wants it, with libsodium, which Ruby's standard library doesn't have. The command hands `gh` the key on its standard input.
- **A question of the command's.** Nothing else asks the person before `gh` acts, where each registry does.
- **A plan with no login.** A deploy key and a secret show only to someone who may change them, so the plan says "unless both are there", and the command looks once the person has agreed.
- **Rules for an environment that has none.** GitHub makes an environment for a job that names one, with no rules, so one that is there may let every branch in. Rules that a person chose stay. The command sends the wait timer and the reviewers back with the rules, since GitHub's docs don't say whether its request keeps what it leaves out.
- **A title for each channel's key.** One repository can be a tap and a bucket. Keys that have the earlier title, which both channels had, can't be told apart, so a command deletes one only where the other channel can't have made it, or has a key of its own since. Deleting every such key lost since it stops the other channel's job, and keeping every one lost since the usual project has a tap and a bucket apart.
- **A new key where half of the pair is missing.** Nobody can read a secret back, so a key without its secret is lost. The new key is stored before the old one goes, so that a run in between can push.
- **A first formula without Homebrew's check.** A person's Homebrew would have to take the tap in to check it, which changes their computer. The formula takes no one's place, and the tests hold the text of each shape that passed the check.

The reasons for how WinGet fills it in ([setdef/Cutter#284](https://github.com/setdef/Cutter/issues/284)):

- **A token that the person makes.** GitHub has no request that makes one. The device flow would show the person a code instead, and needs an OAuth App of setdef's, which [setdef/Cutter#286](https://github.com/setdef/Cutter/issues/286) asks for.
- **No question besides.** Nothing changes before the person has pasted the token, so that is the consent.
- **Exactly the scope `public_repo`.** GitHub gives a token's scopes with each answer, so `cutter` refuses a token that reaches more, and one of another kind, which has none.
- **A look at the account's rights in the project alone.** With `public_repo`, GitHub lists the repositories that the account can write to, but a person may use one account for projects that share it, and `cutter` can't tell those from a mistake.
- **An environment is required,** where Homebrew's key may do without. A tap's key reaches one repository, and this token reaches whatever the account may write to.

## Exit statuses

`cutter` tells three answers apart, as `grep` and `diff` do: no problem, a problem in the repository's files, and no answer at all, such as for a mistyped option. So a CI job tells a broken settings file from a typo in the job's workflow. With two statuses, the job couldn't tell them apart, and no reader of `cutter`'s status needs those of `sysexits.h`. When `init` refuses to write over a file, or to write a file with no setting, it ends with 1: the command line was right, and what stops it is in the repository.

`cutter` ends with 141 when its reader stops reading, as `head -1` does, the status a shell reports for a program SIGPIPE ended, as it does for git, grep, and a Ruby script. A script under `set -o pipefail` then sees what it sees for those programs. Ending by the signal itself lost because the tests run `cutter` in their process, where only a status reaches them; 0 lost because the answer was cut short; 2, with the message of an unexpected error, lost because that message says to report a problem that isn't one.

## Where a problem is

`lint` writes a problem's place beside its words, as data, and never inside the sentence, so an editor or a CI log can link it and no reader has to parse a sentence. To place a settings problem, `lint` reads the file again with `Psych.parse_stream` and finds the node of the key path that the settings check gives with the problem. Building the settings from that parse tree, with a place on every value, lost: it would be a second reader of YAML values beside `Psych.safe_load`, and the two could disagree on what a file says.

## What `init` writes

- **One settings file, and never a workflow.** A workflow runs with the project's tokens, so changing one is the maintainer's deliberate act. `init` lists the inputs to delete and the jobs to add instead.
- **Only the project's choices.** A setting at the default of the input it replaces stays out.
- **The mainline branch's name, only where the clone leaves one answer.** `LocalTrunk` takes the default branch of `origin`, or the only branch left, once `stable`, release lines, and `bisect/` branches are out, and writes nothing in a project that has a branch called `trunk`. A question at the terminal lost: a project with a `trunk` and a `main` knows which it releases from, and a wrong guess would send the build cop's reverts to another branch.
- **A group of inputs moves whole, or stays.** Cutter reads the release settings all from the file or all from the inputs, and the build cop's the same way. So when an input can't move, such as an expression GitHub works out only in a run, `init` leaves its whole group on the inputs. Moving the rest would make Cutter ignore that input with no warning.
- **With `--force`, `init` keeps the old file's settings that no input holds:** `backports` and `version-files`. Nothing else could rebuild them. `init --force` stops at a file Cutter can't use, since it could hold a policy with a typo that a rewrite would drop without a trace.

## How the app is built

`cutter` ships as a [Fledge](https://github.com/setdef/Fledge) app per platform. `mise exec -- bin/archives FOLDER` makes all of them, and the source's archive, as CI does for a release. `tasks/app_source.rb` writes a copy of what the app needs outside the checkout, with Fledge's settings, and stamps the copy with the version and commit. The copy has no `Gemfile`, so Fledge ships it without gems and the launcher starts the program without Bundler, as the workflows run it. Building the checkout lost: Fledge ships the gems of the `Gemfile`'s default group, where Cutter's development and test gems are, which would put RuboCop and Steep in the app. Fledge is an app of its own, on the Ruby it puts in the apps it builds, so that Ruby and the one `mise.toml` pins for the workflows move apart.

## Traps

- **Coverage after one test file.** SimpleCov holds every file to 100%, so a run of one test file reports the rest below it. Read coverage only from the whole suite.
- **`exe/cutter` has no coverage.** A child Ruby runs it, outside SimpleCov, which is why it holds none of the decisions.
- **What only RubyGems.org shows.** The tests answer for RubyGems.org as its source does, so its answers to a sign-in, a security key, a first push, and a new trusted publisher rest on RubyGems.org alone. The same holds for npm's: how often it asks for the second factor, whether its skip covers `npm publish`, and that the ID of a trusted publisher in its list is the one in public package data. For PyPI, no one has run the pages' forms: that the link fills them in, and that the values are the ones PyPI compares, come from its source.
- **npm on Windows is a batch file.** cmd.exe runs it, and acts on some characters inside a quoted word, though Ruby gets each word as an item of a list. So a name in a clone's workflow could start a command, and `cutter` refuses those characters there. Try a change to how `cutter` starts npm on Windows.
- **Windows.** A backslash in a changelog path means another file there, making a symbolic link needs a right an account may lack, and `init --force` renames one file over another. Run the path, link, and file-writing tests on Windows when you change them.
- **A check, then a rename.** `init` checks that the settings file is absent, then renames its new file into place, so it replaces a file that another program makes between the two.
- **The stamped lines.** The build replaces the `VERSION` and `COMMIT` lines of `lib/cutter/command_line/dispatch.rb` in the copy as whole lines, and stops when either is missing. Rename or move either and change `tasks/app_source.rb` with it.
- **A gem in the app.** `bin/archives` builds every platform's app on one computer as long as nothing in it has to be compiled. A gem with an extension would need a Mac to compile it for macOS.
- **An app that no one ran.** `bin/archives` tries only the app for the computer it runs on, and [a release is made on Linux](release.md#cutters-own-releases). After a change to the pin of Fledge, `tasks/app_source.rb`, or `build/fledge.kdl`, run it on macOS and Windows too.
- **What only a release shows.** Only a release publishes the archives, so only a release shows that the release step publishes all of them with a `SHA256SUMS` that lists them.
