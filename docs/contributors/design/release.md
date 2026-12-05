# The release workflow's design

This page is for the people who change Cutter's release workflow. It explains the workflow's concepts, how its parts fit, why they are shaped as they are, the traps in changing them, and what the workflow deliberately leaves undone. What the workflow does for the projects that call it is in [the release workflow's reference](../../reference/release.md), [the version workflow's reference](../../reference/version.md), [How Cutter picks a version](../../explanation/versions.md), and [Why a release is a tag on a proven commit](../../explanation/releases.md).

Two decisions hold the workflow up. By [ADR 0012](../decisions/0012-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md), a release happens in the caller's CI run that tested its commit, for trunk, a release branch, or a pushed tag, with the run's token, and with a GitHub App's token only where GitHub refuses the run's token. By [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md), Cutter's Ruby uses the standard library alone. What a caller of each class can rely on is in the class's doc comments in `sig/cutter/`, and this page doesn't repeat it.

## The parts

| Part | Where | What it holds |
| - | - | - |
| The workflows | `.github/workflows/release.yml`, `.github/workflows/version.yml` | `release.yml` has one job, `release`, which runs in the environment named in the `app-environment` input. It checks out Cutter at the caller's pin, installs Ruby, downloads the run's artifact and the version workflow's record, and then runs Cutter in three steps: the release step; the record step, when the release step sets `record` to `true`; and the carry step. `version.yml` has one job, which runs early in the caller's run, tells the caller's build the version, and keeps a record of what it said. |
| The scripts | `exe/release`, `exe/record`, `exe/carry`, `exe/version` | One for each step, and wiring alone: each reads the step's variables and secrets and hands them to the deciding code. |
| The deciding code | `lib/cutter/` | Every check, rule, and decision a run makes: the checks of a release, the changelog's reader and writer, the version rules, the release, its record, the move of `stable`, and the fixes carried to release lines. |
| The adapters | `lib/cutter/github/`, and the checkout and git classes of the record and carry steps, which the release step shares for a version commit | GitHub's REST API over `Net::HTTP`, and git on the runner. |

The deciding code reaches GitHub only through a port, and a branch's files only through a checkout. The port is `_GitHub` in `sig/cutter/release.rbs`; the record step's `_RecordGitHub` in `sig/cutter/record_step.rbs` adds the moves made with an App's token. The port is the set of questions a release asks, such as where a tag points, whether one commit comes before another, and whether the caller gave an App, and the things it does on GitHub: publish a release, make a tag, move a branch, start a workflow. `GitHub::RecordClient` answers it for a real repository. The version step asks only what a preview asks, and `GitHub::Client` answers that.

## GitHub behind a port

The port is shaped by what a release asks, not by GitHub's REST API. A REST-shaped port would hand the deciding code JSON, status codes, and pages, and every check's tests would build GitHub's answers by hand. With this port, a check asks whether a commit is on `trunk` and gets a boolean, and only the adapter reads the answer from the compare endpoint's `status`. When GitHub answers differently than the adapter expects, the fix stays in `lib/cutter/github/`.

The port also keeps the deciding code's tests in memory. `test/support/fake_github.rb` holds one repository's tags, branches, files, and releases, and one run's jobs and artifacts, and records each question, so a test can check which requests a release made, and that it made none after a failed check.

The adapter's tests run it against `test/support/github_stand_in.rb`, a WEBrick server on `127.0.0.1` in the test's process, which gives the answers a test sets, answers anything else with 404, and records each request with its headers and body. WebMock lost to it: WebMock patches `Net::HTTP` in the process, so the adapter's sockets, timeouts, and headers would never run in a test. Through the stand-in, a test sees the `Authorization` header, the JSON bodies, the `Content-Length` of an upload, and a timeout as `Net::HTTP` raises it. WEBrick is a development gem, so it changes nothing ADR 0002 allows at run time.

The scripts' tests run each script as the workflow does, in a child Ruby process, against the stand-in. `test/support/child_ruby.rb` starts it with `--disable-gems` and Bundler's variables cleared, so the child loads the standard library, its default gems included, and no installed gem, and a `require` of anything else fails the test. The test helper refuses every connection and name lookup that would leave the loopback address, so no test reaches GitHub by accident.

## One script per step

A script holds no logic, so everything a run decides is in `lib/cutter/`, where tests reach it in the process with the fake. It reads its inputs from environment variables, which GitHub sets from the step's `env:` in the workflow, out of the `github`, `job`, and `inputs` contexts, so an input from the caller never appears in the text of a `run:` script, where GitHub would paste it in before the shell parses the line.

The token and the App's key come on standard input instead. [CONTRIBUTING.md's Security section](../../../CONTRIBUTING.md#security) forbids a secret in an environment variable, since every child process inherits the environment, so the step pipes both into `env -u`, which leaves them out of the Ruby process's environment and of every child's. A file was the other allowed way, and it would have put the token on disk for no gain.

A token that didn't arrive is the first check of a run, not an error at start-up, so the deciding code makes every decision and writes every message.

## The checks

A release passes a list of checks, each a question with one answer: the message that stops the run, or nothing. They run in the order of the reference's steps, and lazily, so a check asks GitHub nothing until every check before it has passed, and GitHub gets no request after the first failure:

1. the connection has a token;
2. the tag's name is `v` and a version, or a package's prefix, `v`, and a version;
3. the tag is annotated;
4. the tag still points at the commit this run built;
5. the commit is on a branch Cutter releases the tag from;
6. every other job of the run passed;
7. the changelog at the commit can be read, and lists something new;
8. the tag's version is the one the changelog calls for;
9. GitHub has no finished release of the tag;
10. the artifact can be published, unless GitHub has published the release already.

The order matters beyond saving requests: a check may rely on what an earlier one proved. The moved-tag check follows the tag's objects to a commit, which needs the tag to exist and be annotated, and every later check would pass for the wrong commit if the tag had moved.

Publishing is apart from checking. The release publishes only after the checks found nothing and GitHub has no published release of the tag, and the call that publishes checks nothing, so nobody publishes by accident while asking.

Checks share answers, not requests. The changelog's new entries are read once, for the version check and the release's notes, and whether GitHub has published the release is asked once, whichever check asks first.

The release step catches `GitHub::Error` and nothing else, so a bug of any other kind still fails the step with its stack trace. An error's message gives the request's method and path, and the status or the failure's class, and never the body of GitHub's answer, which could echo the token.

### A finished release

A release is finished when GitHub has published it, trunk's changelog records it with a `## [X.Y.Z]` heading, and, from 1.0.0 on, `stable` doesn't lag behind it. The checks ask right after the tag's name whether the release is finished, and pass a finished one without the checks from the annotation to the version: nothing is left for them to stop, and a failed job, a moved tag, or an unreadable changelog would turn a run red for work already done, which nobody could act on. The case that matters is a tag that [a run for a branch makes](#releasing-a-commit-with-no-tag-pushed) with an App's token: GitHub starts a run of the caller's CI for it, whose jobs run again, and any of them may fail on a flaky test. The token and name checks still come first, since without a token nothing can be asked, and a name that is no version has no release to find. Asking where the recorded-release check sits, after the version check, lost: a flaky job fails the jobs check before the run could find the release finished.

The heading is what a run can see of a record without anything stored for it, the same fact [What a release listed](#what-a-release-listed) rests on, and only the record commit writes it. The run reads trunk's changelog only for a release GitHub has published, and at trunk's tip, not at the tagged commit, because the record commit comes after the tagged commit. A published release without the heading passes: the run publishes nothing, skips the artifact check since its files are published, and goes on to the record step. The checks from the annotation to the version still run first, so a rerun records only a release that this run's tag and commit would have released.

A run for a tag that finds its release finished, such as a rerun of a run that did its work, ends with a notice and succeeds. Stopping it lost: a red run would ask a person to act on nothing.

### The branch a tag is released from

The branch check asks the compare endpoint whether the commit is on `trunk`, and, only for a patch from 1.0.0 on that isn't, whether it is on `release/X.Y` of the tag's major and minor numbers. It also returns the branch, which the record step needs. The options weighed:

- **Ask about the branches the tag's version allows,** chosen. The rule allows at most two, so it costs at most two requests, and a branch the repository lacks answers 404, which the adapter reads as not on it.
- **Take the branch from the run.** Lost: a run for a tag has only the tag (`GITHUB_REF` is `refs/tags/v1.0.1`), and no context holds the branch the commit came from.
- **List the `release/` branches and look for the commit on each.** Lost: a request per page and per branch, and it finds branches the version doesn't allow, which the check would refuse anyway.

`trunk` is asked first, so a commit on both `trunk` and a release branch, as when `release/1.0` was cut from a commit after `v1.0.0`, is released from trunk and recorded on trunk alone.

A package's release branch is its tag prefix and then the branch a project's tag would have: `invoice/v1.0.1` is asked about `trunk` and then `invoice/release/1.0`, and the check has no code for packages. A tag of the package `a/b/` is asked about `a/b/release/1.0`, never `a/release/1.0`, since the name is the tag's prefix and the rest. The branch and the tag follow one rule, as the tag's prefix is already the package's namespace.

For a package's tag on neither branch, the message gives the release branch when the version has one (`which is on neither trunk nor invoice/release/1.0`), and otherwise says the commit isn't on trunk and a package's tag comes from a release branch only for a patch from 1.0.0 on. A project's message, `on no branch Cutter releases from`, gives none, since a project's is always `release/` and the numbers. The options weighed:

- **Name the branch, where the version has one,** chosen. A package's branch carries the prefix, which a reader can't tell from the message: someone who cut `release/1.0` for a package learns which name Cutter looked for. The same words reach the preview's line, after `it is`.
- **Say `on no branch Cutter releases from` for a package too.** Lost: it sends the reader to the reference for the name, in the one case where they most likely cut the wrong one.
- **Say that Cutter releases a package's tag from trunk alone.** Lost: false for a patch from 1.0.0 on.

## A run for a branch

A run for `trunk` or a release branch asks the same objects a run for a tag asks: the release before the commit, what's new since, and the version rules, so the two can't disagree about a version. In place of a release it makes a preview, which writes the version to the summary and the outputs. It runs only the checks that need no tag of the run: the token, the changelog, and the two rules in [Naming only a version that a tag could release](#naming-only-a-version-that-a-tag-could-release).

A changelog that can't be read is a warning and an exit status of 0, where it stops a run for a tag. Someone asked for a release by pushing a tag, while a run for a branch answers a question nobody asked, so a changelog's problem must not turn trunk's CI red. A failure of GitHub, or a missing token, still fails the run: no problem of the changelog is behind it, and a rerun fixes it.

A release branch needs no special handling: the release before its commit is the highest tag in the commit's history, so on `release/1.0` it is a 1.0 release, whatever trunk has released since. A run for `release/0.4` is a run for a release branch too, though Cutter releases no tag of 0.4 from it: a run for a branch has only the branch's name, and its version comes from the changelog, as on trunk. Whether a tag may be released from the branch is the branch check's question, which the preview asks too.

A package's release branch is its tag prefix, `release/`, and two numbers, such as `invoice/release/1.0`. Only a prefix in the `packages` input counts, so `ledger/release/1.0` with no `ledger/` in the input is a branch Cutter previews nothing on. At most one package matches, since what follows the prefix is exactly `release/` and two numbers, so no rule of the longest prefix is needed, as it is for a tag. The run previews that package alone. The options weighed:

- **Ask the input which package owns the branch,** chosen. One object holds a package's rule for its tags and its branches, and a project's input matches no package, so a caller with no `packages` input goes through the same code with the same answers.
- **Read the prefix off the branch's name.** Lost: it would accept any prefix, and the input's prefixes would be checked in a second place.
- **Accept any branch that ends in `release/X.Y`.** Lost: it would run for a branch no package owns, and preview every package for it.
- **Give the notice a list of branches that ignores the input.** Lost: it would say Cutter previews only `release/X.Y`, not `invoice/release/X.Y`, which it previews. The notice lists each package's branch form.

### Naming only a version that a tag could release

A preview shows a version only when a tag of it on the commit would pass the two checks that need no tag of the run: the branch rule, and that no tag of the version exists, since GitHub refuses a push of a tag that does. Otherwise it would send someone to push a tag that stops, or can't be pushed. Two cases showed it: on `release/1.0`, an entry under `### Added` previewed `v1.1.0`, which the branch check stops; and after `v1.0.1` was released from `release/1.0`, a trunk commit whose only change since `v1.0.0` was that fix previewed `v1.0.1`, a tag that exists.

The preview asks the branch check's object, with the tag it would push, so the branch rule is decided in one place. When the version can't be tagged, the summary line says why, sets no version, commit, or tag, and the run succeeds, as for a changelog that lists nothing new: nobody asked for this release.

The existing tag is asked first, since it costs no request: the run has read the repository's tags to find the release before the commit. Only a tag on another commit counts; a tag on the commit itself is the one a run for it would release. The branch rule costs one request for a tag on trunk and one more for a patch from 1.0.0 on that trunk lacks, for each package, and none when the tag exists. The options weighed:

- **Ask the objects the run for a tag asks, with the tags already read,** chosen. Nothing restates the branch rule, and the existing tag needs no new request or port method.
- **Build a release of the previewed tag and run its checks, leaving out those that need a tag.** Lost: half the checks need the tag or the run, and a list of checks to leave out would copy [the order](#the-checks), to be changed in two places or not at all. It would also ask GitHub about a tag that doesn't exist, which the annotation check answers with an error.
- **Ask GitHub for the tag's ref, or for its release.** Lost: the ref costs a request for each package, and needs a new port method and adapter answer for a tag that doesn't exist, for what the tag list holds already. A release isn't the question: a tag whose run failed has no release, and its version is used up all the same.
- **Name the version, and warn.** Lost: the outputs would still name a version a tag can't release, and a project that reads `version` ([Check the version file](../../how-to/check-version-file.md)) would compare its file with it.
- **Fail the run.** Lost: nobody asked to release, so trunk must not turn red.
- **Name the next version that a tag could release.** Lost: the changelog calls for one version by the rules in [How Cutter picks a version](../../explanation/versions.md), and the version check refuses a tag of another.

### Finishing a release on a later run

A published release stays published whatever its record step does, and that step can stop ([A record that stops](#a-record-that-stops)). A run for `trunk` or a release branch finishes what the run for the tag left. After its preview, it takes each previewed project in the input's order and looks at the newest release GitHub has published of a tag before the commit, judged by the same test a run for a tag applies ([A finished release](#a-finished-release)). It hands the first unfinished one to the record step, which records it, or moves `stable`, as for a tag.

The requirement is [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56): once GitHub has published a release, Cutter doesn't fail its run for work it can finish on a later run. A failed run leaves to a person the routine work that [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter) keeps in Cutter, and a person whose GitHub notifications are off never sees it. The options weighed for which later run finishes the work, against that requirement, ADR 0012, and two rules of this design, that `release.yml` has one job ([Traps](#traps)) and that only the record commit writes a heading ([What a release listed](#what-a-release-listed)):

- **A run for trunk or a release branch finishes the newest release published before its commit,** chosen. The caller's CI runs on every push there, so the work is finished at the next push, with the run's token and the one job's record step. It costs one request for trunk's changelog, and, from 1.0.0 on, those that deciding whether `stable` lags makes. It changes the contract of a run for a branch, which pushed nothing: it now pushes a record commit, and moves `stable`, for such a release.
- **The next run for a tag records every published release that trunk's changelog lacks.** Lost: the release waits for the next tag, which may be months away, while trunk's changelog lists the released entries as unreleased and its version files hold the old version. A run for a tag that a check stops would leave it again, and the run would run the `record-command` for another release's version.
- **The build cop finishes it.** Lost: the build cop takes none of the `changelog`, `packages`, and `record-command` inputs, so a caller would give them twice, in two workflows that can drift apart, which is what the Tao says Cutter ends. The build cop would also run the caller's code, where it runs none.
- **A run of the release job again, as before.** Lost to the requirement: only a person runs it, once a failed run has told them.
- **The run whose record stops starts the caller's CI on trunk with `workflow_dispatch`.** Lost: it costs a run of the caller's whole CI for each stop, to retry what a stop that a rerun repeats would stop again, and the next push's run finishes it anyway.

The options weighed for which releases a run looks at:

- **The newest release published before the commit,** chosen. The run found it for the preview, so it costs no request, and it is the one a stopped record leaves on trunk's next commit. A release branch's runs look at its newest release, which trunk's history doesn't hold.
- **Every published release that trunk's changelog lacks.** Lost: a run would ask for the release of each tag with no heading on every run, and a project that starts to use Cutter with a changelog without headings for its releases would get a record commit for each, with the `record-command` run for each version in turn.
- **The releases above the highest version that trunk's changelog records.** Lost: a patch from a release branch can be below that version and still unrecorded.

The options weighed for how the record step learns the release:

- **The release step's `record-tag` and `record-commit` outputs,** chosen. The release step has found them, and a run for a branch has no other source, as a run for a tag has its ref. The record step still asks which branch the tagged commit is on ([On a release branch](#on-a-release-branch)).
- **The record step finds the release again.** Lost: it repeats the requests, a compare for each tag, and its answer could differ when GitHub publishes a release between the two steps.

A run for a branch and the run for the tag can record one release at once, since their concurrency groups differ ([One release at a time](#one-release-at-a-time)). Each try reads the branch's tip for the heading and pushes without force, so one record commit lands, and the other try loses the race, finds the heading, and writes nothing. Putting runs for a branch in the release's group lost: every run of trunk's CI would wait for every release.

### A branch Cutter previews nothing on

A run for a branch that isn't `trunk`, a release branch, or a package's release branch passes. It writes a notice and a line of the summary that say it previews nothing there and which branches it previews, sets `published` and `record` to `false` and no other output, and asks GitHub for nothing but the settings file, which says which packages' branches it previews.

The reason is the one that makes an unreadable changelog a warning, and it matters more here. The build cop starts the caller's CI on each `bisect/` branch it makes, and the release job is the last job there, so a refusal made every trial's run red whenever its other jobs passed. The build cop runs a red trial's run again before it judges the trial ([A trial's failed run](build-cop.md#a-trials-failed-run)), so a bisection spent reruns on a failure that no commit caused. A caller that runs its CI on feature branches got a red release job for each ([setdef/Cutter#55](https://github.com/setdef/Cutter/issues/55)).

What stops a run is asked before what passes it: an event but `push` and `workflow_dispatch`, a tag by any event but `push`, and a `packages` input or a settings file Cutter can't read, which is the caller's mistake on every run and would otherwise stay hidden until the run for a tag. Only a branch can be previewed nowhere, so a tag never gets the notice. The options weighed:

- **Pass with a notice, and ask GitHub for nothing but the settings file,** chosen. A reader who opens a trial's run learns why its summary is empty, and the run costs one request.
- **Keep stopping the run.** Lost: it turns red every run of a caller's CI on a branch nobody meant to release from.
- **Preview the branch as for trunk, and say the version can't be released there.** Lost: nobody tags from a trial's or a feature branch, so the preview would answer a question nobody asked, read the changelog and tags on each run, and warn of a changelog it can't read.
- **Skip the job with an `if:` in `release.yml`, or in each caller's job.** Lost: the branch rule, which reads each package's prefix from the input, would be restated as an expression. GitHub also skips each job that needs a skipped job, unless its `if:` says otherwise, so a caller's later jobs would behave differently on such a branch than on a tag.
- **A warning instead of a notice.** Lost: nothing is wrong with the run, and a warning shows on the run's page as one.

A run for a tag is outside the choice. Whoever pushes a tag asks for a release, so a tag Cutter can't release stops the run, at the branch check. A tag by any event but `push` stops, since its release would be made for a run that isn't the one its push started.

## The summary's lines in the log

A caller with several packages reads each package's line of the summary to pass the version to its tag task, so that the tag and Cutter's computation can't disagree ([setdef/Cutter#74](https://github.com/setdef/Cutter/issues/74)). The summary is on the run's page alone: `gh run view --log` doesn't show it, and the REST API has no endpoint for it. Checked on 2026-12-03 against GitHub's documentation, the schema of a workflow job in the REST API has a name, status, conclusion, and steps with times, and no outputs.

So the release step writes each summary line to standard output too, in the same order and words. The record and carry steps write to the summary alone: their lines are no part of the promise, and a second source of lines would give a script lines to tell apart. The options weighed:

- **The summary's lines on standard output,** chosen. `gh run view --log` gives the job's log, so a script reads what the summary shows without a new format, for every run, a run for a tag included, and the workflow gains no output, input, or step.
- **A job output that maps each tag prefix to its version and commit, as JSON.** Lost: a job's outputs are readable only inside the run, and the REST API's job holds none. A later job of the run has `version`, `commit`, and `tag`, which hold one release ([Several packages in one repository](#several-packages-in-one-repository)).
- **A notice annotation for each line.** Lost: GitHub's REST documentation for the checks API says that GitHub Actions are limited to 10 warning annotations and 10 error annotations per step, and says nothing of a limit on notices, so a repository with many packages could lose lines to a limit nothing documents. A warning or an error for a line that is no problem would also show as one.
- **A file of the job, as an artifact.** Lost: a script would need the artifacts as well as the log, for text the log holds already, and a caller's merge of artifacts with a pattern of `*` would take the file ([Traps](#traps)).

GitHub's runner reads a line of the log as a workflow command when it starts, after whitespace, with `::`, and reads the older `##[` anywhere in a line. A summary line may hold names from the caller's repository, as the path of a changelog begins the line that says it doesn't exist, and a name that begins `::error::` would make the runner act on it, as an annotation or a mask. [CONTRIBUTING.md's Security section](../../../CONTRIBUTING.md#security) treats every line of output from a calling repository as untrusted. The options weighed:

- **Pause the runner's commands around a line that could start one, with `::stop-commands::` and a token made for that line,** chosen. The words stay as they are, the mechanism GitHub documents does the work, and an ordinary line gets no wrapper. The token is random for each line, as GitHub's documentation requires, so the line can't hold it. The runner prints the two commands in the log, and adds a token of more than six characters to its secret masker.
- **Escape the line as a workflow command's message is, with `%0A` and the others.** Lost: the log would hold other words than the summary, for a script to decode.
- **A character before `::`, such as a space or a zero-width character.** Lost for the same reason, and the runner trims whitespace before it looks for `::`.
- **Refuse to write such a line.** Lost: the line is the preview, and a script with no line for a package can't tell why.

The pause, the line, and the resume go to standard output in one write, so nothing comes between them. The test for a line that could start a command follows the runner's source: it trims the start of a line before it looks for `::`, and searches the whole line for `##[`. It also takes `\r` for the end of a line, as the runner may, since a needless pause costs only two lines.

## Releasing a commit with no tag pushed

A run for `trunk` or a release branch that passed has built and tested the commit it previews, so it releases that commit itself, with no tag pushed and no second CI run, when the changelog calls for a version ([setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54)). The requirement is the Tao's: routine work needs no person, and a project nobody tags piles up unreleased commits. 1.0.0 stays a person's tag, since the version rules never pick it.

### How the build learns the version

A caller's build writes the version into what it builds, and a run with no tag has no tag to read it from. The version must be known before the build, in the same run, while `release.yml` keeps one job, the last, and nothing is left for a caller to keep in step by hand. The options weighed:

- **A second reusable workflow, `version.yml`, whose job runs early and outputs the version,** chosen. It asks the rules a run for a branch previews with, so the two jobs can't disagree, and on a run for a tag it outputs the tag's version with no request but the settings file's, so a build stamps from one place on every run. It costs a caller a job, two `needs:`, and a stamp step. The jobs check is unchanged, since the version job has passed before the release job asks, and ADR 0002 holds, since the job checks out Cutter at `job.workflow_sha`.
- **A composite action that the caller's build job runs as a step.** Lost: `ruby/setup-ruby` inside it would change the Ruby of the caller's build job, a matrix would run it once per job and per operating system where Cutter supports Linux alone, and it can't hand its answer to the release job.
- **The caller's build reads the changelog itself.** Lost: every caller would keep a copy of the version rules, and the copies drift, which the Tao says Cutter exists to end.
- **The release job renames or restamps the files.** Lost: a new name changes no file's contents, and a restamp is a rebuild that no test ran beside, which ADR 0012's driver rules out.
- **The early job pushes the tag, and the release job releases from it as for a pushed tag.** Lost: it tags a commit before its tests pass, which uses the version up on an unproven commit when a job fails.
- **An input that says the caller's tree already carries the version.** Lost: only projects that raise their version file with the changelog entry could release this way.

### The record of what the build was told

The version job keeps a record of what it told the build, in an artifact named `cutter-version`: the tag it named, Cutter's commit, and the changelog and packages it read ([The settings file](#the-settings-file)). The release step holds the release unless the record has the tag it would release, from the same commit of Cutter, with the same changelog and packages. The pins and the inputs are the caller's to keep in step, so drift becomes a warning instead of a release whose files carry another version, and a tag pushed between the two jobs is held the same way. The options weighed for the hand-off:

- **An artifact of the run,** chosen. The release job downloads it as it downloads the caller's, with its `actions: write`, and the caller wires nothing.
- **The version job's outputs passed to `release.yml` as an input.** Lost: the caller would wire one job's outputs into another's inputs, by hand.
- **No hand-off: the release step recomputes and trusts the build.** Lost: nothing would catch pins of different commits, or a tag pushed between the jobs.

The release job can't look inside the caller's files, so a build that ignores `version` still publishes files of another version under the release's name. The how-to warns of it, since nothing in Cutter can.

### What holds a release back

A run releases its commit only when `release-without-tag` is `true`, the run previews one project, and a tag of the previewed version could be released from the commit. One run's outputs and record step hold one release, so with several packages a run for trunk releases none, and says so in a notice.

The holds are asked cheapest first, each only once those before it passed: the version job's record; a tag on a later commit, or another tag on this commit; a release GitHub has published already, which is recorded or done; the run's other jobs and the artifact, as a run for a tag checks them; and last, whether a tag can be made.

A hold is a notice for what is nobody's fault, a warning for what a person should put right, or a line of the summary alone, and the job succeeds for each, since nobody asked for this release. The run then finishes an older release ([Finishing a release on a later run](#finishing-a-release-on-a-later-run)).

The options weighed for runs that end out of order:

- **No release when a tag of the project is on a commit after this one,** chosen. It asks the compare endpoint only about tags of a version above the release before the commit, one request each until one is after it, so a run with no newer tag asks nothing. Any tag counts, released or not, since its version is used up either way.
- **Only a published release counts.** Lost: a tag whose run stopped holds its version, and the older commit would release below it.
- **Release anyway.** Lost: the older commit's release, published after the newer one, would be the latest with a lower version, and notes from before the newer release.

### Making the tag

Cutter makes the tag object with the run's token, then its reference: with the run's token where the commit's workflow files are the default branch's, and with the App's where they differ, since GitHub refused the run's token only the reference there ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)). Without an App, the release is held with a notice, and a later commit's run whose workflow files are the default branch's releases the changes. On a release branch every run may hold its release that way, as the reference says.

The tag looks as a pushed one does: annotated, with its name as its message, as the guide's `git tag -a v0.4.0 -m "v0.4.0"` makes it, and `github-actions[bot]` as its tagger, as on the record commit. So the tag, the release's title and notes, the record, and the outputs, with `published` and `record` `true`, look to a caller as for a pushed tag. A tag on the commit already, as after a rerun, is used, not made.

GitHub starts the caller's workflows for a tag an App's token made, so a run for the tag follows the release. Its release job waits in the release's concurrency group, finds the release finished right after the name check, and ends with a notice ([A finished release](#a-finished-release)).

### The input

`release-without-tag` is a boolean, `true` by default, since releasing with no person is the point; `false` keeps releases to pushed tags. The names weighed: `release-without-tag`, chosen, which says what `false` turns off in the caller's terms; `release-from-trunk`, which leaves out release branches; `auto-release`, whose `auto` says nothing of what is automatic; and `tag-only`, a negative whose `true` turns the feature off. Without the version job, the default releases nothing and says how to add the job, so a caller that changes only its pin gets no release it didn't ask for.

## Several packages in one repository

A repository may hold several packages, such as one gem for each of several libraries, each with a tag prefix, a changelog, and versions no other package shares. The `packages` input lists them, one line each: the tag prefix, such as `ferro-url/`, and the changelog's path, or the settings file's `packages` list does ([The settings file](#the-settings-file)). A run finds the package its tag is of, and every part of a release that reads tags or a changelog asks that package, so its checks, version, notes, record, and outputs concern it alone.

- **No input is one project,** whose changelog is the `changelog` input and whose tags are `v` tags, through the same code with the same answers.
- **A tag goes to the package of the longest prefix it starts with,** so a package named `a/b/` keeps its tags from one named `a/`. A tag with no prefix stops at the name check, with a message that lists the prefixes, which keeps the order of the checks: nothing is asked of GitHub before the token check. Refusing such a tag before the checks lost for that reason.
- **The input is checked before the branch,** after the event, on every run, since an input that gives a prefix twice, or a line with no changelog, is the caller's mistake on every run. A prefix holds only letters, digits, `.`, `_`, `-`, and `@`, in parts between slashes that don't start with a period, with at least one letter or digit, since a package's release is titled with its prefix. The tag's name goes into the paths of API requests, as in `git/ref/tags/` and `releases/tags/`, so nothing in it may change a path's meaning. A slash may stay as it is: on 2026-12-01, GitHub's API answered `releases/tags/storage/v1.71.1` and `git/ref/tags/storage/v1.71.1` of the public repository googleapis/google-cloud-go with that release and that tag's ref, for an authenticated request, and `releases/tags/storage%2Fv1.71.1` with the same release.
- **A package's release is titled with its name:** its prefix without the characters at its end that aren't letters or digits, such as `ferro-url` for `ferro-url/`. One `title` input can't title every package's releases, so it titles a project's alone.
- **The record step finds the package again from the tag,** as it finds the branch again ([On a release branch](#on-a-release-branch)), rather than taking it from an output of the release step, and writes the record into that package's changelog alone.
- **The `record-command`'s contract is four variables:** `CUTTER_VERSION`, `CUTTER_PREVIOUS_VERSION`, `CUTTER_CHANGELOG`, the path of the changelog the release is recorded in, and, for a package's release, `CUTTER_TAG_PREFIX`, so one command can raise the version files of whichever package was released. Any other variable whose name starts with `CUTTER_` is Cutter's, and may change in any release. The command gets `CUTTER_CHANGELOG` from the package it records, never from the step's environment, where GitHub sets the same name, from `release.yml`, for the step to read the input. The step's `CUTTER_PACKAGES`, `CUTTER_RECORD_COMMAND`, and `CUTTER_WORKFLOW_REF` reach the command through that environment and stay out of the contract: they are the step's inputs to Cutter's code, and a documented variable is a promise to every caller.
- **A run for a branch previews each package,** in the input's order, one summary line apiece, with a warning for each changelog it can't read; a run for a package's release branch previews that package alone. One output can't hold several releases, so `commit`, `version`, and `tag` stay empty for two or more packages, and hold the release for one. Outputs as JSON, one entry for each package, lost: what the outputs hold would change with the input, and no caller has needed it.

## Which jobs count

The jobs check lists the run's jobs with `filter=latest` and leaves out exactly one: the job whose `id` is the release job's `job.check_run_id`. Every other job counts, whatever its name, and passes only with the conclusion `success`.

No rule by name works. GitHub lists the release job under the caller's job name, a slash, and the called job's name, as `release / release`, and a caller's job may carry that name, so a rule by name could leave out a job of the caller's.

A job that needs the release job isn't listed yet, because GitHub creates it only once the release job has finished, so the `announce` job in the reference's examples doesn't count, and needn't. A job that runs beside the release job, because the caller left it out of `needs:`, is `in_progress` with no conclusion, so it stops the release. That is the rule the reference gives callers: every other job goes in the release job's `needs:`.

A repository of several packages keeps the rule exact by calling the release workflow from one job, with every package in its `packages` input, so a run has one release job, and a failed or skipped job of any kind still stops the release. A caller of one project sets no new input. The shapes weighed:

- **One job, with every package in one input,** chosen. The jobs check stays as it is, Cutter sees every prefix and can stop a tag with none of them, and a run costs one runner.
- **A job for each package.** Lost: in a run for one package's tag, every other package's job runs too. If it stops, the release stops; if it passes without releasing, a tag of an unknown prefix passes every job; if the caller's `if:` skips it, the jobs check counts it as failed, and leaving skipped jobs out would let a skipped test job through.
- **A job for each package, each needing the one before.** The jobs check holds, since a needed job has finished. Lost: no job sees every prefix, so a tag of an unknown prefix passes; each job takes a runner in turn; and the order is a fact each caller keeps right by hand.
- **A separate workflow for each package's tags.** The jobs check holds. Lost: it must test and build its package again, apart from the CI run that tested the commit, which ADR 0012 rules out.

The facts behind these rules come from probe runs recorded in [setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2) and [setdef/Cutter#3](https://github.com/setdef/Cutter/issues/3), on GitHub-hosted runners in a public repository:

- In a called workflow's job, `job.check_run_id` equals that job's `id` in the run's job list.
- The list includes the job that asks, as `in_progress`, and lists a called workflow's job under the calling job's name, ` / `, and the called job's name.
- A job not yet started is `queued`, a job held by a concurrency group `pending`, and a job whose `if:` was false `completed` and `skipped`.
- After a rerun of failed jobs, `filter=latest` lists each job once, on the latest attempt: the rerun jobs with their new conclusions, and the jobs that had passed copied with their old ones. `filter=all` lists every attempt.
- In a public repository the endpoint answered with no permissions at all. GitHub's docs give `actions: read` as the permission it needs in a private one, which the caller's `actions: write` covers.

## The release before a tagged commit

The version and the notes each compare the tagged commit with the release before it, and they count that release differently. Both look only at the project's tags on commits that come before the tagged commit in its history. A tag on the tagged commit itself comes before it in no history, so a tag pushed again with the right version follows the same release the wrong one would have.

- **For the version,** it is the highest such tag, whether or not GitHub has a release of it. A tag never moves, so once a run for `v0.4.0` has stopped, `0.4.0` is used up: the next release is another version, and nobody has to delete the tag.
- **For what's new,** it is the highest such tag that GitHub has published a release of. When a run for `v0.4.0` stops, its entries were never published, so they must not vanish from the next release's notes.

Both are found by sorting the tags by version, highest first, and asking the compare endpoint whether each comes before the commit, until one does. Each answer is remembered, so the second search repeats no request.

A project's tags are `v` and a version. A package's are its prefix, `v`, and a version, such as `ferro-url/v0.3.0`, and its history holds no other package's tags and no `v` tag: two packages at one commit can release different versions, or one can release and the other not, so another package's tag says nothing of this one's last release.

Cutter never picks 1.0.0, so the version check also accepts `1.0.0` after a `0.X.Y` release: that tag is a person's choice, and a tag ruleset, not Cutter, limits who may push it.

## What a release listed

What a release listed is the set of entries under `## [Unreleased]` in the changelog at its tagged commit. The new entries at a commit depend on whether its changelog already has the earlier release's record. A level-2 heading `## [X.Y.Z]`, with or without a date, for the earlier published release means the record commit has moved that release's entries under it, so every entry under `## [Unreleased]` is new. Without the heading, the commit comes before the record commit, and the new entries are those left after taking away, one for one, the entries under `## [Unreleased]` at the earlier release's commit, and the earlier release's entries reworded since: a multiset difference, so two entries of one text here and one there leave one new. An entry of the same text is the same entry, whatever its heading or place.

The heading settles the first case because a record commit empties what a release listed from `## [Unreleased]`: a text found there again was written again, for a later change, and comparing it with the earlier commit would drop it. Before the record commit, `## [Unreleased]` still holds what the release listed, and only the difference is new. An entry moved to another heading stays the same entry. No release's notes are stored anywhere: the tags, the releases, and the changelog's history hold everything.

### An entry reworded after its release

An entry keeps its identity when someone rewords it between the release's tagged commit and its record commit. A run for a commit in between would otherwise count the new words as new and release a version for them alone, as the run for c594a22 released v0.8.0 of Cutter with one of v0.7.0's entries, reworded, as its only note ([setdef/Cutter#99](https://github.com/setdef/Cutter/issues/99)). The record step would leave the reworded entry under `## [Unreleased]`, and the first run after the record would release it again. A reworded entry is released with its release and counts as new for no later one. The record takes it out of `## [Unreleased]`, and the release's dated section keeps the words the release published.

`EntryMatch` holds the rule, and both places that compare entries ask it, the first through `SinceRelease`: what a run counts as new since the release before its commit, and what the record step takes out. Each hands it two listings, the entries the release listed and the entries at a later commit, so the two can't disagree on the same pair of commits.

1. **The same text is the same entry,** one for one.
2. **A released entry that no later entry has the text of is gone,** and only then does the rule compare more. With nothing gone, nothing was reworded.
3. **A diff of the two listings shows what took a gone entry's place.** Each listing is laid out as Keep a Changelog lays out a section, from the reader's entries alone: a blank line, each `###` heading, and a blank line before each run of entries under one heading, then each entry's lines, and a blank line at the end. The lines between two lines the two layouts have in common, on a longest list of such lines, are a block of changes. Blocks that share an entry are one, as an entry reworded on its first and third lines is one entry.
4. **In a block that holds a gone entry, every added entry is a released one reworded,** when the block holds at least as many gone entries as added ones. Two entries reworded side by side, and two entries reworded into one, count as released, and the run says nothing of them.
5. **Where the rule can't tell, the entry counts as released, and the run says so.** A block with fewer gone entries than added ones holds a new entry beside a reworded one, and nothing tells which. A block with more gone entries than added ones has an entry that went with nothing in its place, which may be any added entry elsewhere, moved and reworded, so every added entry in no block of a gone one counts as released too. The release step writes each such entry in the summary: in the preview's line, in the reason after `Nothing to release:`, and, once it publishes a release, in a warning and a line after `Published the release`. The record step takes them out of `## [Unreleased]` with the release's entries, and writes a warning and a line of the summary that say to add again any that is new, since the dated section holds only the release's words.

The project's architect chose which way rule 5 errs, for this reason: a bogus version can't be taken back, since a published version stays used up and people install it, while an entry a run missed is listed again by hand. A missed entry costs a person a line of the changelog; a bogus version costs the project's users a release that changes nothing.

An entry reworded under another heading is rule 4's case: a heading's lines belong to no entry, so the reworded entry's lines still take the released entry's place, whatever heading comes before them. An entry both reworded and moved is rule 5's: the diff sees it go from one place and a new entry come at another. The version and the notes come from the tagged commit's entries, so a reworded entry's new heading changes neither.

The options weighed for where the diff comes from, against ADR 0002, [The caller's repository, through the API until the record](#the-callers-repository-through-the-api-until-the-record), and that the two steps must not disagree:

- **A diff in Cutter's Ruby of the two listings, laid out from the reader's entries,** chosen. Both steps have both listings already: the release step reads the changelog at both commits through the contents endpoint, and the record step has the tagged commit's entries and the branch's tip in its checkout. It costs no request and no fetch, has no limit but the time a longest common list of lines takes, which grows with the product of the two listings' lines and is spent only when an entry is gone, and both steps call one function on the same kind of input. It compares what the rule compares, the reader's entries, so a comment, a fenced code block, or spacing changed beside an entry makes no block. Ruby 4.0's standard library has no diff, and ADR 0002 rules out a gem such as diff-lcs at run time, so the diff is Cutter's: a longest common list of lines from the classic table, and the blocks between its lines, in nine classes of about 290 lines with their blank lines.
- **The compare endpoint's patch in the release step, and `git diff` in the record step's checkout.** Lost: GitHub's server and the runner's git make two diffs, with their own settings, that the two steps could read differently; the record step's checkout holds the branch's tip at depth 1, so each try would fetch the tagged commit too; and a patch is of the file's lines, which a second reader would have to map to entries, comments and code blocks included. GitHub's REST documentation for comparing two commits says that "the list of changed files is only shown on the first page of results, and it includes up to 300 changed files for the entire comparison" (checked on 2026-12-04), so a changelog past the 300th changed file has no patch, and the rule would have to count every entry as released there.
- **The compare endpoint's patch in both steps.** Lost: the same limit, a request for every try of the record step, and the patch's lines mapped to entries.
- **Similar words, measured between a gone entry and each added one.** Lost: a measure of similarity guesses where the diff shows a place, and a wrong guess counts a reworded entry as new, which is the bogus version rule 5 exists to prevent.

The changelog at the tagged commit is read strictly, and at the earlier release's commit leniently. A release made before the project used Cutter may have had no changelog, or no `## [Unreleased]` heading; every entry then counts as new, rather than every later run stopping on a file nobody can change.

## The changelog reader

The reader is written for Cutter, because it needs one section of one format. A full CommonMark parser lost to ADR 0002, which rules out a Markdown gem at run time.

It reads the lines after `## [Unreleased]`, up to the next heading of level 1 or 2; the `###` headings in them; and each list item at the start of a line under a heading, with the lines a Markdown list item takes: indented lines, blank lines between them, and text right after one of its lines. Keep a Changelog's changelog writes entries with all of these. It first strips one UTF-8 byte-order mark from the start of the file, which would otherwise hide a `## [Unreleased]` on the first line.

It hides every line from one that opens `<!--` to the one that closes `-->`, and every line of a fenced code block, with backtick or tilde fences as CommonMark defines them, so no line of either becomes an entry, a heading, or part of one. A comment or fence never closed runs to the end of the file, as in CommonMark, and a heading inside one ends no section. It skips any other text, such as a paragraph or a link's definition. Refusing a paragraph lost: Keep a Changelog's changelog has one under a release's heading.

It refuses a `###` heading that isn't one of Keep a Changelog's six, and an entry before the first heading, with a message that gives the heading. Reading such an entry as a patch lost: it gives a wrong version silently, as a patch release for a `### Breaking` entry, and nothing would warn anyone.

## Writing the record into the changelog

The record is written into the changelog at the branch's tip by a pure function of that text and the release: its tag, the day it was published, the entries its tagged commit listed, and the repository's page for the links. Its tests run in memory.

It finds the section, its entries, and its hidden lines with the reader's code, so the two agree on which lines are entries and what each entry's text is, and edits the lines in place, so every line it doesn't take away stays as it was, comments and code blocks included. Rebuilding `## [Unreleased]` from the entries lost: it would drop the paragraphs, comments, and link definitions the reader skips.

- **Entries go by their text,** one for one, as many times as the tagged commit listed that text, so an entry written again after the tag stays, and after the record `## [Unreleased]` holds none of what the release listed ([What a release listed](#what-a-release-listed)). An entry reworded since the tag goes too, and so does an entry that [the rule for a reworded entry](#an-entry-reworded-after-its-release) can't tell from one, with a warning that quotes its first line. With an entry go the blank and indented lines after it, up to the next line at the margin, since an indented line is still part of a list item. A `###` heading goes when nothing at all is left under it, not even a comment.
- **The dated section holds the release's notes:** the tagged commit's entries that are new since the published release before it, written as the notes write them, not as the lines at the tip. An entry moved by hand since the tag still gets into the section, once. The entries that leave `## [Unreleased]` are all those the tagged commit listed, new or not. The two differ when the tagged commit comes before the earlier release's record, as every commit of a release branch cut from a tag does: `## [Unreleased]` on `release/1.0` still lists 1.0.0's entries, which belong in no section of 1.0.1's, and which must leave, or the next release from the branch would count them as new.
- **The footer is the run of blank lines and link definitions at the end of the file.** The dated section goes before it, even when `## [Unreleased]` is the only section and the footer is in it. The `[Unreleased]` link keeps its label's case, since Keep a Changelog writes it as `[unreleased]`. Without one, both links go before the first link of a version, as Keep a Changelog orders them.
- **The text keeps its form:** its line ending, LF or CRLF; a byte-order mark; a line ending at the end, or none. Between the parts it writes, it puts one blank line.

## The settings file

A project keeps the settings the version and release workflows share in `.config/cutter.yml`, so that no input is given twice in step, as `changelog` and `packages` had to be ([setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)). Each step asks `Settings.read` once, after the event's checks and the token's, and every part of the step then asks a settings object, which `StepEnv` carries beside the step's environment: `InputSettings` without the file, or with a file that holds none of the settings, and `FileSettings` with a file that holds one. So the source changes in one place, and no part downstream asks which it read.

- **The backport policy is the `backports` mapping, which replaces no input** ([The backport policy](#the-backport-policy)), so it is no key of the release and version workflows: a file of it alone leaves them on their inputs, and `InputSettings` holds the file's policy beside them. The schema says what `SettingsCheck` says of it, but for one thing: json_schemer raises `FloatDomainError` for a number that isn't finite where the schema wants an integer, so the table of files holds no rule whose N is `.inf` or `.nan`, and Cutter's own tests refuse those.
- **The keys are the names of the inputs they replace,** at the file's top level: `changelog`, `packages`, `record-command`, `title`, and `release-without-tag`. `packages` is a list of mappings with the keys `prefix` and `changelog`, in place of the input's lines, and the input's rules for a prefix and a path hold unchanged: `TagPrefix` and `FilePath` hold each rule once for both sources. A caller who moves an input into the file renames nothing, and a reader of the reference meets one name for one setting.
- **The file is read at the commit the run is for, through the contents endpoint,** as the changelog is, since the release job reads the caller's repository only through the API until the record ([The caller's repository, through the API until the record](#the-callers-repository-through-the-api-until-the-record)). The path is fixed, at the repository's root, so no input gives it. Each step reads it again, a request apiece, since the steps are separate processes, and the commit, and so the file, is the same for each.
- **With the file, every setting comes from it alone,** and the inputs are ignored. GitHub hands a called workflow an input's default when the caller gave none, so Cutter can't tell a given input from a default, and can't report a conflict. A key the file leaves out takes the input's documented default, not the input's value, so the file alone says what a run does. Without the file, the inputs work as before.
- **A file with none of the five keys leaves the steps on their inputs.** `Settings.read` takes the file only when `FileSettings#release?` finds one of `changelog`, `packages`, `record-command`, `title`, and `release-without-tag` in it, and otherwise reads the inputs, as with no file. Cutter can't tell a given input from its default for one key, but a file with none of the five keys says nothing of these steps, so taking the inputs then is unambiguous, and a project that moved only its build cop settings into the file keeps reading what it read before. A file Cutter can't use still stops the run, whatever keys it holds, since `Settings.file` gives `UnusableSettings` first. The build cop's rule for a file with no `build-cop` mapping is the same rule, for its three keys. The options weighed:
  - **Taking the five from the file whenever the file exists,** lost: a file that held only a `build-cop` mapping put both workflows on their defaults, and a project that gave `changelog: docs/CHANGELOG.md` in `with:` read `CHANGELOG.md`, with no warning.
  - **Taking the file only when it holds one of the five keys,** chosen.
  - **Nesting the five keys under a `release:` mapping,** which would make the mapping's presence the test, lost: it would break the layout 0.4.9 released, where the keys sit at the top level, so every project with a file would have to rewrite it.
  - **Reporting a conflict between an input and the file,** lost, as above: Cutter can't tell a given input from its default.
- **The five inputs and `record-command` are deprecated, and a later major version removes them** ([setdef/Cutter#104](https://github.com/setdef/Cutter/issues/104)). Two sources for one setting leave a project's behavior to depend on which of them a run reads, and Cutter can't report a conflict between them, since it can't tell a given input from a default. The file is one source, for both workflows, and `cutter init` moves a project's inputs into it. `record-command` is the caller's code, run after the release to raise version files, and `version-files` keeps them in step before the tag with no code of the caller's ([Version files](#version-files)). A run says so in notices and changes nothing else. The release step writes them, once for the run, from `Deprecations`, and no other step does. The options weighed for the step:
  - **The release step,** chosen. It reads all five settings in every run, as a run for a tag, for a branch, and for a branch it previews nothing on, and it is the step whose summary lines reach the log ([The summary's lines in the log](#the-summarys-lines-in-the-log)), so a script reads the notice where it reads the rest. Its job runs once in a caller's run, so the notice does too. Its environment gains `CUTTER_RECORD_COMMAND`, which only the record step had.
  - **The version step,** lost: it holds `changelog` and `packages` alone, so it couldn't tell that `title`, `record-command`, or `release-without-tag` was given, and its summary lines aren't in the log.
  - **The record step or the carry step,** lost: the record step runs only after a release and the carry step only for a published release or a release line's run, so most runs would say nothing.
  - **Every step,** lost: a caller would read one notice up to four times in a run.
- **Cutter reads the file as YAML, with Psych's `safe_load` as Ruby ships it, and puts no rule of its own on the YAML.** `SettingsYaml` gives the text to `Psych.safe_load` with its defaults and gives the data Psych returns to the settings check. A YAML file is read as YAML, so Cutter does what Psych does: it reads YAML 1.1, where `yes` and `on` are `true`, `1:30` is 5400, and `0o17` and `1e3` are strings, which YAML 1.2, as an editor that checks the file against the published schema reads it, reads otherwise; a file of several documents gives its first; the last of a key given twice wins; a merge key `<<` merges; and a tag that `safe_load` permits applies.
- **What `safe_load` refuses by default, Cutter reports in Psych's words,** because the file is from the caller's repository and is untrusted: a syntax error, in libyaml's words with its line and column; an alias; a class `safe_load` doesn't permit, such as the Date of a plain `2027-06-30` and the Symbol of `:invoice`, which a person quotes to make a string. For some tags and for nesting too deep for it, `safe_load` raises an `ArgumentError` or a `SystemStackError` where it might refuse with a `Psych::Exception`, as for `!!float x` and for thousands of nested lists, so `SettingsYaml` rescues `StandardError` and `SystemStackError` too: a file from a caller must never end a run with a backtrace. A message may hold what Psych's words hold of the file, such as the name of a class or a tag's value. A file over 64 KiB is refused before it is parsed, which bounds what Psych reads and is a limit on the input, not a change to YAML. The settings check judges the data Psych returns: which keys exist and each value's type and rules, with a key that is no string a key that is no setting; a key past 64 characters, which can only be one that is no setting, is cut to its first 64, quoted, and marked `...`, so that one key can't put most of the file in the log.
- **Settings Cutter can't use are no settings.** `Settings.read` gives `UnusableSettings` for a file Cutter can't use, or a `packages` input it can't read, and that value answers only why. Each step asks which it got before it builds a `StepEnv`, and Steep refuses a step that asks it for a setting. A settings object that held the defaults beside a problem lost: a step that forgot to check the problem would have run on the defaults, with no error to say so. The build cop follows the same pattern: `BuildCop::Inputs#reading` gives `UnusableSettings` for a file Cutter can't use, or for a `days` input it can't read, and each of its jobs asks which it got before it asks for a setting.
- **A file Cutter can't use is handled as a `packages` input it can't read:** an error annotation and a line of the summary, `published` and `record` set to `false` in the release step, no issue, and a failed step, in a run for a tag, for a branch, a branch it previews nothing on included, and in the version job, which writes no record. The record and carry steps never meet one, since they run only after the release step succeeds, and the same commit gives them the same file; they handle it as each handles any other problem.
- **The version job's record holds the changelog and packages it read,** whatever their source, the packages in the input's form, so the release step compares what the two jobs read as it compared their inputs. A version job that couldn't read its settings, for a failed request or a missing token, records none, and the release step skips that comparison, so its warning says the build was told no version, not that the settings differ.
- **A token comes before the file.** A run with no token stops, or for the version job warns, before it asks for the file, so a run for a branch Cutter previews nothing on needs one too, and the version job's run for a tag makes one request where it made none. The workflows always hand the step `github.token`, so only the tests meet the case.

The run-time check is Ruby with the standard library alone, by ADR 0002. `schema/cutter.schema.json` publishes the same rules as a JSON Schema, draft 2020-12, for editors. The tests hold the two to agree on one table of files, each judged by both, with json_schemer, a development gem, reading the schema's patterns as ECMA-262 does. json_schemer judges the value Psych returns, the data the settings check judges, so the table holds the schema to what Cutter checks. Where YAML 1.1 and an editor's YAML 1.2 read a plain value differently, the editor judges the file by its own reading, which the table can't show; the reference says so and says to quote such a value, and no code handles it. The table has a row for each kind of plain value that Psych reads as a boolean, a number, or a string where YAML 1.2 reads another, such as `yes`, `0o17`, and `1:30`, under a setting that takes a string and one that takes a boolean. JSON Schema can't say that one key of a list's items is unique, so a prefix given twice is the one rule the schema leaves to Cutter.

The options weighed for the validator in the tests, by what each can do and its quality:

- **json_schemer,** chosen. Pure Ruby, so it runs on every system CI tests, on any Ruby; it reads draft 2020-12, and passes the official test suite for it. It reads a `pattern` as Ruby does unless told to read it as ECMA-262, which the test tells it, and a test whose table holds a prefix with a line break catches the difference.
- **jsonschema_rs.** Lost: it passes the same suite, but it is a native extension built per platform and Ruby version, the lockfile lists platforms it builds nothing for, and on those Bundler would compile it from source, with a Rust toolchain.
- **json-schema.** Lost: it reads drafts up to 6.
- **json_schema.** Lost: it reads draft 4 alone.

The options weighed for reading the file's values:

- **Psych's `safe_load` as Ruby ships it,** chosen. [Reuse before you build](../../../CONTRIBUTING.md#writing-code) and "Code is a liability" ask for the reliable code that exists, and Ruby's standard library has a YAML reader, which Cutter already needs to parse a workflow. A YAML file is read as YAML, not as YAML with Cutter's rules, so a caller who knows what Psych does with YAML knows what Cutter does, and no rule of Cutter's needs a test, a document, and an agreement with the schema. What it costs is that a plain value reads as YAML 1.1 reads it, which an editor's YAML 1.2 doesn't, and that a plain date or symbol is refused; the reference says to quote such a value.
- **A YAML 1.2 resolver of Cutter's own,** lost. It reads a value as an editor shows it, but it is part of a parser written by hand, which "Reuse before you build" asks a project not to write when a reader exists, and its regular expressions were copied from the specification without permission.
- **Another gem's YAML 1.2 reader,** lost: [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md) runs Cutter's Ruby with the standard library alone.
- **Refusing YAML that Psych accepts,** such as a tag, a second document, a key given twice, a merge key, and nesting past a limit, lost. Each refusal is Cutter's opinion on top of YAML, a rule of its own to write, test, and document, and a file that other tools read as YAML would stop every run.
- **`safe_load` with `permitted_classes` for Date,** lost: a date in `end-of-life` would read without quotes, but the permitted class is a rule beside `safe_load`'s defaults, and Cutter would then hold a Date where its check expects a string.

The options weighed for an empty file: reading it as `{}`, which would silently take every default, lost to refusing it, which tells a caller who emptied the file that it holds nothing, and agrees with the schema, which a document of `null` fails.

## The caller's repository, through the API until the record

Until a release is published, the release job reads the caller's repository only through GitHub's API: the tags, the compare endpoint for history, and the contents endpoint for the changelog, [the settings file](#the-settings-file), and the declared [version files](#version-files). It runs none of the caller's code, so nothing the caller committed can run with the token while the checks decide. The release step checks out a branch's tip only to write a [version commit](#the-version-commit), in which git writes the declared lines and Cutter runs nothing of the caller's. The record step, after the release is published, checks out a branch: the one the tag is on, and trunk too for a tag on a release branch. The only code of the caller's it runs is the `record-command`, which the reference documents as the caller's code ([The record commit](#the-record-commit)).

The adapter follows a `next` link from GitHub's `Link` header only when its scheme, host, and port are those of `GITHUB_API_URL`. Every request carries the token, so a link to another host would hand it over; such a link stops the run with an error that gives the address. The upload URL GitHub gives for a release is on another host, `uploads.github.com`, and isn't a `Link` header, so this rule doesn't cover it.

A path from the caller, the `changelog` input, goes into the contents URL part by part, each part percent-encoded. A part that is empty, `.`, or `..` is refused, since resolving it would send the request, with the token, to another part of GitHub's API.

Cutter tells a file from a folder by the media type GitHub answers with. It asks the contents endpoint for `application/vnd.github.raw+json`, and reads the body as the file's bytes only when the answer's `content-type` starts with `application/vnd.github.raw`. Checked against this repository on GitHub's API on 2026-11-28, unauthenticated, with `X-GitHub-Api-Version: 2022-11-28`, GitHub answered a request for `CHANGELOG.md` with 200 and `content-type: application/vnd.github.raw+json; charset=utf-8`, and a request for the folder `docs` with 200 and `content-type: application/json; charset=utf-8`. Cutter reads the second as no file.

## Publishing through a draft

Once every check has passed, the run deletes each draft of the tag that an earlier run left, creates a draft of the existing tag with the title and notes and no target commit, uploads the artifact's files and then `SHA256SUMS`, and publishes the draft.

- **No target commit,** because GitHub refuses one from the run's token when the target commit changes a workflow file compared with the default branch, which is the problem ADR 0012 solves.
- **A draft,** because nobody sees a release without its files and notes, and because a repository whose published releases GitHub keeps immutable can still take files on a draft. `gh release create` does the same when it creates a release with files.
- **`SHA256SUMS` last,** because GitHub may store a file under another name than the one it was sent under (it renames a name with special characters, or a leading or trailing period), and only its answer to each upload gives the stored name. The checksums must list the stored names, or `sha256sum --check` fails on the files as people download them.
- **Stale drafts are deleted first.** GitHub's endpoint for a release by tag finds only a published release, so the recorded-release check can't see a draft; only the list of the repository's releases holds drafts, and only for a token with push access. The list costs one request for each hundred releases. A draft is deleted by its ID, which the run gives on standard error.
- **A failed upload or publish deletes the run's draft,** as far as it can, so the next run needs no cleanup, and the message says whether the release was published. A publish request that got no answer is the exception: the release may be published, and deleting a published release by its ID would undo the run, so nothing is deleted, the message says the release may be published, and the next run finds it if it was and deletes the draft if it wasn't.
- **A name with a newline or a backslash is refused** before any upload, since `sha256sum` writes such a name in an escaped form these lines don't use. Refusing is simpler than escaping, and no release file needs such a name.

A symbolic link in the artifact stops the run before anything follows it, since it could point outside the artifact's folder and publish a file the caller never meant to.

The adapter makes no retries. Each request has a time limit, 10 seconds to connect and 60 for each read and write, and writes its method and URL to standard error first. A failed request ends the run with a message to run the job again.

## A release with no files

A project that people install from its git tag builds nothing to publish, and GitHub attaches the tagged tree to every release as its source code archives ([setdef/Cutter#62](https://github.com/setdef/Cutter/issues/62)). The `artifact` input was required, and a release stopped for an artifact with no file, so such a project had to upload something only to satisfy Cutter. The input is optional and empty by default; empty, the release has its notes and no files, not even `SHA256SUMS`, and goes through the same draft as any release. ADR 0012's driver, that a release publishes exactly the files CI built and tested for its commit, holds: CI built none, and the release publishes none.

Three things differ, and nothing else:

- **An empty input means no files and nothing to refuse,** so the artifact check passes and nothing is uploaded. The input is the only thing that says there is no artifact, so the choice sits where the inputs are read, and nothing downstream tests for an empty name.
- **The download step is skipped,** by `inputs.artifact != ''` in its `if:`. `actions/download-artifact` downloads every artifact of the run when its `name` is unspecified, as its `action.yml` says at the commit `release.yml` pins. Cutter doesn't rely on whether an empty `name` counts as unspecified: with no artifact named, nothing reads the step's folder, so it doesn't run.
- **No `SHA256SUMS` is made.** A file that lists no file says nothing, and `sha256sum --check` on it would pass for nothing.

A named artifact that holds no file still stops the run: naming an artifact and uploading nothing is a mistake. Treating an empty artifact as no files lost for that reason: a build that failed to produce its files, whose upload step the caller set to `if-no-files-found: ignore`, would publish a release with no files and no warning.

The options weighed for how the code holds the case:

- **An object of its own for no artifact, beside the one that reads a folder,** chosen. Each part keeps one job.
- **A branch in the artifact for an empty name.** Lost: the artifact would also stand for no folder, with its check and its files each testing for it.
- **No artifact at all in the publication.** Lost: the publication would test for none wherever it reads the artifact, and the type would be optional in the signatures.
- **A second input, such as `files: false`.** Lost: a second way to say there is nothing to publish, beside the input that says what to publish.
- **Publish `SHA256SUMS` with no lines.** Lost: people would download an empty file that `sha256sum --check` passes, for nothing.

## One release at a time

The release job's concurrency group is one name, `cutter-release`, with `cancel-in-progress: false` and `queue: max`, for every run for a tag, and, with `release-without-tag` `true`, for every run for `trunk` or a branch whose name holds `release/`, since such a run may release. Any other run for a branch gets a group named for its run ID, so it never waits for a release, and nothing waits for it. The expression only approximates the branches Cutter releases from, since restating the branch rule there lost ([A branch Cutter previews nothing on](#a-branch-cutter-previews-nothing-on)); a branch it misjudges costs at most a wait.

Without the one group, a release could read the tags and releases while another release changes them. A run for `v0.4.1`, on a commit after `v0.4.0`'s, counts the tag `v0.4.0` for its version but only a published release for its news, so while `v0.4.0` is still publishing, `v0.4.1`'s notes would list `v0.4.0`'s entries again. GitHub's default for a concurrency group lets a newly queued run cancel one already waiting; `queue: max` lets up to 100 wait instead, so a third tag never cancels the second.

## The record commit

After a release is published, the record step of the same job writes the record commit on the branch the tagged commit is on: the dated section in the changelog, and what the caller's `record-command` changes. The step runs when the release step's `record` output is `true`: for a release the run published, a published release whose record trunk's changelog lacks, a recorded release that `stable` lags behind, and, in a run for a branch, a release the run finishes ([Finishing a release on a later run](#finishing-a-release-on-a-later-run)). `published` is `true` only for a release this run published. The record is a step and not a job, because the jobs check is exact only while `release.yml` has one job ([Traps](#traps)).

Each try starts from the branch's tip as it stands, in a fresh checkout, writes the record, runs the command, and pushes without force, as `github-actions[bot]`. A change under `.github/workflows/` stops the record, since the run's token can't push it. A push git refuses because the branch has commits the push lacks is a lost race, and the next try starts from the new tip, up to three in all; any other refusal stops the record. Once a push lands, the step starts the caller's workflow there with `workflow_dispatch`, since GitHub starts no workflow for a push made with the run's token: the workflow in `github.workflow_ref`, whose run is releasing.

### On a release branch

A tag on `release/X.Y` is recorded twice, in two commits with the same message: on the release branch, with the `record-command`, and then on trunk, without it. Trunk's record adds the dated section and the release's link, takes nothing out of `## [Unreleased]`, and leaves the `[Unreleased]` link alone, since the release branch's tag is in no history of trunk's and the link still compares from trunk's last release. Trunk's version files are trunk's, so no command runs there. The dated section goes right after `## [Unreleased]`, as any does, so trunk's changelog lists its releases newest first by date, and `1.0.1` comes above `1.1.0` when it was released later. A package's tag on its release branch, such as `invoice/v1.0.1` on `invoice/release/1.0`, is recorded the same way, in that package's changelog alone.

The release branch goes first because trunk's heading is the sign that a release is recorded. When the release branch's record stops, trunk gets nothing, and a rerun records both. When trunk's record stops after the release branch's landed, a rerun finds the release branch's heading, writes nothing there, and records trunk. A workflow that doesn't start on the release branch stops nothing: its record commit has landed, so trunk is recorded next, and the step warns and succeeds ([A record commit with no CI run](#a-record-commit-with-no-ci-run)).

The record step finds the branch again, with the branch check, for one or two compare requests. Passing it from the release step in an output lost: it adds an output and a variable that only Cutter reads, and the record step would have to trust its value, where asking GitHub can't disagree with the commit's history. A tagged commit on no such branch by then, as when someone deleted the branch, stops the record with the branch check's message.

Both checkouts are in one temporary folder, one after the other, and each fetch starts afresh, so the trunk record sees nothing of the release branch's.

### Making and pushing the commit with git

The record step makes and pushes the commit with `git` on the runner, in a temporary folder: an empty repository, the branch's tip fetched at depth 1, checked out with force, and cleaned, the same on every try, so no try sees what an earlier one left. The options weighed:

- **git from a checkout,** chosen. A try costs no REST request, and the `record-command` needs a working tree of the tip on every try anyway. git finds a lost race as GitHub's server does, against the tip the server advertised. The checkout's tests push to bare repositories in temporary folders and see git's real refusals, and the record step's tests run against an in-memory checkout.
- **The Git Data API:** a blob for each changed file, a tree, a commit, and a ref update without force. Lost: each try still needs the tip on disk for the `record-command`, and fetching a private repository's tip needs git with credentials, or a tarball Cutter would unpack and compare with the command's result file by file, which is code git already is. It costs four requests a try and one per changed file. It would have given the commit GitHub's verified signature ([Traps](#traps)).
- **git with the token in the remote's URL, in an `http.extraHeader`, or in the credentials `actions/checkout` persists.** Lost: each puts the token on a command line or in `.git/config`, which [CONTRIBUTING.md's Security section](../../../CONTRIBUTING.md#security) forbids.

The token reaches git through a file: `https://x-access-token:TOKEN@github.com`, in a new temporary folder only the runner's user can read, with `-c credential.helper= -c credential.helper=store --file=PATH`, so git's store helper reads it and no other helper is asked. The folder is deleted as soon as each fetch or push returns, so it doesn't exist while the `record-command` runs. Neither git's command line, nor its environment, nor the checkout's `.git/config` holds the token. An askpass program lost to the store helper: a script Cutter would write and git would run, to read the same file.

Each fetch and push says on standard error what it is about to do, and gives git `http.lowSpeedLimit` and `http.lowSpeedTime`, so git ends a transfer under 1,000 bytes a second for 60 seconds, as [CONTRIBUTING.md's Security section](../../../CONTRIBUTING.md#security) asks of every network request. The limit covers a transfer that stalls; the time to connect is left to git and curl, since git has no setting for it.

git runs with `GIT_TERMINAL_PROMPT=0`, so it never waits for a password, and `LC_ALL=C`, so its answer to a push is in English. The author and committer go in git's variables, which git takes over every setting. GitHub's documentation says that variables set in an `env` context at the workflow level of a caller are not propagated to the called workflow, and says nothing of a caller's job-level `env`, so nothing here rests on what a caller sets.

The facts the record rests on come from probe run [46113789001](https://github.com/setdef/Cutter/actions/runs/46113789001), on the deleted branch `probe/5-record-push`, on `ubuntu-24.04` with git 2.56.1:

- A fetch at depth 1 and a push with the run's token, through a store helper's file, both worked, and the push started no workflow run.
- With `--porcelain`, git answered each refused push with a line that starts with `!`, then the refs and the reason, separated by tabs. The reason was `[rejected] (non-fast-forward)` for a push behind a commit the clone had, `[rejected] (fetch first)` for a push behind one it lacked, and ``[remote rejected] (refusing to allow a GitHub App to create or update workflow `.github/workflows/probe-5.yml` without `workflows` permission)`` for a push that changed a workflow file.
- The clone's `.git/config` held no credential, and the runner's `/etc/gitconfig` sets only git-lfs's filters.
- GitHub's workflow dispatch endpoint, called with the run's token and `actions: write`, answered 204 and started run [46113800535](https://github.com/setdef/Cutter/actions/runs/46113800535), whose actor was `github-actions[bot]`.

### A record that stops

The release stays published whatever the record does. A record that stops writes its message as a warning and in the step's summary, and the step succeeds. A later run records the release: a run of the job again, which passes the checks and finds the release published with no heading on trunk, or the next run for the branch the tag is on ([Finishing a release on a later run](#finishing-a-release-on-a-later-run)).

A stop that a later run may not meet again ends with `; a later run of the release job records it`: every race lost, a git fetch or push that failed, or a GitHub error before the record commit that may clear, as a 5xx, a rate limit, a request to try again, or no answer. A stop that a later run repeats keeps its message alone, as a `record-command` that failed or changed a workflow file, a changelog on the branch that can't be written, a push or request GitHub refused, a fetch it refused for want of access, or a git command but the fetch and the push that failed; each later run warns again until a person puts the cause right. The reference's [Why a run stops](../../reference/release.md#why-a-run-stops) lists each.

The step succeeds for both kinds, as [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56) requires. The options weighed:

- **A warning, a line of the summary, and success, for every stop,** chosen. Nobody has to act for a stop a later run puts right, and a stop a later run repeats shows as a warning on every run for the branch until a person puts the cause right.
- **A failed step, as before.** Lost: the failure leaves the record to a person who may never see it, as one whose notifications are off, and a later run finishes it anyway.
- **A failed step only for a stop that a later run repeats.** Lost: a red run is no more seen than a warning by a person who doesn't open the run, and every later run for trunk would fail too, for a published release, until the cause is put right.

### A record commit with no CI run

When GitHub doesn't start the caller's workflow on a record commit, the record step doesn't stop: the commit is on its branch, so a rerun would find nothing to do after the name check, or only `stable` to move, and the commit would still have no run. The step writes GitHub's answer as a warning and a line of the summary, with the record commit and that the branch's next run tests it, and succeeds.

The record commit changes the changelog and what the `record-command` changes. The caller's CI runs for every push to the branch, so its next run tests the record commit with the commits after it, as a batch, and the build cop judges that run as any other ([Bisecting](build-cop.md#bisecting)). The options weighed, against [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter), that routine work Cutter can finish later never falls to a person:

- **Warn, succeed, and leave the commit to the branch's next run,** chosen. It needs no state and no request, and a person who reads the run sees which commit no run has tested yet.
- **Fail the step, as before.** Lost: it leaves to a person work the branch's next run does anyway, and a person with notifications off never sees it.
- **Start the workflow on the record commit from a later run of Cutter.** Lost: a later run would have to find a record commit with no run, by listing the branch's runs, for a commit the next run tests anyway, and a run started on a branch tests its tip, not the record commit, once anyone has pushed after it.

## Pages that run ahead of the releases

The user pages are written ahead of the code, as its requirements, and a project that pins a release reads that release's pages. So a part that a page describes before a release has it starts with one line: `Not in v0.2.0 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56).` The version is the newest release whose commit the examples in the pages pin. The line links the issue that builds the part, and in a table row it goes in the row's description. Whoever writes a part ahead of its code adds the line with it.

A release is a tag on a commit that already exists, and the SHA of that commit depends on its content, so the commit can't contain it, and the examples in the pages at the tag still pin the release before it. An example that uses a part of the release fails on that pin, and the line is what warns the reader. The line gives the release before the tagged one, so it stays true at the tag: it says that v0.2.0 and earlier lack the part, and says nothing of v0.2.1, so a reader who pins v0.2.1 doesn't skip a part that v0.2.1 has. Tagging changes no page.

The release of Cutter raises the pins of Cutter's pages. `ci.yml` gives the release workflow `ruby bin/raise-pins` as its `record-command`, so the record commit of each release raises the pin in every example to the release's commit and tag, as [Pinning Cutter](../../reference/README.md#pinning-cutter) says, and the version in that section's commands. The script rewrites a pin of `setdef/Cutter/` in `README.md` and the pages under `docs/`, and never a pin of another project's action. It raises a pin only to a higher version than the one written, so a later run that records an older release, as a rerun does, lowers nothing. It touches no file under `.github/workflows/`, which the record step refuses.

Cutter can't tell which part a release has, so two things stay a person's or an agent's work: after the release, remove the line of every part whose code the tagged commit has, and change the version in every line left to the tagged release's. Until then, an example that uses a part that no release has keeps the pin of the newest release, below the part's line.

The script needs the full SHA of the released commit, which the `record-command`'s four variables don't hold, and the contract doesn't grow for what one project needs. The options weighed:

- **`Cutter::RecordedRelease`, the object the record step asks which release it records,** chosen. The `record-command` inherits the record step's environment, where a run for a tag has `GITHUB_SHA` and a run for a branch has `CUTTER_RECORD_COMMIT`, and `RecordedRelease` is the one place that says which holds the release's commit. The script and the record step can't disagree, and a change to either variable changes the class and the script together. The script runs from the checkout of the branch's tip, so a commit to trunk that renames those variables before the workflow of the release's commit does would stop that release's record with a failed `record-command`; the next run for the branch, which runs the renamed workflow, records it.
- **A new `CUTTER_` variable in the contract.** Lost: no other caller needs the commit, and each documented variable is a promise to every caller.
- **`GITHUB_SHA` alone.** Lost: a run for a branch that finishes an older release has the run's commit there, not the release's.
- **git in the record step's checkout.** Lost: the checkout holds the tip at depth 1 with no tags, and a fetch of the tag would be a network request from the `record-command`, outside the announcement and time limit CONTRIBUTING.md asks of each request.
- **GitHub's API, with no credential.** Lost for the same reason.

## Moving `stable`

From 1.0.0 on, `stable` follows the highest release, so that a caller can make it the default branch. Moving it is the record step's last act, once the release is recorded on every branch. The step moves it even when the caller's workflow didn't start on a branch, since the record commit landed there, and not after a record that stops, since the rerun that puts the record right moves `stable` too.

A release moves `stable` when its tag is a project's, of a version from 1.0.0 on, and GitHub has published a release of no higher version, which costs a release request for each higher tag and none for the newest release. A higher tag with no release, as for a tag whose run stopped, doesn't count. Deciding by the tags alone lost: a stopped run's tag would hold `stable` back until a release above it, and the version a tag uses up is not a release.

The highest release needn't descend from the one `stable` points at, so the move updates the branch with force, or creates it when GitHub answers 404. It is the one ref update Cutter forces. A fast-forward lost: a release from trunk after a fix released from `release/1.0` doesn't contain that fix's commit, and GitHub would refuse it. A push with git lost to GitHub's API for references, as for the build cop's `bisect/` branches: a push needs the commit fetched first, and changes nothing about which token GitHub refuses.

### Which token moves it

GitHub refuses the run's token a ref at a commit whose workflow files differ from the default branch's ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)). So the run's token moves `stable` when the released commit's `.github/workflows` is the default branch's, and a GitHub App's token moves it when they differ, as the build cop uses its App only where GitHub refuses the run's token ([ADR 0005](../decisions/0005-the-build-cop-uses-a-github-apps-token-only-where-github-refuses-the-runs-token.md), [setdef/Cutter#44](https://github.com/setdef/Cutter/issues/44)). Without an App, the step tries nothing: it warns, and says in the summary, that `stable` stays where it is and why, and succeeds, since the release is published and recorded. When the branch points at the commit already, nothing is asked about the workflow files.

The difference comes from GitHub's contents endpoint: a listing of `.github` at the commit and, with no `ref`, at the default branch's tip, comparing the type and SHA of the `workflows` entry. A folder's SHA is its tree's, so two requests cover every file under it, at any depth. The options weighed:

- **The `.github` listings at both, compared by the folder's tree,** chosen. Two requests, no checkout, and no name for the default branch, since the endpoint lists it when no `ref` is given.
- **The `.github/workflows` listings, compared file by file.** Lost: the same answer for more code, and a folder inside it would need a listing too.
- **git, in the record step's checkout.** Lost: that checkout holds one tip at depth 1, so it would fetch the released commit and the default branch's tip, with every file, and ask the server for the default branch's name first.
- **The compare endpoint.** Lost: it compares the commit with the merge base, not the default branch's tip, and lists at most 300 files.
- **The run's token first, and the App's after a refusal.** Lost: GitHub's 403 says only `Resource not accessible by integration`, so the App's token would follow any refusal, such as a branch rule's, and every move without an App would fail first.

The comparison counts a file that only the default branch has, though #15 didn't settle whether GitHub counts one: GitHub accepted a ref at a commit with no workflow folder at all. So it may take the App's token, or leave `stable` without one, for a move the run's token could have made; it never tries the run's token for a move GitHub refuses on any rule #15 found.

### The App's key

The release workflow takes the build cop's three App settings, with the same names and meaning: the `app-id` input, the `app-private-key` secret, and the `app-environment` input, the environment the `release` job runs in, given in the object form with `deployment: false`, as for the build cop's job ([The GitHub App](build-cop.md#the-github-app)). One App serves both. Each step that may mint a token gets the key on standard input after the token, through `printf`, with `env -u` leaving both out of Ruby's environment, so the `record-command` that Ruby starts has neither. Each uses the build cop's App code, so the token is minted, and masked with `::add-mask::`, only when a move of `stable`, a tag of a run for a branch, or a carried push or cut needs it.

When a move needs the App and the App has a problem, the record step moves nothing, warns, and succeeds, once the release is recorded. The build cop stops at once for an App with a problem, and the record step can't: a run of the job again runs the workflow file of the tag's commit, so an App the caller misconfigured there would keep every run from recording a published release.

The options weighed for the key:

- **On standard input after the token, read by each step that may mint,** chosen. It is how the build cop gets the key. The release step held no key until it made tags ([Making the tag](#making-the-tag)).
- **The key for the record step alone, and the tag made there.** Lost: the release is published in the release step, and GitHub needs the tag before the release.
- **The App's token minted by an action in an earlier step.** Lost for the reasons ADR 0005 gives: a token minted on every run, which reaches Cutter's step through an environment variable.
- **The App held by the record step beside the port, as the build cop holds it.** Lost: the move goes through GitHub's API, not git, so the deciding code would build an adapter's branch over a connection, where only the adapters build one.

GitHub puts a whole job in an environment, so every run of the `release` job is in it, a run for a branch included, and the environment's protection rules apply there too. A second job for the record step, with the environment, lost to the rule that `release.yml` has one job ([Traps](#traps)).

### A run again

A run that finds the release published and recorded ends after the name check, with a notice and no failure, unless `stable` lags, and asks about `stable` only for a release due to move it. When it lags, the run publishes nothing and goes on to the record step, which writes no commit, since each branch records the release, and moves `stable`. So a move that stops, as for a request GitHub refused, ends with `; a later run of the release job moves stable`, and the step warns and succeeds, as for a record that stops ([A record that stops](#a-record-that-stops)): a run of the job again moves `stable`, and so does the next run for trunk while `stable` lags ([Finishing a release on a later run](#finishing-a-release-on-a-later-run)). Sending every run for a published release on to the record step lost: a run of the job again for an old release would check out each branch to find its heading.

## Issues for a person

A run that leaves a release's work undone, where no later run does it by itself, files an issue in the calling repository and succeeds, so that a person hears of it without opening the run ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)). How an issue is found, written, and closed with no state is [the design of Cutter's issues](issues.md); this section says which runs of the release workflow file one, and for what. `ReleaseConcerns` holds the issues' keys and words, and `GitHub::Error#repeats?` says whether a later run would get the same answer from GitHub. The reference's [Issues for a person](../../reference/release.md#issues-for-a-person) lists each case.

- **A release, keyed `release` and the tag's name.** A run for a tag files it when a check or a GitHub error stops the run. The record step files it for a stop a later run repeats ([A record that stops](#a-record-that-stops)), and for a record that lost every race, since the record didn't happen though a later run tries again. A record stopped by a failure of GitHub's or git's that may clear files nothing. The issue closes once the release is recorded on every branch, or a run for the tag finds it finished.
- **`stable`, keyed `release stable`.** The record step files it when `stable` stays behind for want of an App, for an App with a problem, or for a refusal a later run gets too, and closes it once `stable` points at the release. A rate limit is no such refusal, though GitHub gives one as a 403: an answer with a rate limit's headers is a rate limit whatever the request asked for, and it clears with time. Only a 403 or a 429 counts as one, as GitHub's docs give it, since the same headers come with other answers, as with the request that took the last of the quota.
- **A commit with no App, keyed `release app`.** A run for a branch holds its release when its commit's workflow files differ from the default branch's and the caller gave no App. It files the issue only when the branch isn't the default branch, as once `stable` is the default branch, or on a release branch, where no later run can release without an App ([setdef/Cutter#63](https://github.com/setdef/Cutter/issues/63)). On the default branch the hold is a notice alone, since the next commit there has the default branch's workflow files and its run releases the held changes ([setdef/Cutter#78](https://github.com/setdef/Cutter/issues/78)). A run that publishes a release closes it. A version commit that needs the App files the same issue, since one missing App is one problem and a second key would file two issues for it. The issue's text says what the run tried: a version commit's push where a version commit needs the App, and a tag where a tag does.

A run for a tag that a GitHub error stops files the release's issue whatever the error was, and succeeds ([setdef/Cutter#67](https://github.com/setdef/Cutter/issues/67)). The rule that a transient cause files nothing holds for a problem a later run finishes by itself, and no later run finishes the release of a tag: a run for trunk finishes only a published release, so a tag whose run a 5xx stopped waits for a person to run the job again, and a red run reaches nobody who doesn't open it. That issue has the key and title of the release's other concern, so one issue stands for the release, and says the release waits for the job to run again. The record step is the other way round: GitHub's failure there leaves a release a later run records, so it files only when a later run would get the same answer.

A hold for want of an App carries its concern, and settles with the desk, so the code that decides what holds a release files nothing itself. The record step's parts keep what they find in one `Issues::Tally`, so the run lists the repository's issues once.

### The options weighed

Each is judged against the requirement: one issue for each problem a run leaves for a person, closed once a later run finds it gone, with no state ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)).

- **One issue for each tag's release, whether a check, the record, or a lost race left it,** chosen. Each is the release of one tag, so a person reads one issue while it lasts, and the record step that finishes it closes it.
- **An issue for the checks and another for the record.** Lost: a tag whose check stopped a first run and whose record stopped a rerun would hold two issues for one release.
- **Closing a tag's issue when a later tag is released.** Lost: no run can tell from the tags that a person gave up on a tag, so the issue of a tag nobody releases stays for a person to close.
- **Filing for every GitHub error that stops a run for a tag,** chosen. The next run for the tag is a person's rerun, so a 5xx or a timeout leaves the release waiting as a check does, and the issue is how the person hears.
- **Filing only for a 4xx that repeats, as the build cop does with `GitHub::Rejected`.** Lost: a tag whose run a 5xx stopped would wait with nobody told. The release's requests would also have to ask for `Rejected`, which the build cop's do to tell a refusal of the caller's setup, and the record step and the move of `stable` don't.
- **A run that files the issue and fails too.** Lost to the requirement and to [Issues for a person](issues.md#when-the-run-fails): a person would hear twice. A run for a tag that a check stops already files and succeeds, so failing for a GitHub error alone would give two outcomes for stops of one kind, and skip the caller's jobs that need the release job.
- **Failing only when the issue can't be filed,** chosen, as the desk does for every run, so what the run left undone isn't lost; the message says to grant `issues: write` and to turn issues on when GitHub answers that the token may not use the repository's issues, or that they are off.
- **A hold that carries its concern, and a hold for a released commit that closes it,** chosen. The run hands back its hold, which settles with the desk, so deciding what holds a release and filing an issue stay apart.
- **One tally the record step's parts share,** chosen. Each part keeps what it found there, and the desk lists the repository's issues once a run.
- **A notice alone for a run for the default branch, an issue otherwise,** chosen, after the rule that Cutter files an issue only when it can't finish the work ([setdef/Cutter#78](https://github.com/setdef/Cutter/issues/78)). The first release hold for want of an App that Cutter's CI filed was closed within minutes by the next commit's run. The choice compares the run's branch with the default branch's name.
- **Filing for every hold, as before.** Lost: Cutter filed an issue for each hold on the default branch and closed it at the next commit's release, and each filing and closing notified whoever watches the repository's issues.
- **Filing for no hold.** Lost: once `stable` is the default branch, and on a release branch whose workflow files differ from trunk's, no later run can release without an App, and nothing would tell a person.

How the run learns the default branch's name, judged by cost and by what GitHub documents. Checked on 2026-12-03 in GitHub's OpenAPI description of its webhook events (`descriptions/api.github.com/api.github.com.json` in github/rest-api-description):

- **The event's `repository.default_branch`, which `release.yml` hands to the release step as `CUTTER_DEFAULT_BRANCH`,** chosen. The description requires `default_branch` in the `repository` of the `push` and `workflow_dispatch` payloads, the only two events a run for a branch runs for, and `github.event` is the event's payload. It costs no request, and a called workflow's `github` context is the caller's, so the caller gives nothing.
- **The `?ref=` in the `url` of the `.github` listing that the comparison of workflow files reads.** It costs no request either: the listing with no `ref` gives each entry's `url` with `?ref=` and the default branch's name, as it did for setdef/Cutter on 2026-12-03. Lost: GitHub's docs give `url` no such form, so the rule would rest on text GitHub may change, and the listing is read only for a commit whose files might differ.
- **`GET /repos/{owner}/{repo}`, whose `default_branch` is documented.** Lost: a request in every run that holds a release, for a name the run holds already.

## Version files

By [ADR 0011](../decisions/0011-cutter-writes-a-projects-version-files-by-declarations-in-a-commit-before-the-run-that-releases-the-version.md), Cutter keeps a project's version files in step with the version it releases: a passing run for a branch that would release a version its declared files don't state writes it into them in a version commit, and releases nothing, and a run for a pushed tag whose tagged tree doesn't state the tag's version stops ([setdef/Cutter#98](https://github.com/setdef/Cutter/issues/98)). Three parts do it: the declarations, which `VersionFile` and `VersionLine` read and write; the version commit, which `BranchRelease` chooses over a release and `VersionCommit` makes; and the check of a tag's tree, `TaggedFiles`.

### A declaration is literal text

A declaration gives a file's path and the line that states the version in it: the literal text before and after the version, and optionally the literal text a line starts with, after which to look. `VersionLine` finds the first line, below that one, that holds the text before, a version, and the text after, and `VersionPlace` rewrites the version there, every other byte as it was. A version is a digit, then letters, digits, `.`, `+`, and `-`, as a SemVer version and a RubyGems one are, up to 256 bytes. The options weighed, against ADR 0011's decision that a declaration is a line pattern, never a key in a structured format:

- **Literal text,** chosen. Every shipped kind is literal text around the version, and a project's own declaration reads as the line it describes. Literal text can't be written to backtrack, so a file from the caller's repository can't make the search slow: the search looks no further than 256 bytes past each place the text before stands, in a loop, not a recursion, since a line may hold the text before any number of times.
- **A regular expression with the version marked.** Lost: the caller's expression would run on the caller's file in Cutter's process, and an expression that backtracks catastrophically would hold the run for as long as Ruby lets it; a time limit, and rules for which expressions to accept, would be code of Cutter's for what literal text needs none of.

The search and the rewrite work on bytes, so a file that isn't UTF-8 is read and written as it is, line endings included.

A section ends at the next line that starts with the first character of the text it begins below. Below `[package]`, the search stops at the next line that starts with `[`, the next TOML table; below `## Install`, at the next line that starts with `#`. So a `Cargo.toml` whose `[package]` has `version.workspace = true` and no version line matches nothing, rather than a dependency's `version = "…"` further down, which a write would then raise. The first character is compared whole, not its first byte, so a section below `§ Install` doesn't end at a line that starts with another character of the same first byte in UTF-8.

An empty text before the version means that the version starts its line, and an empty text after it that the version ends its line, so a file that holds only the version, as many a `VERSION` file does, can be declared with both empty. The options weighed:

- **An empty text stands for the line's start or end,** chosen.
- **Refuse an empty text.** Lost: a `VERSION` file couldn't be declared.
- **Read an empty text literally, as text found everywhere.** Lost: `before: ""` would take the first version anywhere on a line, such as `0.4.0` in `v0.4.0`.

The kinds Cutter ships are data in the same form a project writes a declaration, `VersionFile::KINDS`, so a kind and a project's own declaration build one `VersionLine`, and a kind Cutter lacks is a declaration the project writes, with no change to Cutter. Each kind is the line the common tool of its ecosystem writes, as [More Information of ADR 0011](../decisions/0011-cutter-writes-a-projects-version-files-by-declarations-in-a-commit-before-the-run-that-releases-the-version.md#more-information) records: `VERSION = "…"` as Bundler's `bundle gem` template writes `lib/NAME/version.rb` (checked in bundler 4.0.20's template, whose gemspec reads `VERSION`), `.version = '…'` as RubyGems' specification reference writes `spec.version = '0.4.1'`, `"version": "…"` in `package.json`, and `version = "…"` below `[package]` in `Cargo.toml` and below `[project]` in `pyproject.toml`.

### Where the declarations live

A repository of one project lists its files under the settings file's top-level `version-files`, and a repository of several packages lists each package's in its entry of `packages`, beside its `prefix` and `changelog`. The top-level key is outside the five settings that move the release and version workflows from their inputs to the file, as `backports` is, so a project that keeps its inputs can still declare its files, and `InputSettings` carries them beside the inputs. The options weighed:

- **Top level for one project, and in each package's entry,** chosen. A package's files sit with the rest of what the file says of the package, and the top-level key reads as plainly as `changelog` does.
- **A top-level list whose entries each name a package's prefix.** Lost: the prefixes would be given in a second place, to keep in step with `packages`, or with a `packages` input the file's check never sees.
- **Top-level files for every package.** Lost: two packages release different versions, so one file can't state both.

Files of one project beside packages can't be told whose they are, so the settings check refuses the top-level key beside a file's packages, and `InputSettings` refuses it beside a `packages` input that lists packages, as a problem of the settings that stops every run.

### The version commit

A run for a branch chooses, in `BranchRelease`, between the version commit and the release: when a previewed project's commit a tag could release, and its declared files at the run's commit don't all state the version, and none states a higher one ([A version higher than the preview](#a-version-higher-than-the-preview)), the run writes the version commit, whatever `release-without-tag` says and however many packages it previews, one commit for every such project. ADR 0011 weighed and refused a version commit only from a run that would release its commit: a run for trunk with several packages, or with `release-without-tag` `false`, releases nothing, and a tag pushed after it would point at a tree that states the previous version.

The run reads the declared files at its commit through the contents endpoint, a request for each, as it reads the changelog, so a run whose files state the version, or that would release nothing, fetches nothing. Only a version commit fetches the branch's tip with git, through `BranchCommit` and `CommitTries`, which the record step shares: a fresh checkout for each try, the change written, a commit, and a push without force, up to three tries while another push wins each race. `VersionChange` is the change, and the commit's message too, which names the tags of the versions the try wrote. The options weighed for the write:

- **git, through the record step's classes,** chosen. The record step's try, its retries, its reading of git's answers, and its credentials file are the code a version commit needs, and its tests already push to bare repositories.
- **The Git Data API:** a blob for each file, a tree, a commit, and a ref update without force. Lost: it would be a second way to commit, with its own retries and answers to read, for the same push; it would have given the commit GitHub's verified signature, as [Traps](#traps) says of the record commit.

Nothing is fetched or pushed while anything holds the release, asked in this order: a file that holds no line its declaration describes, is no file, or states a version that isn't three numbers, which a person puts right, so it warns and files the release's issue; a tag on a later commit, or another tag on this one, as for a release ([What holds a release back](#what-holds-a-release-back)); and a job of the run that didn't pass, asked once. A project whose files state a higher version than the preview writes nothing, and its notice comes before the job is asked, since no job's result changes it.

Each try writes nothing for a project whose files at the tip state other versions than at the run's commit. A later commit changed them, and its run decides what they state. The one rule covers a later commit that a version commit or a person made, an older run that ends after a newer one and would write back a lower version, and a try after a lost race that finds the version written. A try that wrote nothing for every project makes no commit, and the run says so in a notice. A declared file that isn't a file at the tip stops the commit with a warning and the release's issue, since the declaration needs a person.

The version commit's token follows ADR 0012's rule for a push. A version commit has the workflow files of the branch's tip, and the default branch's tip has the default branch's, so on the default branch the run's token pushes and nothing is asked. On another branch, the tip's workflow files are compared with the default branch's once, before the tries, by the branch's name, through the same `.github` listings as [Which token moves it](#which-token-moves-it), and the App's token pushes where they differ. Without an App there, the run writes nothing and files the `release app` issue, as a run that can't tag does ([Issues for a person](#issues-for-a-person)): no later run there can push or tag without one. After a push with the run's token, the run starts the caller's CI workflow on the branch with `workflow_dispatch`, from `CUTTER_WORKFLOW_REF` in the release step's environment, as the record step does; after a push with the App's token, GitHub starts the workflows that run on a push.

A failure of git's fetch, or of a git command but the push, stops the run, as a failed request to GitHub stops a run for a branch: the run turns red, and running it again, or the next push's run, tries again. A push GitHub refuses warns and files the release's issue, since every later run gets the same answer; a push that fails with no refusal, and three lost races, only say so, since a later run writes the files.

The options weighed for which step writes the version commit:

- **The release step,** chosen. It decides that a release is held for the files, and nothing after it needs to know that the step wrote a commit, so the outputs and the workflow are unchanged but for `CUTTER_WORKFLOW_REF`. The step runs git in a temporary folder that `exe/release` makes, and checks out nothing for a run that writes no version commit.
- **The record step,** with an output from the release step that says what to write. Lost: an output only Cutter reads, which the record step would have to trust, and the record step would run for a release that isn't published, where it runs only to record one.

### A version higher than the preview

A declared file may state a version higher than the one the run previews: a person raised it, as for `1.0.0`, which the version rules never pick, or past the preview. Cutter never lowers a declared version, so a version commit writes nothing for a project when any of its files states a higher one, the run releases nothing from that commit for the project, and a notice lists each such file, what it states, and the previewed version. `StatedFiles` finds them with `Version`'s ordering, the one Cutter uses for tags, which compares the three numbers one by one, so `0.10.0` is higher than `0.4.0`. A project's other files are left as they were, since a project's files state one version. With several packages, only the package whose files are higher is left out, and the version commit writes the others. The options weighed:

- **Write nothing, and say so,** chosen. A person who raises the files to `1.0.0` has chosen it, so the next run, whether or not the tag is pushed yet, writes nothing back, and the order of the person's pushes doesn't matter.
- **Write back the preview.** Lost: it undoes a version a person chose, unless the tag is pushed before the run's release job asks, which makes a person's push order a rule that nothing tells them.
- **Refuse, and file an issue.** Lost: the files are ahead on purpose and nothing is wrong, so an issue would ask a person to put right what they chose, and Cutter files an issue only for what it can't finish ([the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)).

A file that states what `Version` can't read, a version with a prerelease or build part, such as `1.0.0-rc.1`, or a number short of three, can't be compared, so it stops the run as a file with no line its declaration describes does. The options weighed:

- **Stop, with a warning and the release's issue,** chosen. The version rules pick no prerelease, so Cutter has no ordering for one, and a person who declares one has to say what the files should state.
- **Compare by Semantic Versioning's whole rules, prerelease included.** Lost: an ordering of prerelease identifiers that no release of Cutter's uses, for a file that Cutter would then rewrite as a plain version.
- **Treat it as lower, and write the preview over it.** Lost: `2.0.0-rc.1` would become `0.4.0`, which lowers a version.

### A tag's tree

A run for a tag reads the declared files of the tag's project in the tagged tree, through the contents endpoint, and stops when one states another version, holds no line its declaration describes, or isn't a file, with a message that lists each. ADR 0011 decided that such a run releases nothing. The check is part of the publication, `Publication#problem`, before the artifact's, so it runs right after the version check and is skipped for a release that GitHub has published, which has its tree already. The options weighed for where it sits:

- **In the publication, beside the artifact,** chosen. GitHub attaches the tagged tree to every release as its source code archives, so the tree is part of what a release publishes, as the artifact's files are.
- **A check of its own in `ReleaseChecks`.** Lost: `Release` would hold the version files beside its tag, title, news, and publication, for one check.

A run for a branch that releases its commit asks the same publication, so it reads the files a second time, once for the choice of the version commit and once here, a request for each file. The second read finds them stating the version, since the choice passed; it is the cost of one rule in one place.

## Carrying fixes to release lines

From 1.0.0 on, Cutter carries each fix to every release line that lives, with no person involved ([setdef/Cutter#59](https://github.com/setdef/Cutter/issues/59), after [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)), and the project's backport policy says which lines live ([setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)). The terms are these:

- **A fix** is the one commit on trunk that adds an entry under `### Fixed` or `### Security` in `## [Unreleased]`. In trunk-based development a fix is one commit with its test, its patch, and its changelog entry. Its kinds are the headings of the entries it adds: a fix of `### Security` entries alone is a security fix, one of `### Fixed` entries alone a fixed one, and one of both is of both kinds.
- **A release line** is a minor version X.Y from 1.0.0 on, below the minor version of trunk's newest release, that has a tag of the project. Its branch is `release/X.Y`, or a package's `<prefix>release/X.Y`, and it may not exist yet.
- **A living line** is one the backport policy names for at least one kind of fix ([The backport policy](#the-backport-policy)). It takes the fixes of those kinds, and a fix of both kinds goes to a line of either.
- **Carrying a fix** is cherry-picking it with `-x` onto each living line of a kind the fix is of, once it has released from trunk. The line's CI tests it, and the line's passing run releases the patch, as any run for a release branch does ([Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed)). The push of the first fix a line takes cuts its branch, from the line's newest tag ([Cutting a line](#cutting-a-line)).
- **What a line lacks** is every fix on trunk since the line's branch began, or since its newest tag when it has no branch, up to trunk's newest release, whose SHA is in no line `(cherry picked from commit SHA)` of a commit on the line. The branch's history and the tags are the record, so nothing is stored between runs ([ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)'s rule, which the release workflow keeps too).
- **A broken line** is one whose tip's CI run failed for a cause of its own: neither a fix Cutter carried nor a revert of one is its tip. Cutter carries nothing there, starts no CI there, and holds a concern for a person.

Carrying departs from common trunk-based practice, as [trunkbaseddevelopment.com](https://trunkbaseddevelopment.com/) describes it, in one way: a team there cherry-picks onto a release branch only after one owner approves a recorded request. Cutter carries every fix that applies cleanly onto the lines the project's policy names, with no request and no person, and the line's CI and the build cop's revert stand in for the approval. The reason is [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter): Cutter does routine work without a person. The policy is the project's standing answer to the requests, and like that practice, Cutter cuts a line's branch only when a release needs one.

Before 1.0.0 none of this happens: no line has a version below 1.0.0.

### The backport policy

The policy is the `backports` mapping of [the settings file](#the-settings-file): `fixed` and `security`, each a list of rules, and `end-of-life`, a mapping from a line's branch to its last day. The decisions are the architect's, on [setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)'s accepted requirement that "the backport policy is the project's own, per kind of fix, since many projects carry security fixes further back than other fixes"; the options below were weighed against it.

A rule is a mapping of one key: `newest-minors: N`, the newest N lines; `newest-majors: N`, the newest line of each of the newest N major versions among the lines; and `released-within-days: N`, each line whose X.Y.0 release GitHub published within N days of the run. N is a whole number above 0. A line lives for a kind when any of the kind's rules names it, and a line past its end-of-life date lives for neither. `Backports` reads the mapping, `TaggedLines` lists the lines, newest first, from the project's tags below the minor version of trunk's newest release, and `Backports#living` names the living ones, with their kinds, at the time of the run, which `LineJudge` holds. Cutter judges each package's lines by the one policy, among that package's tags alone.

The options weighed for the layout:

- **A line's branch as the key of its end-of-life date, such as `release/1.0` or `invoice/release/1.0`,** chosen. It names a package's line as plainly as a project's,, and YAML reads it as a string. The date is the value that needs quotes: Psych's `safe_load` refuses a plain `2027-06-30`, a Date it doesn't permit ([The settings file](#the-settings-file)), so each date is written in quotes.
- **The line's version as the key, such as `1.0`.** Lost: YAML reads a plain `1.0` as a float, so the key would be a number, and `1.10` the same number as `1.1`; a person would have to quote each key, and a package's line would need a second key.
- **Carrying every fix when the file has no policy, as before.** Lost to #87's requirement that a kind with no rules is carried nowhere: backports are a project's choice. A project with no `backports` mapping, or no file, carries nothing, which changes what 0.6.2 and earlier did for a project past 1.0.0.

The judgment calls made in building it, each against the requirement:

- **An end-of-life date is the line's last day, in UTC.** A date with no time reads as the whole of that day, so the line takes a fix on the day itself and none from the next. Ending before the day lost: a project that writes a version's last supported day would lose that day's fixes.
- **`newest-majors` counts the majors among the lines,** as the decision words it, below trunk's newest release's minor, so the major version of trunk's newest release counts its lower minors: with trunk at 2.3, `newest-majors: 1` names 2.2.
- **`released-within-days` asks GitHub when it published the release of X.Y.0,** one request for each line, once in a run whatever rules ask, and only for a policy with such a rule. A line whose X.Y.0 has no published release, as when its run stopped, is named by no such rule. The tag's commit date lost: it is when the commit was made, not when the version released. The earliest published release of the line lost: the decision names the release of X.Y.0.
- **The lines come from the tags,** not the branches, since a living line may have no branch, and a branch with no tag of its minor is no line. A branch of a line below trunk's that the policy keeps living for neither kind gets a line of the summary that says so, and clears the line's issue: Cutter has nothing left for a person there. Saying nothing lost: a project that moved past 0.6.2 would not see why its lines stopped taking fixes, and a line's open issue would never close. A retired line with no branch has no summary line, since nobody has a branch of it to wonder about, and a branch with no tag has none, since it is no line and the reason of a retired line would be wrong for it; both clear the line's issue all the same, by the key `carry BRANCH`, which every issue of a line has had from 0.6.2 on, so an issue that 0.6.2 filed for a line that was not cut, which no run looks at again, closes in the next run that carries. The key is found with no state, as [the issues' design](issues.md#finding-an-issue-with-no-state) says, from the tags and tips that GitHub answers.
- **The settings check reads an `end-of-life` key by its form,** a tag prefix or none, `release/`, and a minor version from 1.0, and not against the packages, which may come from the `packages` input that the file's check never sees. A key that names no line caps nothing.
- **The policy is no setting of the release and version workflows,** so a file that holds only `backports` leaves those workflows on their inputs, as a file of the build cop's settings alone does, and `InputSettings` carries the file's policy beside the inputs.

### Where it runs

The carry step runs after the record step, in two kinds of run. A run that published a release from trunk carries that release's fixes onto every living line below its minor version, cutting the branch of a living line that has none. A passing run of a living line carries onto it every fix it lacks of trunk's newest release, of the kinds it takes. The options weighed, against the requirement, ADR 0012, and the rule that `release.yml` has one job ([Traps](#traps)):

- **A step of the release job, in those two kinds of run,** chosen. It has the `changelog` and `packages` inputs, which say what a fix is, the App, and the release the run published. What a line lacks changes only when trunk releases or the line moves, and those are the runs that carry, so a run for trunk that publishes nothing pays nothing, and a line put right gets what it lacks from its passing run.
- **Every run for trunk.** Lost on cost: between two releases nothing changes what a line lacks, and each run would fetch every line's history again.
- **The record step.** Lost: it runs only when a release is recorded, and a line's run that a person's fix turned green records nothing.
- **The build cop.** Lost as for [Finishing a release on a later run](#finishing-a-release-on-a-later-run): it takes none of the `changelog` and `packages` inputs, so a caller would give them twice, in two workflows that can drift. A caller may also run it with `revert: false`, or not at all.
- **A job or a workflow of its own.** Lost: a second job of `release.yml` would break the rule the jobs check rests on, and a workflow of its own would change every caller's workflows.

### How a carried fix is tested

Cutter pushes the cherry-picks onto the line itself, and the line's CI tests them. When that run fails with a fix, the build cop reverts it as it reverts any commit that turns a branch red, since `release/*` is among the branches it guards by default ([The build cop's inputs](../../reference/build-cop.md#inputs)). The reverted cherry-pick keeps its `(cherry picked from commit SHA)` line on the branch, so the line no longer lacks that fix, and Cutter skips it there for good. A caller who follows [Put a red trunk right](../../how-to/build-cop.md#let-it-revert) has the build cop guard `release/*` with `revert: true`, and changes nothing. The options weighed:

- **A push to the line, and the build cop's revert on red,** chosen. It adds no revert code to the release workflow, the build cop runs a flaky job again before it reverts anything, its watch starts the next run within minutes, and the skip lives in the line's history, with no state and nothing that expires. A fix costs the line one CI run, the one that releases it.
- **The release workflow reverts its cherry-pick on red.** Lost: the release job of a red run never runs, so the revert would wait for trunk's next release; it can't run a flaky job again first, so a flake would skip a good fix; and on a line the build cop guards too, the two would race, one rerunning and the other reverting.
- **A trial branch for each fix, as the build cop's `bisect/` branches are, and the line moved to it once it passes.** Lost: every fix would cost two CI runs, the trial's and then the line's, which is the one that releases; a skip would be recorded only in a trial's run, which GitHub deletes after the repository's retention period, after which Cutter tries the fix again; and GitHub refuses the run's token a branch at such a commit as it refuses the line's.

On a line no build cop guards with `revert: true`, a fix whose CI fails stays on the tip. Cutter carries nothing more there, says so in a warning, and holds a concern titled `` `release/1.0` waits for a revert of a fix ``, which says how to revert it.

### What a line lacks

Cutter finds trunk's commits since the line began with git, in a clone for each line: it fetches trunk's release, leaving out every commit the line holds, with `--shallow-exclude`. That brings exactly the commits of the release the line lacks, merges and their branches included, for the cost of those commits and one snapshot of the files. It lists them oldest first, and reads the changelog at each commit that changed it, and at its first parent. A commit is a fix when the entries it adds are all under `### Fixed` or `### Security`, and none is marked breaking. The entries it adds are those `EntryMatch` leaves as new in its changelog against its first parent's ([An entry reworded after its release](#an-entry-reworded-after-its-release)): the rule that tells a release's new entries from the earlier release's, reached through `Changes#against`, and not a second one. A commit that only rewords an entry adds none, so it is no fix. A commit that adds a new `### Fixed` entry and rewords an entry elsewhere in the changelog adds the new one alone, and is a fix of that entry.

Where the rule can't tell, the carry step takes the side it can recover from. A block of changes with fewer removed entries than added ones holds a new entry beside a reworded one, and a block with more removed than added leaves every added entry elsewhere in doubt, which [rule 5](#an-entry-reworded-after-its-release) counts as released for a release. The carry step counts them as reworded too, so the commit adds nothing there, and is no fix for those entries. The options weighed, against the Tao's rule that Cutter carries each fix without a person and against what a carried commit costs a line:

- **Count such an entry as reworded, so a commit that adds only such entries is no fix,** chosen. A fix it misses costs a person one `git cherry-pick -x` onto the line, which the line's CI tests like any other carried commit. It is also the answer for a release, so the release and the carry step read one pair of commits alike.
- **Count such an entry as added, so the commit is carried as a fix.** Lost: when the entry is the reworded one, the commit changes only the changelog. Its carry adds an entry to the line's `## [Unreleased]` for a change nobody made, the line's CI passes, and the line releases a patch that lists the reworded entry. A published version can't be taken back, and nobody sees the carry before the release.

A fix whose SHA is in a line `(cherry picked from commit SHA)` of a commit on the line, as `git cherry-pick -x` writes it, is on the line, carried or reverted. GitHub's compare endpoint gives the commits on the line and their messages, one request for each hundred.

A fix that trunk reverted before the release isn't one the line lacks: the fetch holds the revert, whose message has the fix's SHA in a line `This reverts commit SHA.`, which `git revert` and the build cop both write. Cutter reads those lines from every commit of the fetch, before the checkout of the line's tip replaces the fetched history, and leaves each SHA they name out of the fixes. A revert that trunk reverts in turn leaves the fix out too, and the commit that reverts the revert is itself a fix, since it adds the entries again, so one commit of the release carries the change. The options weighed:

- **Leave out each SHA in a line `This reverts commit SHA.` of a commit of the fetch,** chosen. It needs one `git log` of the fetch and no judgment of what the revert undid. A fix reverted with the line missing from its message, as by a person who edited it, is still carried.
- **Leave out a fix whose entries a later commit takes out again.** Lost: a later commit may change the same entry's text, so the rule would depend on how the changelog was edited, where the line in the message is what `git revert` writes.
- **Carry it, and leave the revert to the line's CI and the build cop.** Lost: each such fix costs the line a red run, the build cop's revert, and a skip that lasts only while the line's history holds it, for a change trunk's release doesn't have.

The options weighed for finding the fixes:

- **git, with the line left out of the fetch,** chosen. One fetch gives the exact set, whatever merges trunk holds.
- **GitHub's API for each commit since the line began.** Lost: telling a fix needs the changelog at each commit and its parent, two requests apiece, and a line a year old would cost hundreds of requests a run, of the 1,000 an hour GitHub allows.
- **The release's changelog sections, matched against the line's changelog by text.** Lost: two fixes can have one text, and the decision defines a fix as a commit, not an entry.
- **A fetch as deep as the compare endpoint's count of commits since the line began.** Lost: with merges, a commit the line holds can lie deeper than that count along one path and shallower along another, so git would list it as lacking.

A commit that adds a feature with its fix, or marks its fix breaking, isn't carried: it would call for a minor or major version on a line that releases patches alone, and every later fix there would wait behind it.

### A batch, in trunk's order

A run carries every fix the line lacks, oldest first, in one push. The line's CI tests them together, and the build cop bisects a red batch as it bisects any ([Bisecting](build-cop.md#bisecting)), so one CI run serves the common case of one new fix, and a line put right gets its backlog in one run. Carrying one fix in each run lost: a backlog of five fixes would wait for five runs of the line, each started by the one before.

Cutter gives the cherry-pick the line's changelog, with the fix's entries added under their headings in its `## [Unreleased]`, in place of trunk's. Trunk's `## [Unreleased]` holds entries the line never had, so git's merge of the changelog conflicts, or puts the entry under a heading of trunk's, and the guide told a person to keep the line's sections and add only the fix's entry; Cutter does that for every fix. A cherry-pick that conflicts in any other file, or changes nothing on the line, as when a person applied the fix there already, is skipped, and the next fix goes on from the line's tip. A skip is a line of the summary: the line's next carrying run tries the fix again, and finds the same answer for a fetch and no push.

The fix keeps its author, as `git cherry-pick` keeps it, and `github-actions[bot]` commits it, as it does the record commit.

### What a line's tip says

Cutter carries onto a line only when the CI run on its tip passed. In a run of the line itself, that is this run, once every other job of it passed. When another job of it ended without passing, the run is the line's red run: Cutter carries nothing, files nothing, and says so, since the build cop reverts what a red line took and a red line's concern is the line's issue already. Otherwise it is the newest run of the caller's CI workflow, the one that calls `release.yml`, for the tip:

| The run on the tip | What Cutter does |
| - | - |
| Passed | Carries what the line lacks. |
| Hasn't ended | Nothing. That run's release job carries once it passes. |
| None, or one that ended neither way, as GitHub ends a canceled run | Starts the CI workflow on the line, so that a run's verdict comes, and its release job carries. |
| Failed, with a fix Cutter carried as the tip | Nothing, and a concern that the line waits for a revert. |
| Failed, with a revert of a fix Cutter carried as the tip, and another fix Cutter carried left above the line's last passing run | Nothing. The build cop has a fix left to revert, and the run on the tip after it tells. |
| Failed for any other cause, or with a revert of a fix Cutter carried as the tip and no other left above the line's last passing run | Nothing, and a concern that the line is broken. |

A fix Cutter carried is a commit whose message has the line `(cherry picked from commit SHA)`. A person's cherry-pick with `-x` counts as one too, and the build cop treats it the same way.

A revert of a fix that failed puts the line back as it was, so a failed run on the revert says something only while the build cop has another carried fix to revert: a batch is reverted one fix at a time, and the run on each revert fails until the last bad fix is gone. When none is left, the revert has restored a line that passed, and it fails now for a cause of its own. Cutter finds what is left above the line's last passing run by asking for the verdict of each commit from the tip down, until one passed, or the line's commits end, since the line began at a release, which a passing run made. A fix counts as left when no commit above that run reverts it. The options weighed:

- **The verdict of each commit from the tip, until one passed,** chosen. A batch pushes one run, on its tip, so the commits below have no run, and the walk goes past them to the last passing one. It costs one request per commit scanned, and only for a line whose tip is such a revert and whose run failed.
- **Any fix Cutter carried on the line's commits since trunk's release.** Lost: a fix that passed and released earlier counts, and the line would wait, for good, on a revert no build cop makes.
- **The line's newest release tag as the last passing run.** Lost: a passing run releases only when its changelog lists something new, so a passing run that released nothing would be missed, and the walk would take in a fix that passed.
- **Leave the line with a notice for the revert's run.** Lost: that leaves a line whose revert failed with nobody told, since the build cop has nothing left to revert, and Cutter carries nothing more until a person looks.

### Cutting a line

A line's branch is cut by the push of the first fix it takes. In a run that publishes a release from trunk, a living line with no branch is an `UncutLine`: its clone reads its newest tag, leaves out what that tag holds from the fetch of the release, cherry-picks the fixes it lacks of its kinds onto the tag's commit, and pushes them to `refs/heads/release/X.Y`, which creates the branch. Its tip counts as passed, since it has no CI run to ask, and its newest tag is usually the commit of a release, which a passing run made ([Traps](#traps)). A living line that lacks no fix it takes gets no branch. Only a run that publishes from trunk cuts, since a run of the line's CI needs the branch. A branch that exists, as one a person cut, is the line's, whatever commit it is at.

The options weighed for when to cut, against [setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)'s requirement that "a line's branch is cut from its newest tag only when it first takes a fix, as trunk-based practice cuts a release branch only when a release needs one":

- **In the run that first carries a fix onto the line,** chosen. A line no fix reaches gets no branch, and the policy, not the branch, says that it lives.
- **In the run that publishes the version after the line, before any fix needs it, as 0.6.2 did.** Lost to #87, and to trunk-based practice, which cuts a branch only when a release needs one.

The options weighed for how a line ends:

- **The policy retires it,** chosen: once no rule names it, or after its end-of-life date, it takes no fix, whatever branches exist.
- **A deleted branch as the sign that a line is retired, as 0.6.2 had it.** Lost: the policy now says which lines live, and a run would cut a living line's deleted branch again with its next fix anyway.

The options weighed for how to cut, which the architect left to the build:

- **The push of the fixes carried onto the newest tag's commit, as the new branch,** chosen. One push and one CI run, the run that releases the patch, with the push's token rule and issues ([Which token pushes](#which-token-pushes)).
- **A branch made through the API at the tag, its CI started, and the carry left to that run, as the early cut was.** Lost: it costs the line a CI run of a commit that released already before the run that tests the fix, and keeps a second path, with a token rule and issues of its own, for what one push does.

### Which token pushes

GitHub refuses the run's token a ref at a commit whose workflow files differ from the default branch's ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)), which a line's tip often is once trunk has changed a workflow. So a push of carried fixes, the push that cuts a line's branch included, uses the run's token where the line's tip has the default branch's `.github/workflows` and no carried fix changes a file there, and the App's token otherwise, as for the tag and `stable` ([Which token moves it](#which-token-moves-it)). After a push with the run's token, Cutter starts the CI workflow on the line, since GitHub starts none; after one with the App's token, GitHub starts the workflows that run on a push. Without an App there, Cutter carries nothing onto the line, so cuts no branch there either, and says so in a notice and an issue: the line's runs could release nothing either ([Making the tag](#making-the-tag)).

### A concern for a person

Each line that a person has to put right is an issue ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60), [The design of Cutter's issues](issues.md)), keyed `carry release/1.0`, so one issue stands for the line while it needs a person, whichever of four it is: broken, waiting for a revert of a fix, needing an App to be carried onto, its branch's cut included, or taking no push because GitHub refuses it, or its fetch. A line's issue closes only on a look that found the line well: a look at a line whose tip's CI run passed, or at a line the policy retired. A run that hasn't ended, a request that failed, a start of CI on a tip with no run, and a branch that moved past the run's commit say nothing of how the line stands, so they close nothing, and a line no carrying run looks at keeps its issue. The options weighed:

- **Close on a look that found the line well,** chosen. A line whose failed run is being run again, as the build cop does, keeps its issue until a run passes.
- **Close on any look with nothing for a person,** as the step did first. Lost: a line whose CI run was running again closed its issue, and the next carrying run filed a new one when that run failed, and each closing and filing notifies whoever watches the repository's issues, so a person who pushed fixes that failed got a new issue for each push.
- **Never close an issue of a line that isn't well, and file again only after a person closes it.** Lost: a person would have to close the issue of a problem Cutter can see is gone.

A push of carried fixes that GitHub refuses in every run, as for a rule on `release/*` that blocks `github-actions[bot]`, a token that may not push, or an App that isn't installed, files the line's issue, since each later run carries the same fixes and is refused again, and a person who doesn't open the run never hears of it. A push that fails for a cause a later run may not meet only warns, since the line's next passing run carries the fixes. The options weighed:

- **A refusal files, any other failed push warns,** chosen. It reads git's answer to the push as the record step and the build cop do: a line of git's for a push a rule refused, or a 401, 403, or 404 git reports for its request, is a refusal; a push that came second, or failed with neither, is not. The App's token is the same: GitHub's refusal to make it files when a later run would get it again, and a 5xx or a rate limit only warns.
- **Every failed push files.** Lost: a push that lost a race, or whose connection failed, is carried by the line's next run, and each such issue would notify whoever watches the issues for a problem that put itself right.
- **No failed push files, as before.** Lost to [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter): a line whose pushes are refused in every run gets no fix, and a warning on each run is all anyone is told.
- **Judge every GitHub error in the carry with `GitHub::Error#repeats?`, not only the App's token.** Lost: a 404 for a line whose branch a person deleted meanwhile repeats too, and no run would look at that line again to close its issue.

A fetch of trunk's commits that GitHub refuses for want of access files the line's issue too, for the same reason: every later run fetches with the same token and is refused again ([setdef/Cutter#75](https://github.com/setdef/Cutter/issues/75)). The record step's fetch files the release's issue. Both read git's answer as the build cop's fetch does ([A problem a later run decides again](build-cop.md#a-problem-a-later-run-decides-again)), through one reader, `FetchAnswer`, which takes a 401, 403, or 404 for a denial and lets any other failure of git pass. The options weighed:

- **One reading of git's answer, shared by the build cop, the carry step, and the record step,** chosen. The signs are fixed words of git's, which the build cop's design records, and a second parser would drift from the first.
- **Reading the answer in the remote every fetch of the record and the carry goes through.** Lost: the record step would then raise a denial for each of its fetches too, and only the carry step's clone has a line's branch to name in the message.
- **Every failed fetch files.** Lost for the push's reason: a failed connection or a 5xx is met again by no later run.

The step never fails the run for a problem a later run decides again, as the record step doesn't ([A record that stops](#a-record-that-stops)): the release is published by then, and every carrying run looks at the lines again.

## Traps

- **A second job in `release.yml`.** The jobs check leaves out only the job that asks. A second job of the release workflow running beside it would be listed under the caller's job name as `in_progress` and stop every release; one the release job needs would count as one of the caller's jobs. The rule is exact while `release.yml` has one job, and a second one means deciding again which jobs count. The same holds from the caller's side: a caller that calls `release.yml` from two jobs, as one for each package would, stops every release, which is why the `packages` input takes every package at once.
- **What a rerun sees.** A rerun of the failed jobs reruns them and every job that needs them, and copies the jobs that had passed, with their old conclusions; `filter=latest` then gives a clean list, so a rerun can release. A rerun of a run whose tag was moved stops at the moved-tag check. A rerun after a release was published records it when trunk's changelog has no heading for it, and ends after the name check with a notice when it has, unless `stable` lags behind it ([Moving `stable`](#moving-stable)).
- **A draft left by a failed run.** A run that is killed, or whose request to delete its draft fails, leaves a draft. The next run deletes it, whatever the reason it was left, before it creates its own. A token without push access gets no drafts in the list, and so can't delete one either.
- **A changelog over 100 MB.** Cutter asks the contents endpoint for the raw media type, `application/vnd.github.raw+json`, since GitHub's docs give a file's content in the JSON answer only up to 1 MB, and support between 1 and 100 MB only the raw and object media types. The endpoint doesn't support a file over 100 MB, so Cutter can't read a changelog that large, and what GitHub answers for one has to be seen on GitHub.
- **A changelog renamed or moved between releases** reads as having no earlier entries, because the changelog at the earlier release's commit is read at the path in the `changelog` input now. Every entry then counts as new.
- **An entry with the same text as one already released,** written again before the record commit, isn't new, by the rule in [What a release listed](#what-a-release-listed). After the record commit, it is.
- **An entry added beside one reworded after the tag** counts as released, since the diff can't tell which of the two is new. The run says so, and the record takes both out of `## [Unreleased]`, so a new entry among them is in no section until a person adds it again ([An entry reworded after its release](#an-entry-reworded-after-its-release)).
- **A fix added beside a reworded entry is not carried.** A commit that adds a `### Fixed` entry in the block of changes that rewords another entry adds no entry by the rule, since the diff can't tell which of the two is new, so Cutter doesn't carry it, and the line lacks a fix that no run lists. A person carries it with `git cherry-pick -x` ([What a line lacks](#what-a-line-lacks)).
- **A diff of the layout, not of the file.** The rule diffs the entries as Keep a Changelog lays them out, so its blocks can differ from those `git diff` shows for the file, as where an author left out the blank line before a heading. A caller who reads `git diff` to predict what Cutter counts can find another answer.
- **What the reader skips, the dated section lacks.** An entry's lines in a comment or a fenced code block are in neither its text nor the release's notes, so the dated section doesn't have them, though the record takes them out of `## [Unreleased]` with the entry.
- **A heading is the only sign that a release is recorded.** A run for a published release records it again when trunk's changelog has no `## [X.Y.Z]` heading for it, on each branch whose changelog lacks one, whether the record stopped or someone removed the heading, and the dated section it writes is made from the tagged commit's entries. The record step looks for the heading again on each try, after it fetches the branch's tip, since another run may have recorded the release since the checks, or while a try lost a race. When it finds one, it writes nothing, makes no commit, starts no workflow, and succeeds.
- **A build that ignores `version`.** The release step can tell only that the version job named the release's version, not that the build used it, so a build job without the stamp step publishes files of another version under the release's name. Every job that builds release files reads `version`.
- **A tag made with the App's token starts a CI run.** GitHub starts the workflows that run on a push of a tag made with an App's token, so the release is tested again for the tag, whose release job then finds nothing left to do. A tag made with the run's token starts nothing.
- **A release branch whose workflow files differ from the default branch's** holds every release of its runs without an App, since GitHub refuses the run's token the tag there.
- **A merge of artifacts with a pattern of `*`** takes the version job's `cutter-version` too, and the release publishes it.
- **A run for a branch finishes one release.** It looks at the newest release published before its commit, so when an older release's record stopped too and a newer one is recorded, the older one stays unrecorded until a person runs its tag's release job again. In a run that previews several packages, the record step finishes the first package's release, and a later run the next.
- **The run for a tagged commit leaves its release to the run for the tag.** The release before a commit counts no tag on the commit itself, so trunk's run for the commit a tag is on doesn't see the tag's release, and the run for the next commit finishes it. That is also what keeps the two runs for one commit from recording one release at once in the usual case.
- **A `stable` that only a person can move.** Without an App, when the workflow files at the highest release differ from the default branch's, `stable` lags, so each run for trunk goes on to the record step, fetches each branch to find the heading, and warns that `stable` stays, until a person moves `stable` or a higher release moves it. A person who moves it leaves the `release stable` issue open until the record step of a release looks at `stable` again ([Traps](issues.md#traps)). The release step can't tell this case from one the record step can put right, since it holds no App and doesn't compare the workflow files.
- **A run for a branch dates the record the day it runs.** The record is dated the day the record step runs, so a release recorded by a later run is dated that day, not the day it was published.
- **A release that someone made before using Cutter is recorded too.** A run for trunk can't tell who published the newest release, so when trunk's changelog has no heading for it, the run records it, with the `record-command` and that release's version. The reference tells callers to check for the heading first.
- **A trunk whose rules require signed commits.** GitHub refuses the record commit there, since git makes it unsigned. A commit made through the Git Data API would carry GitHub's signature.
- **A refusal with `[remote rejected]`** stops the record, whatever its reason, and only the two `[rejected]` reasons, `non-fast-forward` and `fetch first`, start another try. If GitHub's server answers a race it sees only at its ref update, after its advertisement, with `[remote rejected]`, the record stops instead of trying again. No probe has shown which answer GitHub gives then.
- **A record that stops fails no job.** A later job of the caller's that needs the release job runs, and reads `published` and `record` as the release step set them. A person who looks for a red run to learn that a record stopped finds none: the warning, and the line of the summary, say so.
- **The history search costs a request per tag.** Finding the release before a commit asks one compare request for each tag above it, highest first, so tags with high versions that aren't in the tagged commit's history, such as tags on another branch, each cost one.
- **actionlint rejects two lines of `release.yml`,** `job.workflow_repository` with `job.workflow_sha`, and `queue: max`, though GitHub supports both ([setdef/Cutter#24](https://github.com/setdef/Cutter/issues/24)). `.github/actionlint.yaml` ignores exactly those messages, in `release.yml` alone, so actionlint still checks everything else there. A new message of the same wording elsewhere in the file would be ignored too; the patterns come out when actionlint learns the syntax.
- **A record commit on a release branch carries that branch's workflow files.** [setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15) found that GitHub refuses the run's token a ref that would point at a commit whose workflow files differ from the default branch's, through the API and through git alike, and didn't show which rule GitHub applies. A record commit changes only the changelog and what the `record-command` changes, never a workflow file, and the release of 0.1.0 pushed one to trunk ([setdef/Cutter#5](https://github.com/setdef/Cutter/issues/5)). Whether GitHub takes it on `release/1.0`, whose workflow files may differ from the default branch's, rests on GitHub alone. If GitHub refuses it, the record stops with `GitHub refused the push to release/1.0:` and git's reason; Cutter has no way around the refusal, and adds none.
- **`stable` is forced.** A commit a person pushes to `stable` is gone at the next release that moves it. A release that moves no `stable`, such as a patch below the highest release, leaves it.
- **The comparison of workflow files is with the default branch.** Once `stable` is the default branch, a release's workflow files are compared with the highest release's before it, not with trunk's.
- **A fix right after the commit a line began at.** The fetch that leaves out what the line holds makes the oldest fetched commits shallow, and git takes a shallow commit for one with no parent: its cherry-pick would add every file, and conflict in each. The fetch is deepened by one commit after the fix list is read, so each oldest commit has its parent.
- **A fetch answered 403 for a rate limit.** The carry step and the record step read git's answer as the build cop does, and git gives them the status and none of GitHub's headers, so a 403 that is a rate limit files the line's issue or the release's, as [the build cop's trap](build-cop.md#traps) says of its fetch. The next run whose fetch gets past closes it: the line's next passing run, or the run that records the release. A 429, which GitHub gives a limit as well, only warns.
- **A line with no branch starts from its newest tag, released or not.** The newest tag of X.Y may be one whose run stopped, which no release passed, and Cutter takes its commit as passed. The cut's CI run tests the fixes on it, and a red run there goes to the build cop as on any line.
- **A line whose X.Y.0 never released isn't within any span.** `released-within-days` asks for the release of X.Y.0 alone, so a line whose first release was X.Y.1 is named only by the other rules.
- **A line retired by its end-of-life date is retired at the day's end in UTC,** not in the project's own time zone.
- **A skipped fix is tried again by each carrying run.** A conflict or a change the line has already costs a fetch and a cherry-pick in every run that carries onto the line, and never a push. To keep a fix off a line for good, a person cherry-picks it there with `-x` and reverts it, which leaves its SHA in a line `(cherry picked from commit SHA)`.
- **A line waits on a carried fix's red run while nothing reverts it.** Without the build cop guarding the line with `revert: true`, the line carries nothing more until a person reverts the fix, and its issue says so.
- **A carried fix shares the line's run with a record commit.** A line's passing run that published a patch pushed its record commit first, so the line's tip has moved past the run's commit and it carries nothing; the record commit's run, which the record step starts, carries next.
- **What only a real tag run on GitHub can show.** Cutter's tests prove what the stand-in for GitHub's API, bare git repositories, and the operating systems CI runs them on can show. A fact only GitHub can show is listed here, and is proven by running the release that brings it in the first setdef repository that uses that release, not by probe runs on throwaway branches. The stand-in answers what each test tells it to, so the adapter's tests prove what Cutter sends and how it reads answers of the shape the tests give, not that GitHub answers in that shape. These rest on GitHub alone:
  - Publishing: that a draft created and published with the run's token, with no target commit, is allowed when trunk's tip changes workflow files (a release made with `gh release create --verify-tag` was, as setdef/Cutter#2 records); that GitHub publishes a draft that has no file, as a release with no `artifact` input makes (the tests show that Cutter sends the request, and not what GitHub answers); the names GitHub stores renamed files under; and `queue: max` holding a third tag's run.
  - Branches and files: the compare endpoint's `ahead` and `identical` statuses for a commit and a branch (checked against public repositories on 2026-11-28, unauthenticated: a compare with a branch the repository lacks answered 404, and one with a branch whose name has a slash, written as it is in the path, answered `identical`); its answers for a branch whose name has several slashes, such as `gems/invoice/release/1.0`; the contents endpoint's raw answer for a file between 1 and 100 MB, and for a file in a private repository; and a push of the record commit to a release branch, a package's included, and a `workflow_dispatch` there.
  - A run for a branch that finishes a release: that the expressions `steps.release.outputs.record-tag` and `steps.release.outputs.record-commit`, with a hyphen in the output's name, give the record step the release step's outputs, and that a record commit a run for trunk pushes, and the `workflow_dispatch` after it, behave as in a run for a tag.
  - `stable`: that `GET git/ref/heads/stable` answers 404 for a repository with no such branch; that the contents endpoint lists `.github` with no `ref` at the default branch's tip, and gives the `workflows` folder's entry the SHA of its tree; that the run's token may create `stable`, and update it with force, at a commit whose `.github/workflows` tree is the default branch's; that GitHub refuses the run's token, or accepts it, at a commit that lacks a workflow file the default branch has; that the App's token, minted with Contents and Workflows write, may create and force `stable` at a commit whose workflow files differ, while `stable` is the default branch too; that the `release` job runs as before with an empty `app-environment`, and that its record step reads a key kept in the environment the job runs in; and that GitHub hands that secret of several lines to the step's environment, and `printf` to Ruby, with its line breaks.
  - A release with no tag pushed: that `POST git/tags` with the run's token makes a tag object, and `POST git/refs` its reference, at a commit whose workflow files are the default branch's, and that the run's token gets 201 for the tag object at a commit whose files differ, as setdef/Cutter#15 found, while the App's token gets 201 for the reference there; that GitHub refuses the run's token, and the App's, a tag that a ruleset restricting creations covers, unless they may bypass it; that a tag made with the run's token starts no workflow, and one made with the App's token starts the workflows that run on a push of a tag; that the `tagger` Cutter sends, with `github-actions[bot]`'s name and email address, is the one GitHub keeps; that `actions/upload-artifact` with `overwrite: true` keeps the record when the version job runs again in a rerun, and that `actions/download-artifact` in the release job gets it from the same run, in an attempt after the first included; that a `>-` folded expression for `concurrency.group` and the steps' `if:` reads as one expression; and that a boolean input reaches the step's environment as `true` or `false`.
- **A declared file through a symbolic link.** GitHub's contents endpoint answers a symbolic link to a file in the repository with the file's content, as its REST documentation says, so the run's check reads the version through the link, while the version commit's checkout refuses to read or write through one, as the record step refuses a changelog. Such a declaration stops every version commit with `is not a file` and the release's issue, until the declaration names the file itself.
- **A version that a person writes by hand is kept only while it is the higher.** A run writes nothing over a version higher than its preview, whether or not a tag is pushed, as [A version higher than the preview](#a-version-higher-than-the-preview) says, but once the preview is higher, as after `v1.0.0` is released and a fix calls for `1.0.1`, the next run writes it. A person who writes a version lower than the preview has it written over, as `0.3.2` is.
- **Two declarations of one file** are written one after the other, each on the text the one before wrote, and each is compared at the tip by what it finds there; a file that states the version on two lines, such as `package-lock.json`, needs a declaration for each line that texts can tell apart, and the first line that matches is the one written.
- **The version files and the `record-command`.** The record step runs the command on the branch as it stands after the release, and a version commit of a later version may be there by then; a command that raises the declared files writes the released version over the later one, which the next passing run writes back.
- **What only a real run on GitHub can show, for version files.** That the run's token may push a version commit to trunk, as it pushes the record commit, and to a release branch whose `.github/workflows` tree is the default branch's; that the contents endpoint lists `.github` at a branch given by its name as `ref`; that the App's token may push one where the trees differ, and that its push starts the workflows that run on a push; that `workflow_dispatch` after a push with the run's token starts the caller's CI there; and that `github.workflow_ref` reaches the release step as it reaches the record step.
- **What only a real run on GitHub can show, for carrying fixes.** That GitHub's git server takes `--shallow-exclude` with a branch's full ref, or a tag's for a line with no branch, and `--deepen=1` after it, and answers a fetch whose every commit the line holds with `no commits selected for shallow requests`, as git 2.54's server does; that the list of a workflow's runs filters by `branch` and `head_sha` together; that the run's token may push a cherry-pick to a release branch whose `.github/workflows` tree is the default branch's, and create such a branch with a push of cherry-picks onto a tag's commit, and that GitHub refuses either where the trees differ, which only the App's token may then do; that a push with the App's token, one that creates a branch included, starts the workflows that run on a push; that GitHub's releases endpoint gives a release's `published_at` as the time it was published; that `job.check_run_id` gives the carry step its job's ID as it gives the release step; that the expression in the step's `if:` reads `published` before the record step's outputs exist; and that the build cop, guarding `release/*`, reverts a carried fix whose batch's run failed, and its watch sees the runs the carry step started.

## What it doesn't do

- It moves no `stable` branch for a package, and releases a package's tag from no release branch but the package's.
- It doesn't build or test anything. It publishes the files the caller's run uploaded, as ADR 0012 records, and none when the caller names no artifact.
- It never moves or deletes a tag, and never sends a target commit.
- It doesn't check who pushed a tag. GitHub keeps the one tag `v1.0.0` to admins, under a tag ruleset that targets exactly that tag, and lets anyone who may push tags push every other.
- It previews nothing on a branch that isn't trunk or a release branch, and never fails a run for one, whatever the branch's name. Only a `packages` input it can't read stops such a run.
- It finishes no release but the newest published before the commit of a run for trunk or a release branch, and at most one in a run.
- It never makes `v1.0.0` or a prerelease tag, since the version rules pick neither, and it releases no package of several from a run for trunk.
- It never tags a commit before every other job of its run passed, and never tags an older commit after a newer one's tag.
- It decides no version from commit messages. The carry step reads two lines of them, `(cherry picked from commit SHA)` and `This reverts commit SHA.`, to tell which fixes a line has and which trunk reverted.
- It takes a release's entries from `## [Unreleased]` alone, reads one other part of a changelog, the `## [X.Y.Z]` heading that shows a release is recorded, and reads no Markdown in it but headings and list items.
- It doesn't retry a request. It stops, and a rerun starts the release again from the first check.
- It escapes no file name for `SHA256SUMS`, and follows no symbolic link. It stops and says why.
- It waits for no job. A job still running when the release job asks has not passed.
- It never forces a push, and runs nothing from the caller's checkout but the `record-command`. Moving `stable` is the one forced update of a ref, through GitHub's API.
- It reads and writes a version file by its declaration alone: no TOML or JSON parser, no code of the caller's, and one line for each declaration. It writes no version a run doesn't preview, such as 1.0.0, never lowers a declared version, and writes nothing for a project whose files a later commit changed.
- It moves `stable` only to the highest release, and never before the release is recorded.
- It carries no fix onto a line before 1.0.0, or onto a line of the minor version of trunk's newest release or above it, and none from a release off trunk.
- It never cuts a line's branch but with the push of the first fix the line takes, in a run that publishes from trunk, and never keeps a line living, or retires one, by whether its branch exists.
- It carries no fix for a project with no `backports` mapping in its settings file.
- It never carries a commit that adds a feature with its fix, or a fix marked breaking, and never carries a merge.
- It never reverts a carried fix. The build cop does, as it reverts any commit that turns a branch red.
- It keeps no record of what it carried but the lines `(cherry picked from commit SHA)` on each line.
