# The release workflow's design

This page is for the people who change Cutter's release workflow. It explains how the workflow's parts fit, why they are shaped as they are, the traps in changing them, and what the workflow deliberately leaves undone. What the workflow does for the projects that call it is in [the release workflow's reference](../../reference/release.md), [How Cutter picks a version](../../explanation/versions.md), and [Why a release is a tag on a proven commit](../../explanation/releases.md). The two decisions the whole workflow rests on are [ADR 0009](../decisions/0009-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md), a release in the caller's CI run that tested its commit, for trunk, a release branch, or a pushed tag, with the run's token and a GitHub App's token only where GitHub refuses the run's token, and [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md), Cutter's Ruby with the standard library alone. The contract of each class is in its doc comments in `sig/cutter/`.

## The parts

The workflow has four layers, from the outside in:

| Part | Where | What it holds |
| - | - | - |
| The workflows | `.github/workflows/release.yml`, `.github/workflows/version.yml` | `release.yml` has one job, `release`, which names the environment of the `app-environment` input: it checks out Cutter at the caller's pin, installs Ruby, downloads the run's artifact when the `artifact` input gives a name, and the version workflow's record, runs `exe/release`, and, when that set its `record` output to `true`, runs `exe/record`. `version.yml` has one job, `version`, which runs `exe/version` early in the caller's run and uploads its record. |
| The scripts | `exe/release`, `exe/record`, `exe/version` | Wiring alone: each reads the token, builds the connection to GitHub, and hands the step's variables to `ReleaseCommand`, `RecordStep`, or `VersionCommand`. `exe/release` and `exe/record` read a GitHub App's key after the token, as [The App's key](#the-apps-key) says. |
| The deciding code | `lib/cutter/` | Each check of a release, the changelog reader, the version rules, the release itself, its record on its branch and on trunk, and the move of `stable`. It reaches GitHub only through a port, and trunk's files only through a checkout. |
| The adapters | `lib/cutter/github/`, `Checkout` | The port's production side, over `Net::HTTP`, and the checkout's, over `git`. |

The port is the `_GitHub` interface in `sig/cutter/release.rbs`. It asks what a release needs to know: this run's jobs, where a tag points, whether one commit comes before another, a file at a commit, whether a release exists, one operation that publishes a release with its files, one that starts a workflow, a branch to move, and whether a commit's workflow files differ from the default branch's. It also creates a tag, with the run's token or the caller's GitHub App's, and asks whether the caller gave an App. `GitHub::RecordClient` answers it for a real repository; the version step asks only what a preview asks, and `GitHub::Client` answers that. The record step's port, `_RecordGitHub` in `sig/cutter/record_step.rbs`, adds a branch to move with the App's token.

## GitHub behind a port

The port is shaped by what a release asks, not by GitHub's REST API. A REST-shaped port would hand the deciding code JSON, status codes, and pages, and every check's tests would then build GitHub's answers by hand. With this port, a check asks `on_branch?(commit, "trunk")` and gets a boolean, and only the adapter reads the answer from the compare endpoint's `status`. When GitHub answers differently than the adapter expects, the fix stays in `lib/cutter/github/`.

The port also keeps the deciding code's tests in memory. `test/support/fake_github.rb` is a fake that holds one repository's tags, trunk, files, and releases, and one run's jobs and artifacts. It records each question it was asked, so a test can check which requests a release made, and that it made none after a failed check.

The adapter's tests run it against `test/support/github_stand_in.rb`, a WEBrick server on `127.0.0.1` in the test's process. The stand-in gives the canned answers a test sets, answers anything else with 404, and records each request with its headers and body. WebMock lost to it: WebMock patches `Net::HTTP` in the process, so the adapter's sockets, timeouts, and headers would never run in a test. Through the stand-in, a test sees the `Authorization` header, the JSON bodies, the `Content-Length` of an upload, and a timeout as `Net::HTTP` raises it. WEBrick is a development gem, so it changes nothing ADR 0002 allows at run time.

`test/support/release_run.rb` runs `exe/release` as the workflow does: in a child Ruby process, against the stand-in. `test/support/child_ruby.rb` starts that process, and the one `test/support/record_run.rb` starts, with `--disable-gems` and Bundler's variables cleared. The child then loads Ruby's standard library, its default gems included, and no installed gem, wherever `bundle install` put the gems. A `require` of anything else fails those tests. The test helper also refuses, in the process, every connection and name lookup that would leave the loopback address, so no test reaches GitHub by accident.

## One script per step

Each step that runs Cutter's Ruby has one script in `exe/`, and the script holds no logic. Everything a run decides is in `lib/cutter/`, where tests reach it in the process, with the fake. The script reads its inputs from environment variables, which the workflow sets in the step's `env:` from `github`, `job`, and `inputs`. An input from the caller then never appears in the text of a `run:` script, where GitHub would paste it before the shell parses the line.

The token is the exception: the script reads it from standard input. [CONTRIBUTING.md's Security section](../../../CONTRIBUTING.md#security) forbids a secret in an environment variable, since every child process inherits the environment. The workflow's step pipes the token into `env -u CUTTER_GITHUB_TOKEN ruby cutter/exe/release`, so the Ruby process never has it in its environment, and passes it to no child. A file was the other allowed way, and it would have put the token on disk for no gain.

A token that didn't arrive is the first check of a release, not an error at start-up. The script then always reaches `ReleaseCommand`, which makes every decision and writes every message.

## The checks

Each check of a release is an object with one query, `problem`, which returns the message that stops the run, or nil. `ReleaseChecks#problem` lists the checks in the order of the reference's steps and runs them lazily, so a check asks GitHub nothing until every check before it has passed, and GitHub gets no request after the first failure. The order is:

1. The connection has a token.
2. The tag's name is `v` plus a version, or, for a package of several, its tag prefix, `v`, and a version.
3. The tag is annotated.
4. The tag still points at the commit this run built.
5. That commit is on a branch Cutter releases the tag from.
6. Every other job of the run passed.
7. The changelog at the commit can be read and lists something new.
8. The tag's version is the one the changelog calls for.
9. GitHub has no release of the tag that trunk's changelog records.
10. The artifact can be published, unless GitHub has published the release already. With no `artifact` input there is nothing to publish, and the check passes.

One exception to the order: a finished release skips checks 3 to 8. It is finished when GitHub has published it, trunk's changelog records it, and, from 1.0.0 on, `stable` doesn't lag, which is what check 9 finds out. `ReleaseChecks` asks right after check 2, and returns nil for a finished release, so no later check can fail the run. Nothing is left for them to stop, and a failed job, a moved tag, or an unreadable changelog would turn a run red for work already done, which nobody could act on. The case that matters is a tag that [a run for a branch makes](#releasing-a-commit-with-no-tag-pushed) with a GitHub App's token, since GitHub starts a run of the caller's CI for it, whose jobs run again beside the run that tested the commit, and any of them may fail on a flaky test. Check 1 still comes first, since without a token nothing can be asked, and check 2, since a name that is no version has no release to find. Asking after check 8, where check 9 sits, lost: a flaky job fails check 6 before the run could find the release finished.

The order matters beyond saving requests: a check may rely on what an earlier one proved. The moved-tag check follows the tag's objects to a commit, which needs the tag to exist and be annotated, and every check after it would pass for the wrong commit if the tag had moved.

Check 5, `ReleaseBranch`, asks the compare endpoint whether the commit is on trunk, and only for a patch from 1.0.0 on, when it isn't, whether it is on `release/X.Y` of the tag's major and minor numbers: one request for a tag on trunk, and two for a tag on a release branch. It names the branch, which the record step needs. Three ways to find the branch were weighed:

- **Ask about the branches the tag's version allows,** chosen. The rule in the reference names at most two branches, so asking about each costs at most two requests, and a branch the repository lacks answers 404, which the adapter reads as not on it.
- **Take the branch from the run.** A run for a tag knows only the tag: `GITHUB_REF` is `refs/tags/v1.0.1`, and no context names the branch the commit came from.
- **List the repository's `release/` branches and look for the commit on each.** It costs a request per page and one per branch, and finds branches the tag's version doesn't allow, which the check would refuse anyway.

A package's tag asks the same questions about another name: `PackageTag#release_branch` puts the tag's prefix before the name the version gives, so `invoice/v1.0.1` is asked about trunk and then `invoice/release/1.0`, and `ReleaseBranch` has no code for packages. A tag of a package of the prefix `a/b/` is asked about `a/b/release/1.0`, never about `a/release/1.0`, since the name is the tag's prefix and the rest, not a prefix that happens to start the same. The branch and the tag follow one rule, as the tag's prefix is already the package's namespace.

The message for a package's tag on neither branch gives the release branch when its version has one, as in `which is on neither trunk nor invoice/release/1.0`, and otherwise says that the commit is not on trunk and that a package's tag comes from a release branch only for a patch from 1.0.0 on. A project's message, `on no branch Cutter releases from`, gives no branch, since a project's is always `release/` and the numbers. The options weighed:

- **Give the branch, where the version has one,** chosen. A package's name carries the prefix, which a reader can't tell from the message alone: someone who cut `release/1.0` for a package gets told which name Cutter looked for. The same text reaches the preview's line, where it reads after `it is`.
- **Say `on no branch Cutter releases from` for a package too.** Lost: it sends the reader to the reference to find the name, for the one case where the reader has most likely cut the wrong one.
- **Say that Cutter releases a package's tag from trunk alone.** Lost: it is false for a patch from 1.0.0 on.

Trunk is asked first. A commit on both trunk and a release branch, as when `release/1.0` was cut from a trunk commit later than `v1.0.0`, is released from trunk and recorded on trunk alone, as any tag on trunk is.

`Release#publish` checks nothing, and `ReleaseCommand` calls it only after `problem` returned nil and `published?` answered false. Keeping the two queries apart means a caller can't publish by accident while asking.

Check 9 is the one check a published release can pass. `RecordedTag` asks GitHub whether the tag has a published release, and only when it has one reads trunk's changelog, at trunk's tip, for a `## [X.Y.Z]` heading of the tag's version. With the heading, the release is finished unless `stable` lags behind it, as [Moving `stable`](#moving-stable) says, and the run ends with a notice that it has nothing left to do, and succeeds. A run for a tag that finds its release finished, such as a rerun of a run that did its work, has nothing left to do, and a red run would ask a person to act on nothing. Stopping it, as before, lost for that reason. Without the heading, check 9 passes, check 10 is skipped since the files were published by the run that published, and `Release#published?` tells `ReleaseCommand` to publish nothing and set `record` to `true` and `published` to `false`. The workflow then runs the record step, which makes the commit that adds the heading.

The heading is what a run can see of a record without anything stored for it. It is the same fact [What a release listed](#what-a-release-listed) already rests on, and the record commit is the only thing that writes it. It is read at trunk's tip, not at the tagged commit, because the record commit comes after the tagged commit. Checks 1 to 8 still run first for a release that isn't finished, so a rerun records only a release that this run's tag and commit would have released: a tag that moved, a commit off trunk, a job that failed, or a version the changelog doesn't call for stops the run as it does before a release.

Checks 9 and 10 are one object, `Publication`, since check 10 depends on the answer to check 9: it is how a tag's files get to GitHub, published and recorded already, or still to publish from the run's artifact, if the caller names one. It holds the answer about the release and the files to publish, which are none when the input is empty ([A release with no files](#a-release-with-no-files)). It keeps GitHub's answer, so the question of whether the release exists is asked once, whichever check asks first.

A check that needs what another check already learned shares the object, not the request. The changelog's new entries are read once, by the object that is check 7; check 8 and the release's notes ask that object again, so the notes cost no request.

`ReleaseCommand` catches `GitHub::Error` and nothing else, so a bug of any other kind still fails the step with its stack trace. The error's message gives the request's method and path, and the status or the failure's class, and never the answer's body, which could echo the token.

## A run for a branch

A run for trunk or a release branch asks the same objects a tag run does, so the two can't disagree about a version: `History` finds the release before the commit, `NewChanges` finds what's new, and the version comes from the same rules. `ReleaseInputs` builds a `Preview` from them where it builds a `Release` for a tag, and the `Preview` writes the summary and the outputs. It runs only the checks that need no tag of the run: the connection's token, the changelog, and the two rules below that a tag of the previewed version would meet.

It leaves out the checks only a tag has: its name, that it is annotated and unmoved, the run's jobs, an existing release, and the artifact.

A changelog that can't be read is a warning and an exit status of 0, where it stops a tag run. A tag run stops because someone asked for a release, while a branch run answers a question nobody asked, so a changelog's problem must not turn trunk's CI red. A failure of GitHub, or a missing token, still fails the run: no problem of the changelog is behind it, and a rerun fixes it.

A run for any other event than `push` and `workflow_dispatch` stops before it asks GitHub anything, and so does a run for a tag by any event but `push`. A run for any other branch than `trunk`, those named `release/` and two numbers, and each package's succeeds, with a notice and a line of the summary that say it previews nothing there ([A branch Cutter previews nothing on](#a-branch-cutter-previews-nothing-on)). A release branch needs nothing of its own: the release before its commit is the highest tag in the commit's history, so on `release/1.0` it is a 1.0 release, whatever trunk has released since. A run for `release/0.4` is a run for a release branch too, though Cutter releases no tag of 0.4 from it: a branch run knows only the branch's name, and the version it shows comes from the changelog, as on trunk. Whether a tag may be released from the branch is the tag run's check, and the preview asks the same object, as [Naming only a version that a tag could release](#naming-only-a-version-that-a-tag-could-release) says.

A package's release branch is its tag prefix and then `release/` and two numbers, such as `invoice/release/1.0`. `Trigger` asks the `packages` input which package a branch is a release branch of. Only a prefix in the input counts, so a branch that only looks like a package's, such as `ledger/release/1.0` with no `ledger/` in the input, gets the notice that any other branch gets. At most one package answers: what follows the prefix is exactly `release/` and two numbers, and a longer prefix can't leave the same ending as a shorter one, so no rule of the longest prefix is needed here, as there is for a tag. The preview of such a branch is of that package alone, as a one-package `Preview`, so its summary has one line and its outputs hold its release. The options weighed:

- **Ask the input which package owns the branch,** chosen. `Package` holds the rule for its tags and its branches both, `Trigger` and `PreviewInputs` ask one question of `_Packages`, and a project's input answers none, so a caller with no `packages` input goes through the same objects with the same answers.
- **Read the prefix off the branch in `Trigger`.** Lost: it would accept any prefix, and the input's prefixes would be checked in a second place.
- **Accept any branch that ends in `release/X.Y`.** Lost: it would run for a branch no package of the input owns, and preview every package for it.
- **Give the notice a list of branches that ignores the input.** Lost: with the `packages` input, it would say that Cutter previews only `release/X.Y`, and not `invoice/release/X.Y`, which it previews. The notice lists each package's branch form, and a caller with no `packages` input gets a list of trunk and `release/X.Y` alone.

### Naming only a version that a tag could release

A preview names a version only when a tag of that version on the commit would pass the checks that need no tag of the run. Two of them do: the branch rule of check 5, and that no tag of the version exists, since GitHub refuses a push of a tag that does. A preview that named a version failing either would send someone to push a tag that stops, or can't be pushed. Two cases showed it: on `release/1.0`, an entry under `### Added` previewed `v1.1.0`, which check 5 stops since a release branch releases patches of its own major and minor numbers alone; and after `v1.0.1` was released from `release/1.0`, a trunk commit whose only change since `v1.0.0` is that fix previewed `v1.0.1`, a tag that exists.

`TaggableCommit` holds the rule. It asks `ReleaseBranch`, the object check 5 asks, for the branch the commit is on, with the tag the preview would push, so the preview and the tag run decide the branch rule in one place and can't disagree. When a tag of the version exists on another commit, or the commit is on no such branch, `Preview` says so in its summary line, with the reason, sets no version, commit, or tag, and succeeds, as it does for a changelog that lists nothing new: nobody asked for this release, so it must not turn trunk red. The existing tag is asked first, since it costs no request.

The existing tag costs no request of its own. `History` has read the repository's tags to find the release before the commit, and `ProjectTags` keeps them, so `NewChanges` asks the same list whether another commit has a tag of the version. Only a tag on another commit counts: a tag of the version on the commit itself is the one a run for it would release, and `History` counts a tag on the commit for no release before it either. The branch rule costs the compare requests of check 5, one for a tag on trunk and one more for a patch from 1.0.0 on that trunk lacks, for each package, and none when the tag exists already.

The options weighed:

- **Ask the objects the tag run asks, with the tag list `History` has read,** chosen. The branch rule is `ReleaseBranch` itself, and nothing in the preview restates it. The existing tag needs no new request or port method. It costs a `TaggableCommit` and a question on `NewChanges`.
- **Build a `Release` for the previewed tag and run its `problem`, leaving out the checks that need a tag.** Lost: half of the checks need the tag or the run (it is annotated, it hasn't moved, the run's jobs, the artifact), and a list of the checks to leave out would be a second copy of the order in [The checks](#the-checks), changed in two places or not at all. It would also ask GitHub about a tag that doesn't exist, which `AnnotatedTag` answers with an error.
- **Ask GitHub for the tag's ref, or for its release.** Lost: the ref costs a request for each package, and the port answers a tag that doesn't exist with an error, so it would need a new method and a new answer in the adapter, for what the tag list holds already. A release isn't the question: a tag whose run failed has no release, and its version is used up all the same.
- **Say the version, and warn.** Lost: the summary and the outputs would still name a version a tag can't release, and a project that reads `version` ([Check the version file](../../how-to/check-version-file.md)) would compare its file with it.
- **Fail the run.** Lost for the reason a changelog's problem is only a warning: nobody asked to release, so trunk must not turn red.
- **Name the next version that a tag could release.** Lost: the changelog calls for one version by the rules in [How Cutter picks a version](../../explanation/versions.md), and a tag of another is refused by the tag run's check 8.

### Finishing a release on a later run

A release that GitHub has published stays published whatever its record step does, and that step can stop ([A record that stops](#a-record-that-stops)). A run for trunk or a release branch finishes what the run for the tag left. After its preview, it takes each previewed project in the input's order, and looks at the newest release that GitHub has published of a tag before the commit. That release is finished when trunk's changelog has its heading and `stable` doesn't lag behind it, which is the test the run for the tag applies at check 9. The first project whose release isn't finished goes on: the run hands that release to the record step, sets `record` to `true`, and adds a line to the summary, as the run for the tag does, and the record step records the release, or moves `stable`, as it does there. With no such release, `record` is `false`.

The requirement is [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56): once GitHub has published a release, Cutter doesn't fail its run for work it can finish on a later run, since a failed run leaves to a person the routine work that [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter) keeps in Cutter, and a person whose GitHub notifications are off never sees it. The options weighed for which later run finishes the work, against that requirement, against [ADR 0009](../decisions/0009-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md), a release in the caller's CI run with the run's token and an App's token only where GitHub refuses the run's token, and against the rules of this design, that `release.yml` has one job ([Traps](#traps)) and that a heading is written once ([What a release listed](#what-a-release-listed)):

- **A run for trunk or a release branch finishes the newest release published before its commit,** chosen. The caller's CI runs on every push to those branches, so the work is finished at the next push, with the run's token and the one job's record step, and it costs one request for trunk's changelog, and, from 1.0.0 on, those that deciding whether `stable` lags makes. It changes the contract of a run for a branch, which pushed nothing: such a run now pushes a record commit, and moves `stable`, for such a release.
- **The next run for a tag records every published release that trunk's changelog lacks, before its tag's.** It lost because the release waits for the next tag, which a project may not push for months, while trunk's changelog lists the released entries as unreleased and its version files hold the version before. A run for a tag that stops at checks 1 to 8 would leave it again, and the run would run the `record-command` for another release's version.
- **The build cop finishes it.** It lost because the build cop takes none of the release workflow's inputs, `changelog`, `packages`, and `record-command`, so a caller would give them twice, in two workflows that can drift apart, which is what the Tao says Cutter ends. The build cop would also run the caller's `record-command`, where it runs none of the caller's code.
- **A run of the release job again, as before.** It lost to the requirement: only a person runs it, once a failed run has told them.
- **The run whose record stops starts the caller's CI on trunk with `workflow_dispatch`,** so that a run finishes the work within minutes. It lost because it costs a run of the caller's whole CI for each stop, to retry what a stop that a rerun repeats would stop again, and the next push's run finishes it anyway.

The options weighed for which releases a run looks at:

- **The newest release published before the commit,** chosen. `History` has found it for the preview, so it costs no request more, and it is the one a stopped record leaves on trunk's next commit. A release branch's runs look at its newest release, which trunk's history doesn't hold.
- **Every published release that trunk's changelog lacks.** It lost because a run would ask GitHub for the release of each tag with no heading, a tag whose run stopped included, on every run. A project that starts to use Cutter with a changelog that has no headings for its releases would get a record commit for each of them, with the `record-command` run for each version in turn.
- **The releases above the highest version that trunk's changelog records.** It lost because a patch from a release branch can be below that version and still unrecorded.

The options weighed for how the record step learns the release:

- **The release step's `record-tag` and `record-commit` outputs, in the record step's environment,** chosen. The release step has found them, and a run for a branch has no other source for them, as a run for a tag has its ref. The record step still asks GitHub which branch the tagged commit is on, as [On a release branch](#on-a-release-branch) says.
- **The record step finds the release again.** It lost because it repeats `History`'s requests, a compare for each tag, and its answer could differ from the release step's when GitHub publishes a release between the two steps.

A run for a branch and the run for the tag can record one release at once, since their concurrency groups differ ([One release at a time](#one-release-at-a-time)). Each try of the record step reads the branch's tip for the heading and pushes without force, so one record commit lands, and the other run's try loses the race, finds the heading, and writes nothing ([Traps](#traps)). Putting runs for a branch in the release's group lost because every run of trunk's CI would wait for every release.

### A branch Cutter previews nothing on

A run for a branch that isn't trunk, a release branch, or a package's release branch passes. `Trigger#notice` gives the text, which `ReleaseCommand` hands to `Step#pass`: the text as a `notice` annotation and as a line of the summary, `published` and `record` set to `false`, and no other output. The run asks GitHub nothing, and so has no use for the token, whose presence only a request needs.

The reason is the one that makes an unreadable changelog a warning: a run for a branch publishes nothing and answers a question nobody asked, so it must not turn a run red. It matters more here than for a changelog. The build cop starts the caller's CI workflow on each `bisect/` branch it makes, and the release job is the last job of that workflow, so a refusal made every trial's run red whenever the trial's other jobs passed. The build cop reruns a red trial's run before it judges the trial ([A trial's failed run](build-cop.md#a-trials-failed-run)), so a bisection spent reruns on a failure that no commit caused. A caller that runs its CI on feature branches got a red release job for each ([setdef/Cutter#55](https://github.com/setdef/Cutter/issues/55)).

`Trigger` answers two queries about the run. `refusal` gives what stops a run: an event but `push` and `workflow_dispatch`, a tag by any event but `push`, and a `packages` input that Cutter can't read, which is the caller's mistake on every run. `notice` gives the text for a branch that is previewed nowhere, and nil for every other run. Only a branch can get a notice, so a tag never gets one. `ReleaseCommand` asks `refusal` first, then `notice`, so a `packages` input that Cutter can't read still stops a run for any branch, as it does for a tag. A pass for a branch would otherwise hide the mistake until the run for a tag. The options weighed:

- **Pass with a notice, and ask GitHub nothing,** chosen. The notice says what the run did and why, so a reader who opens a trial's run isn't left to guess why its summary is empty, and the run costs no request.
- **Keep stopping the run.** Lost for the reasons above: it turns red every run of a caller's CI on a branch that no one meant to release from.
- **Preview the branch as for trunk, and say the version can't be released there,** as `TaggableCommit` does for a release branch's minor version. Lost: nobody tags from a trial's branch or a feature branch, so the preview would answer a question nobody asked there. It would read the changelog and the tags for each run, say `can't release` for a commit that is on no branch Cutter releases from, and write a warning for a changelog it can't read.
- **Skip the job with an `if:` in `release.yml`, or tell each caller to put one on its job.** Lost: `Trigger`'s rule, which reads each package's prefix from the `packages` input, would be restated in a second place, as an expression. GitHub also skips each job that needs a skipped job, unless its `if:` says otherwise, so a caller's jobs after `release` would behave differently on such a branch than on a tag.
- **Write a warning instead of a notice.** Lost: nothing is wrong with the run, and a warning shows on the run's page as one.

A run for a tag is outside the choice. Whoever pushes a tag asks for a release, so a tag that Cutter can't release from stops the run, at check 5. A tag by any event but `push` stops as before, since a release of it would be made for a run that isn't the one its push started.

## Releasing a commit with no tag pushed

A run for trunk or a release branch that passed has built and tested the commit it previews, so it releases that commit itself, with no tag pushed and no second CI run, when the changelog calls for a version ([setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54)). The requirement is the Tao's: routine work needs no person, and a project nobody tags piles up unreleased commits. 1.0.0 stays a person's tag, since the version rules never pick it.

### How the build learns the version

A caller's build writes the version into what it builds, and a run with no tag has no tag to read it from. The version must be known before the build, in the same run, while `release.yml` keeps one job, the last one, and nothing is left for a caller to keep in step by hand. The options weighed:

- **A second reusable workflow, `version.yml`, whose job runs early and outputs the version,** chosen. It asks the rules that a run for a branch previews with, so the version job and the release job can't disagree on them. On a run for a tag it outputs the tag's version without a request, so a build stamps from one place on every run. It costs a caller a job, two `needs:`, and a stamp step that reads its output. Check 6 is unchanged: the version job has ended, passed, before the release job asks. ADR 0002 holds: the job checks out Cutter at `job.workflow_sha`.
- **A composite action that the caller's build job runs as a step.** It lost because `ruby/setup-ruby` inside it would change the Ruby of the caller's build job, a matrix of build jobs would run it once per job and per operating system where Cutter supports Linux alone, and it has no way to hand its answer to the release job.
- **The caller's build reads the changelog itself.** It lost because every caller would keep a copy of the version rules, and the copies drift, which the Tao says Cutter exists to end.
- **The release job builds nothing, and renames or restamps the files.** It lost because a new name changes no file's contents, and a restamp is a rebuild that no test of the run ran beside, which ADR 0009's driver rules out.
- **The early job pushes the tag, and the release job releases from it as for a pushed tag.** It lost because it tags a commit before its tests pass, which uses the version up on an unproven commit when a job fails.
- **An input that says the caller's tree already carries the version.** It lost because only projects that raise their version file with the changelog entry could release this way.

### The record of what the build was told

The version job keeps a record of what it told the build, in an artifact named `cutter-version`: the tag it named, and what it decided that from, which is Cutter's commit and the two inputs. The release step holds the release unless the record names the tag the release step would release, from the same commit of Cutter and with the same inputs. The two pins and the two inputs are the caller's to keep in step, so the check turns drift into a warning instead of a release whose files carry another version. A tag pushed between the two jobs changes the version the release step finds, and the same check holds that release too. The options weighed for the hand-off:

- **An artifact of the run,** chosen. The release job downloads it as it downloads the caller's, with the `actions: write` it holds, and the caller wires nothing.
- **The version job's outputs passed to `release.yml` as an input.** It lost because the caller would wire one job's outputs into another's inputs, a line to keep right by hand.
- **No hand-off: the release step recomputes and trusts the build.** It lost because nothing would catch two pins of different commits, or a tag pushed between the jobs.

The release job can't look inside the caller's files, so a caller whose build ignores `version` still publishes files of another version under the release's name. The how-to says so in a warning, since nothing in Cutter can.

### What holds a release back

A run releases its commit only when `release-without-tag` is `true`, the run previews one project, and a tag of the previewed version could be released from the commit. With several packages, one run's outputs and record step hold one release, so a run for trunk releases none, and says so in a notice. The holds are asked in this order, each only once those before it passed, so a run pays for a request only when nothing cheaper holds the release: the version job's record, then a tag on a later commit or another tag on this commit, then a release GitHub has published already, which goes on to be recorded or is done, then the other jobs of the run and the artifact, which a run for a tag checks too, and last whether a tag can be made.

A hold is a notice for what is nobody's fault, a warning for what a person should put right, or a line of the summary alone, and the job succeeds for each, since nobody asked for this release. The run then finishes an older release, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) says.

The options weighed for runs that end out of order:

- **No release when a tag of the project is on a commit after this one,** chosen. It asks the compare endpoint only about the tags of a version above the release before the commit, one request each until one is after it, so a run with no newer tag asks nothing. Any tag counts, released or not, since its version is used up either way.
- **Only a published release counts.** It lost because a tag whose run stopped holds its version, and the older commit would release below it.
- **Release anyway, and let the version rules sort it out.** It lost because an older commit's release, published after a newer one, would carry a lower version as the latest, and notes from before the newer release.

### Making the tag

Cutter creates the tag object with the run's token, then its reference: with the run's token where the commit's workflow files are the default branch's, and with the App's where they differ, since GitHub refused the run's token only the reference there ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)). Without an App, the release is held with a notice, and a later commit's run whose workflow files are the default branch's releases the changes. On a release branch every run may hold its release that way, which the reference says. The tag is annotated, named as a pushed tag is, with the name as its message, as the guide's `git tag -a v0.4.0 -m "v0.4.0"` makes it, and `github-actions[bot]` as its tagger, as on the record commit, so a release made this way looks the same to a caller: the tag, the release's title and notes, the record, and the outputs, with `published` and `record` set to `true`. A tag on the commit already, as after a rerun, is used, not made.

GitHub starts the caller's workflows for a tag that an App's token made, so a run for the tag follows the release. Its release job waits in the release group, finds the release published and recorded right after check 2, and ends with a notice, as [The checks](#the-checks) says, so that run is no failure.

### The input

`release-without-tag`, a boolean, `true` by default, since releasing with no person is the point; `false` keeps releases to pushed tags. The names weighed: `release-without-tag`, chosen, which says what `false` turns off in the caller's terms; `release-from-trunk`, which leaves out release branches; `auto-release`, whose `auto` says nothing of what is automatic; and `tag-only`, a negative whose `true` turns the feature off. Without the version job, the default releases nothing and says how to add the job, so a caller that changes only its pin gets no release it didn't ask for.

## Several packages in one repository

A repository may hold several packages, such as one gem for each of several libraries, each with a tag prefix, a changelog, and versions that no other package shares. The `packages` input lists them, one line each: the package's tag prefix, such as `ferro-url/`, and its changelog's path. `Packages` reads the input, and `ReleaseCommand` asks it, through `ReleaseInputs`, for the `Project` the run's tag is of. Every part of a release that reads tags or the changelog asks that `Project`, so a package's checks, version, notes, and outputs concern it alone.

- **No input is one project.** `Packages.read` gives a `SoleProject` for an input with no line, whose one `Project` has the `changelog` input's path and reads `v` tags. A caller that sets no `packages` input goes through the same objects as before, with the same answers.
- **A tag goes to the package of the longest prefix it starts with,** so a package named `a/b/` keeps its tags from a package named `a/`. A tag that starts with no prefix goes to `Strays`, a `Project` whose tag is a `StrayTag`: check 2 stops it with a message that lists the prefixes. Stopping it there, as any check does, keeps the order of the checks, and the run asks GitHub nothing before check 1 has passed. Refusing such a tag before the checks lost for that reason.
- **The input is checked before the branch is,** after the event, on a run for a branch as well as a tag: an input that gives a prefix twice, or a line with no changelog, is the caller's mistake on every run. A prefix holds only letters, digits, `.`, `_`, `-`, and `@`, in parts between slashes that don't start with a period, and at least one of them is a letter or a digit, since a package's release is titled with its prefix and an empty title is no title. The tag's name goes into the paths of requests to GitHub's API, as in `git/ref/tags/` and `releases/tags/`, so nothing in it may change a path's meaning. A slash may stay as it is: on 2026-12-01, GitHub's API answered `releases/tags/storage/v1.71.1` and `git/ref/tags/storage/v1.71.1` of the public repository googleapis/google-cloud-go with that release and that tag's ref, for an authenticated request, and `releases/tags/storage%2Fv1.71.1` with the same release.
- **A package's release is titled with its name:** its prefix without the characters at its end that aren't letters or digits, such as `ferro-url` for `ferro-url/`. Cutter can't title every package's releases from one `title` input, so it uses that input for a project's alone.
- **A package's release branch carries its prefix.** `PackageTag` returns the prefix and `release/X.Y` for a patch from 1.0.0 on, so check 5 asks about trunk and that branch, as it does for a project, and any other version about trunk alone. [The checks](#the-checks) gives the reasons.
- **The record step reads the input too,** and finds the package again from the tag, as it finds the branch again ([On a release branch](#on-a-release-branch)), rather than taking it from an output of the release step. It writes the record into that package's changelog alone, on the package's release branch and then on trunk for a tag on one, as [On a release branch](#on-a-release-branch) says. `BranchRecords` takes the `Project`, for its changelog's path and for the variables Cutter adds for the record-command besides the versions: `CUTTER_CHANGELOG` for a project, and `CUTTER_TAG_PREFIX` and `CUTTER_CHANGELOG` for a package, so that one command can raise the version files of whichever package was released.
- **The record-command's contract is four variables:** `CUTTER_VERSION`, `CUTTER_PREVIOUS_VERSION`, `CUTTER_CHANGELOG`, the path of the changelog the release is recorded in, and, for a package's release, `CUTTER_TAG_PREFIX`. Any other variable whose name starts with `CUTTER_` is Cutter's own, and may change in any release. `Project#variables` gives `CUTTER_CHANGELOG` from the `changelog` input's path, and a package's gives its own, so the command gets it from `BranchRecords` and never from the record step's environment, where `release.yml` sets the same name only for the step to read the input. The step's `CUTTER_PACKAGES`, `CUTTER_RECORD_COMMAND`, and `CUTTER_WORKFLOW_REF` reach the command through that environment, and stay out of the contract: they are the step's inputs to Cutter's own code, and documenting a variable makes it a promise to every caller.
- **A run for a branch previews each package,** in the input's order, one line of the summary apiece, with a warning for each changelog it can't read. A run for a package's release branch previews that package alone, as [A run for a branch](#a-run-for-a-branch) says. One output can't hold several releases, so `Previews` leaves `commit`, `version`, and `tag` empty for two or more packages. One package's preview is a `Preview` alone, so its outputs hold its release, as a project's do. Giving the outputs as JSON, one entry for each package, lost: it would change what the outputs hold for a caller depending on its input, and no caller has needed it.

## Which jobs count

Check 6 lists the run's jobs with `filter=latest` and leaves out exactly one: the job whose `id` is the release job's `job.check_run_id`, which the workflow passes in as `CUTTER_CHECK_RUN_ID`. Every other job counts, whatever its name, and counts as passed only with the conclusion `success`.

No rule by name works. GitHub lists the release job under the caller's job name, a slash, and the called job's name, as `release / release`, and a caller's job may carry that same name, so a rule by name could leave out a job of the caller's.

A job that needs the release job isn't listed yet when the release job asks, because GitHub creates it only once the release job has finished. So the `announce` job in the reference's examples doesn't count, and doesn't have to. A job that runs beside the release job, because the caller left it out of `needs:`, is listed as `in_progress` with no conclusion, so it stops the release. That is the rule the reference gives callers: every other job goes in the release job's `needs:`.

A repository of several packages keeps the rule exact by calling the release workflow from one job, with every package in its `packages` input. A run for one package's tag then has one release job, as a run of one project does, and every other job is the caller's, so a failed or skipped job of any kind still stops the release. A caller of one project sets no new input and relies on nothing new. The shapes weighed:

- **One job, with every package in one input,** chosen. Check 6 stays as it is. Cutter sees every prefix, so it can stop a tag that starts with none of them, which a job given one package can't. A run costs one runner, whichever package it releases.
- **A job for each package, each with its tag prefix.** In a run for one package's tag, every other package's job runs too. If it stops, the release stops. If it passes without releasing, a tag with an unknown prefix passes every job and nothing stops it. If the caller's `if:` skips it, check 6 counts the skipped job as failed, and leaving skipped jobs out of check 6 would let a skipped test job through.
- **A job for each package, each needing the one before.** A job that a later job needs is finished when the later one asks, so check 6 holds. It lost because no job is given every prefix, so a tag of an unknown prefix passes, because each job takes a runner one after another, and because the order is a fact each caller has to keep right by hand.
- **A separate workflow for each package's tags.** Each such workflow runs apart from CI, so check 6 holds there, but it must test and build its package again, apart from the CI run that tested the commit, which [ADR 0009](../decisions/0009-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md) rules out.

The facts behind these rules come from probe runs recorded in [setdef/Cutter#2](https://github.com/setdef/Cutter/issues/2) and [setdef/Cutter#3](https://github.com/setdef/Cutter/issues/3), on GitHub-hosted runners in a public repository:

- In a called workflow's job, `job.check_run_id` equals that job's `id` in the run's job list.
- The list includes the job that asks, as `in_progress`, and lists a called workflow's job under the calling job's name, ` / `, and the called job's name.
- A job not yet started is `queued`, a job held by a concurrency group `pending`, and a job whose `if:` was false `completed` and `skipped`.
- After a rerun of failed jobs, `filter=latest` lists each job once, on the latest attempt: the rerun jobs with their new conclusions, and the jobs that had passed copied with their old ones. `filter=all` lists every attempt.
- In a public repository the endpoint answered with no permissions at all. GitHub's docs give `actions: read` as the permission it needs in a private one, which the caller's `actions: write` covers.

## The release before a tagged commit

The version and the notes each compare the tagged commit with the release before it, and they count that release differently. Both look only at tags named `v` plus a version whose commits come before the tagged commit in its history; a tag on the tagged commit itself comes before it in no history, so a tag pushed again with the right version follows the same release the wrong one would have.

- **For the version,** the release before is the highest such tag, whether or not GitHub has a release of it. A tag never moves, so once a run for `v0.4.0` has stopped, the version `0.4.0` is used up: the next release must be another version, and nobody has to delete the tag to go on.
- **For what's new,** it is the highest such tag that GitHub has a published release of. When a run for `v0.4.0` stops, its entries were never published, so they must not vanish from the next release's notes.

`History` finds both by sorting the tags by version, highest first, and asking GitHub whether each comes before the commit, one compare request apiece, until one does. It remembers each answer, so the second search repeats no request.

`History` reads each tag's name through the `Project` it is given, so it counts only that project's tags. A repository's one project has tags named `v` plus a version. A `Package`, one of several in a repository, has tags named its tag prefix, `v`, and a version, such as `ferro-url/v0.3.0`, and its history holds no other package's tags and no `v` tag: two packages at one commit can release different versions, or one can release and the other not, so another package's tag says nothing of this one's last release. `Tag` takes the prefix, empty for a project, and reads the version after it.

Cutter never picks 1.0.0, so `CalledVersion` also accepts `1.0.0` after a `0.X.Y` release: that tag is a person's choice, and a tag ruleset, not Cutter, limits who may push it.

## What a release listed

What a release listed is the set of entries under `## [Unreleased]` in the changelog at its tagged commit. The new entries at the commit being released depend on whether that commit's changelog already has the earlier release's record. A level-2 heading `## [X.Y.Z]`, with or without a date, for the earlier published release's version means the record commit has moved that release's entries under it, so every entry under `## [Unreleased]` is new. Without the heading, the commit comes before the record commit, and the new entries are those left after taking away, one for one, the entries under `## [Unreleased]` at the earlier release's commit. That is a multiset difference, so two entries of one text here and one there leave one new. Entries compare by their text alone, not by their heading or their place.

The heading settles the first case because a record commit empties what a release listed from `## [Unreleased]`: a text found there again was written again, for a later change, and comparing it with the earlier commit would drop it. Before the record commit, `## [Unreleased]` still holds what the release listed, and only the difference is new. An entry moved from one heading to another stays the same entry. No release's notes have to be stored anywhere: the tags, the releases, and the changelog's history hold everything.

Cutter reads the changelog at the tagged commit strictly, and at the earlier release's commit leniently. A release made before the project used Cutter may have had no changelog, or no `## [Unreleased]` heading. Every entry then counts as new, rather than every later run stopping on a file nobody can change.

## The changelog reader

The reader in `Changelog`, `ChangeGroup`, and `Entry` is written for Cutter, because it needs one section of one format. A full CommonMark parser lost to ADR 0002, which rules out a Markdown gem at run time.

It strips one UTF-8 byte-order mark from the start of the file before anything else, since an editor that writes one would otherwise hide a `## [Unreleased]` on the first line. It reads:

- the lines after `## [Unreleased]`, up to the next heading of level 1 or 2;
- the `###` headings in them;
- each list item at the start of a line under a heading, with the lines a Markdown list item takes: indented lines, blank lines between them, and text right after one of its lines. Keep a Changelog's changelog writes entries with all of these.

It skips every line from a line that opens `<!--` to the line that closes `-->`, and every line of a fenced code block, with backtick or tilde fences as CommonMark defines them, so that no line of either becomes an entry, a heading, or part of one. A comment or fence that is never closed runs to the end of the file, as it does in CommonMark, and a heading inside one doesn't end the section. It skips any other text in the section, such as a paragraph or a link's definition. Refusing a paragraph lost because Keep a Changelog's changelog has one under a release's heading.

It refuses a `###` heading that isn't one of Keep a Changelog's six, and an entry before the first heading. Reading such an entry as a patch lost because it gives a wrong version silently: a `### Breaking` entry would get a patch release, and nothing would warn anyone. A refused changelog stops the run, and the message gives the heading.

## Writing the record into the changelog

`RecordedChangelog` writes a release's record into the changelog at trunk's tip. It is a pure function of that text and a `ReleaseRecord`: the tag, the day the release was published, the entries the tagged commit listed, and the repository's page for the links. Its tests run in memory.

It finds the section, its entries, and its hidden lines as the reader does, through `VisibleLines` and `ListItem`, so the two agree on which lines are entries and what each entry's text is. It then edits the lines by their places, so every line it doesn't take away stays as it was, comments and code blocks included. Rebuilding `## [Unreleased]` from the entries lost, because it would drop the paragraphs, comments, and link definitions the reader skips.

- **Entries go by their text,** one for one, as many times as the tagged commit listed that text, so an entry written again after the tag stays. That is what [What a release listed](#what-a-release-listed) needs: after the record, `## [Unreleased]` holds none of what the release listed. With an entry go the blank and indented lines after it, up to the next line at the margin, since an indented line is still part of a Markdown list item. A `###` heading goes when nothing at all is left under it, not even a comment.
- **The dated section holds the release's notes:** the tagged commit's entries that are new since the published release before it, as [What a release listed](#what-a-release-listed) counts them, written as the notes write them, not the lines at trunk's tip. An entry moved by hand since the tag still gets into the section, once. The entries that go from `## [Unreleased]` are all those the tagged commit listed, new or not. The two differ when the tagged commit comes before the earlier release's record, as every commit of a release branch cut from a tag does: `## [Unreleased]` on `release/1.0` still lists 1.0.0's entries, which belong in no section of 1.0.1's, and which must leave `## [Unreleased]`, or the next release from the branch would count them as new.
- **The footer is the run of blank lines and link definitions at the end of the file.** The dated section goes before it, even when `## [Unreleased]` is the only section and the footer is in it. The `[Unreleased]` link keeps its label's case, since Keep a Changelog writes it as `[unreleased]`. Without one, both links go before the first link of a version, as Keep a Changelog orders them.
- **The text keeps its form:** its line ending, LF or CRLF; a byte-order mark; a line ending at the end, or none. Between the parts it writes, it puts one blank line.

## The caller's repository, through the API until the record

Until a release is published, the release job reads the caller's repository only through GitHub's API: the tags, the compare endpoint for history, and the contents endpoint for the changelog. It checks out nothing of the caller's and runs none of the caller's code, so nothing the caller committed can run with the token while the checks decide. Only the record step, after the release is published, checks out a branch: the one the tag is on, and trunk too for a tag on a release branch. The only code of the caller's it runs is the `record-command`, which the reference documents as the caller's own step ([The record commit](#the-record-commit)).

The adapter follows a `next` link from GitHub's `Link` header only when its scheme, host, and port are those of `GITHUB_API_URL`. Every request carries the token, so a link to another host would hand it over. A link to another address raises `GitHub::Error` with the address it refused, and the run stops with the message `ReleaseCommand` writes for any GitHub error. The upload URL that GitHub gives for a release is on another host, `uploads.github.com`, and isn't a `Link` header, so this rule doesn't cover it.

A path from the caller, the `changelog` input, goes into the contents URL part by part, each part percent-encoded. A part that is empty, `.`, or `..` is refused, since resolving it would send the request to another part of GitHub's API with the run's token.

Cutter tells a file from a folder by the media type GitHub answers with. It asks the contents endpoint for `application/vnd.github.raw+json`, and reads the body as the file's bytes only when the answer's `content-type` starts with `application/vnd.github.raw`. Checked against this repository on GitHub's API on 2026-11-28, unauthenticated, with `X-GitHub-Api-Version: 2022-11-28`, GitHub answered a request for `CHANGELOG.md` with 200 and `content-type: application/vnd.github.raw+json; charset=utf-8`, and a request for the folder `docs` with 200 and `content-type: application/json; charset=utf-8`. Cutter reads the second as no file.

## Publishing through a draft

The adapter publishes in five steps. It deletes each draft of the tag that an earlier run left. It creates a draft release of the existing tag, with the title and notes and no target commit. It uploads each of the artifact's files. It writes `SHA256SUMS` and uploads it last, unless the release has no files ([A release with no files](#a-release-with-no-files)). Then it publishes the draft.

- **No target commit,** because GitHub refuses one from the run's token when the target commit changes a workflow file compared with the default branch, which is the problem ADR 0009 solves.
- **A draft,** because nobody sees a release without its files and notes, and because a repository whose releases GitHub keeps immutable once published can still take files on a draft. `gh release create` does the same when it creates a release with files.
- **`SHA256SUMS` last,** because GitHub may store a file under another name than the one it was sent under (it renames a name with special characters, or a leading or trailing period), and only its answer to each upload gives the stored name. The checksums must list the stored names, or `sha256sum --check` fails on the files as people download them, so they can only be written once every other file is up. The port's `publish_release` yields the stored names to a block for this.
- **Stale drafts are deleted before the run's own is created,** once every check has passed. GitHub's endpoint for a release by tag finds only a published release, so check 9 can't see a draft; only the list of the repository's releases holds drafts, and only for a token with push access. The list is the cost: one request for each hundred releases. A draft is deleted by its ID, and the run says so on standard error with the ID.
- **A failed upload or publish deletes the run's own draft,** as far as it can, so that the next run needs no cleanup, and the message says whether the release was published. The exception is a publish request that got no answer: the release may be published, and deleting a published release by its ID would undo the run, so nothing is deleted, the message says the release may be published, and the next run finds it at check 9 if it was and deletes the draft if it wasn't.
- **A name with a newline or a backslash is refused** before any upload, since `sha256sum` writes such a name in an escaped form these lines don't use. Refusing is simpler than escaping, and no release file needs such a name.

A symbolic link in the artifact stops the run before anything follows it, since it could point outside the artifact's folder and publish a file the caller never meant to. Every entry is checked before `File.file?` follows any link.

The adapter makes no retries. Each request has a time limit, 10 seconds to connect and 60 for each read and write, and writes its method and URL to standard error first. A failed request ends the run with a message to run the job again.

## A release with no files

A project that people install from its git tag builds nothing to publish, and GitHub attaches the tagged tree to every release as its source code archives ([setdef/Cutter#62](https://github.com/setdef/Cutter/issues/62)). The input was required, and a release stopped for an artifact that held no file, so such a project had to upload something only to satisfy Cutter. The input is optional now, and empty by default. With it empty, the release has its notes and no files, not even `SHA256SUMS`, and goes through the same draft as any release.

[ADR 0009](../decisions/0009-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md)'s driver, that a release publishes exactly the files CI built and tested for the released commit, holds with no files: CI built none, and the release publishes none.

Three things differ from a release with an artifact, and nothing else does:

- **An empty input gives the publication an artifact with no problem and no files.** Check 10 then passes, and nothing is uploaded. The input is the only thing that says there is no artifact, so the choice sits where the inputs are read, and neither the artifact nor the publication tests for an empty name.
- **The download step is skipped,** by `inputs.artifact != ''` in its `if:`. `actions/download-artifact` downloads every artifact of the run when its `name` is unspecified, as its `action.yml` says at the commit `release.yml` pins. Whether an empty `name` counts as unspecified isn't something Cutter relies on: with no artifact named, the step has nothing to download and nothing reads its folder, so it doesn't run.
- **No `SHA256SUMS` is made** when the files are none, so none is uploaded. A file that lists no file says nothing, and a reader who runs `sha256sum --check` on it would see a pass for nothing.

A named artifact that holds no file still stops the run, at check 10. Naming an artifact and uploading nothing is a mistake, and a project that means to publish no file leaves the input out. Treating an empty artifact as no files lost for that reason: a build that failed to produce its files, whose upload step the caller set to `if-no-files-found: ignore`, would publish a release with no files and no warning.

The options weighed:

- **An artifact of its own for an empty name,** chosen. Each part keeps one job, and the case is a small object beside the artifact that reads a folder.
- **A branch in the artifact for an empty name.** Lost: the artifact reads a folder and checks it, and an empty name would make it also stand for no folder, with its check and its files each testing for it.
- **No artifact at all in the publication.** Lost: the publication would test for none in each place it reads the artifact, and the artifact's type would be optional in the signatures.
- **A second input, such as `files: false`.** Lost: a second way to say that there is nothing to publish, beside an input that already says what to publish.
- **Publish `SHA256SUMS` with no lines.** Lost: an empty file that people download and `sha256sum --check` reads as passing, for nothing.

## One release at a time

The release job's concurrency group is one name for every tag run, `cutter-release`, with `cancel-in-progress: false` and `queue: max`, and with `release-without-tag` set to `true`, for every run for trunk or a branch whose name holds `release/`, since such a run may release. Any other branch run gets a group named for its run ID, so it never waits for a release, and nothing waits for it. The expression only approximates the branches Cutter releases from, since restating `Trigger`'s rule there lost, as [A branch Cutter previews nothing on](#a-branch-cutter-previews-nothing-on) says; a branch it misjudges costs at most a wait.

Without the one group, a release could read the repository's tags and releases while another release changes them. A run for `v0.4.1`, on a commit after `v0.4.0`'s, counts the tag `v0.4.0` for its version but counts only a published release for its news, so while `v0.4.0` is still publishing, `v0.4.1`'s notes would list `v0.4.0`'s entries again. GitHub's default for a concurrency group lets a newly queued run cancel one already waiting; `queue: max` lets up to 100 wait instead, so a third tag never cancels the second.

## The record commit

After `exe/release` publishes, the next step of the same job runs `exe/record`, only when the release step's `record` output is `true`. That output is `true` after a release it published, for a published release whose record trunk's changelog lacks, as [The checks](#the-checks) explains, and for a recorded release that `stable` lags behind; `published` is `true` only for a release this run published. In a run for a branch, it is `true` for a release that the run finishes, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) says, and the record step takes that release's tag and commit from the release step, where a run for a tag takes the tag it is for, and that tag's commit. It is a step and not a job of its own, because check 6's rule is exact only while `release.yml` has one job (see [Traps](#traps)).

`RecordStep` reads, through the port, the branch the tagged commit is on, the entries the tagged commit listed, the new ones among them, and the version before the release. `BranchRecords` turns them into one `Recording` for each branch the release is recorded on, each with a `Checkout` of that branch, as [On a release branch](#on-a-release-branch) describes. `Recording` makes up to three tries. Each try fetches the branch's tip, writes the changelog with `RecordedChangelog`, runs the command, stages every change, stops on a change under `.github/workflows/`, commits as `github-actions[bot]`, and pushes without force. A push git refuses because the branch has commits the push lacks is a lost race, and the next try starts from the new tip; any other refusal stops the record. Once a push lands, the step starts the caller's workflow on that branch through the port, since GitHub starts no workflow for a push made with the run's token. The workflow is the file that `github.workflow_ref` names, the caller's workflow whose run is releasing.

### On a release branch

A tag on `release/X.Y` is recorded twice, each in a commit of its own with the same message: first on the release branch, with the `record-command`, and then on trunk, without it. Trunk's record is a `CopiedRecord`: it adds the dated section and the release's link, takes nothing out of `## [Unreleased]`, and leaves the `[Unreleased]` link alone, since the release branch's tag is in no history of trunk's and the link still compares from trunk's own last release. Trunk's version files are trunk's, so no command runs there. The dated section goes where the record puts any section, right after `## [Unreleased]`, so trunk's changelog lists its releases newest first by date, and `1.0.1` comes above `1.1.0` when it was released later.

A package's tag on its release branch, such as `invoice/v1.0.1` on `invoice/release/1.0`, is recorded the same way, in that package's changelog alone: the branch name is the only difference, and `ReleaseBranch` gives it.

The release branch goes first because trunk's heading is the sign that check 9 reads. When the release branch's record stops, trunk gets nothing, and a rerun records both. When trunk's record stops after the release branch's landed, a rerun finds the release branch's heading, writes nothing there, and records trunk. A workflow that doesn't start on the release branch stops nothing: its record commit has landed, so trunk is recorded next, and the step warns and succeeds, as [A record commit with no CI run](#a-record-commit-with-no-ci-run) says.

The record step finds the branch again, with the same check object as the release step, `ReleaseBranch`, at the cost of one or two compare requests. Passing it from the release step in an output lost: it adds a step output and a variable to the workflow that only Cutter reads, and the record step would have to trust its value, where asking GitHub again can't disagree with the commit's history. A tagged commit that is on no such branch by the time the record step asks, as when someone deleted the branch in the meantime, stops the record with the check's message.

Both checkouts are in the one temporary folder, one after the other. Each fetch starts with `git init`, fetches that branch's tip, checks it out with force, and cleans the folder, so the trunk record sees nothing of the release branch's.

### Making and pushing the commit with git

`Checkout` makes and pushes the commit with `git` on the runner, in a temporary folder of its own: `git init`, a fetch of the branch's tip at depth 1, a forced checkout of it, and `git clean -ffdx`, the same on every try, so no try sees what an earlier one changed or left. The options weighed:

- **git from a checkout,** chosen. A try costs no REST request, and the record-command needs a working tree of trunk's tip on every try anyway. git finds a lost race the way GitHub's server does, against the branch's tip that the server advertised. `Checkout`'s tests push to bare repositories in temporary folders and see git's own refusals, and `RecordStep`'s tests run against an in-memory checkout.
- **The Git Data API:** a blob for each changed file, a tree, a commit, and a ref update without force, from the checkout's changed files. It lost because each try still needs trunk's tip on disk for the record-command, and fetching a private repository's tip needs git with credentials, or a tarball Cutter would unpack and compare with the command's result file by file, which is code that git already is. It costs four requests a try and one for each changed file. It would have given the commit GitHub's verified signature (see [Traps](#traps)).
- **git with the token in the remote's URL, in an `http.extraHeader`, or in the credentials `actions/checkout` persists:** each puts the token on a command line or in `.git/config`, which [CONTRIBUTING.md's Security section](../../../CONTRIBUTING.md#security) forbids.

The token reaches git through a file. `Credentials` writes `https://x-access-token:TOKEN@github.com` to a file in a new temporary folder that only the runner's user can read, and gives git `-c credential.helper= -c credential.helper=store --file=PATH`, so that git's own store helper reads it and no other helper is asked. The folder is deleted as soon as each fetch or push returns, so it doesn't exist while the record-command runs. Neither git's command line, nor its environment, nor the checkout's `.git/config` holds the token. An askpass program lost to the store helper: it is a script Cutter would have to write and git would run, to read the same file.

Each fetch and push says on standard error what it is about to do, and gives git `http.lowSpeedLimit` and `http.lowSpeedTime`, so that git ends a transfer that runs under 1,000 bytes a second for 60 seconds. [CONTRIBUTING.md's Security section](../../../CONTRIBUTING.md#security) says every network request gets this announcement and a time limit. The limit covers a transfer that stalls. The time to connect is left to git and curl, since git has no setting for it.

git runs with `GIT_TERMINAL_PROMPT=0`, so it never waits for a password, and with `LC_ALL=C`, so its answer to a push is in English. The author and committer go in git's variables, which git takes over every setting. GitHub's documentation says that variables set in an `env` context at the workflow level of a caller are not propagated to the called workflow, and says nothing of a caller's job-level `env`, so nothing here rests on what a caller sets.

The facts the record rests on come from probe run [46113789001](https://github.com/setdef/Cutter/actions/runs/46113789001), on the deleted branch `probe/5-record-push`, on `ubuntu-24.04` with git 2.56.1:

- A fetch at depth 1 and a push with the run's token, through a store helper's file, both worked, and the push started no workflow run.
- With `--porcelain`, git answered each refused push with a line that starts with `!`, then the refs and the reason, separated by tabs. The reason was `[rejected] (non-fast-forward)` for a push behind a commit the clone had, `[rejected] (fetch first)` for a push behind one it lacked, and ``[remote rejected] (refusing to allow a GitHub App to create or update workflow `.github/workflows/probe-5.yml` without `workflows` permission)`` for a push that changed a workflow file.
- The clone's `.git/config` held no credential, and the runner's `/etc/gitconfig` sets only git-lfs's filters.
- GitHub's workflow dispatch endpoint, called with the run's token and `actions: write`, answered 204 and started run [46113800535](https://github.com/setdef/Cutter/actions/runs/46113800535), whose actor was `github-actions[bot]`.

### A record that stops

The release stays published whatever the record does. A record that stops writes its message as a warning and in the step's summary, and the step succeeds. A later run records the release: a run of the job again, since a rerun passes checks 1 to 8, finds the release published with no heading on trunk, and goes on to the record step, and the next run for the branch the tag is on, as [Finishing a release on a later run](#finishing-a-release-on-a-later-run) says.

So a stop that a later run can put right ends with `; a later run of the release job records it`, which `RecordAgain` adds: a record that lost every race, a git fetch or push that failed, and a GitHub error before the record commit that a later run may not meet again, as a 5xx, a rate limit, a request to try again, or no answer. A stop that a later run repeats keeps its message alone: a `record-command` that failed or changed a workflow file, a changelog on trunk that isn't a file, isn't UTF-8, or has no `## [Unreleased]` heading, a push that GitHub refused, a request before the record commit that GitHub refused with a 4xx that asking again doesn't change, and a git command other than the fetch and the push that failed. Each later run for the branch warns again, until a person puts the cause right.

The step succeeds for both kinds of stop, as [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56) requires: once GitHub has published a release, Cutter fails no run for work it can finish on a later run, and the summary says what is left. The options weighed:

- **A warning, a line of the summary, and success, for every stop,** chosen. Nobody has to act for a stop that a later run puts right, and a stop that a later run repeats shows as a warning on every run for the branch until a person puts the cause right.
- **A failed step, as before.** It lost because the failure leaves the record to a person who may never see it, as a person whose GitHub notifications are off doesn't, and a later run finishes the record anyway.
- **A failed step only for a stop that a later run repeats.** It lost because a red run is no more seen than a warning by a person who doesn't open the run, and every later run for trunk would then fail too, for a release that is published, until the cause is put right.

### A record commit with no CI run

When GitHub doesn't start the caller's workflow on a record commit, the record step doesn't stop. The record commit is on its branch, so a rerun would find nothing left to do after check 2, or go on only to move `stable`, and the commit would still have no run. `RecordReport` writes GitHub's answer as a warning and a line of the summary, with the record commit and that the branch's next run of the workflow tests it, and the step succeeds.

The record commit changes the changelog and what the `record-command` changes. The caller's CI runs for every push to the branch, so its next run there tests the record commit with the commits after it, as a batch, and the build cop judges that run as it judges any other ([Bisecting](build-cop.md#bisecting)). The options weighed, against [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter), that routine work Cutter can finish later never falls to a person:

- **Warn, succeed, and leave the commit to the branch's next run,** chosen. It needs no state and no request, and a person who reads the run sees which commit no run has tested yet.
- **Fail the step,** as before. It lost because a failed run leaves to a person work that the branch's next run does anyway, and a person who has GitHub's notifications off never sees the failure.
- **Start the workflow on the record commit from a later run of Cutter.** It lost because a later run would have to find a record commit with no run, by listing the branch's runs, for a commit the next run of the branch tests anyway. A run started on a branch tests its tip, not the record commit, once anyone has pushed after it.

### Pages that run ahead of the releases

The user pages are written ahead of the code, as its requirements, and a project that pins a release reads that release's pages. So a part that a page describes before a release has it starts with one line: `Not in v0.2.0 or earlier: [setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56).` The version is the newest release whose commit the examples in the pages pin. The line links the issue that builds the part, and in a table row it goes in the row's description. Whoever writes a part ahead of its code adds the line with it.

A release is a tag on a commit that already exists, and the SHA of that commit depends on its content, so the commit can't contain it, so the examples in the pages at the tag still pin the release before it. An example that uses a part of the release fails on that pin, and the line is what warns the reader. The line gives the release before the tagged one, so it stays true at the tag: it says that v0.2.0 and earlier lack the part, and says nothing of v0.2.1, so a reader who pins v0.2.1 doesn't skip a part that v0.2.1 has. Tagging changes no page.

After you tag a release, make one docs commit that raises the pin in every example to the release's commit, as [Pinning Cutter](../../reference/README.md#pinning-cutter) says. The same commit does two more things:

- It removes the line of every part whose code the tagged commit has.
- It changes the version in every line left to the tagged release's.

Until that commit lands, an example that uses a part that no release has keeps the pin of the newest release, below the part's line.

## Moving `stable`

From 1.0.0 on, `stable` follows the highest release, so that a caller can make it the default branch. `StableBranch` decides whether a release moves it, and `StableMove` moves it, as the record step's last act, once the release is recorded on every branch. The record step moves it even when the caller's workflow didn't start on a branch, since the record commit landed there, and doesn't move it after a record that stops, since the rerun that puts the record right moves `stable` too.

A release moves `stable` when its tag is a project's, of a version from 1.0.0 on, and GitHub has a published release of no higher version. The check costs a release request for each higher tag, and none for the newest release. A higher tag that GitHub has no release of, as for a tag whose run stopped, doesn't count. Deciding by the tags alone lost: a stopped run's tag would hold `stable` back until a release above it, and the version a tag uses up is not a release.

The highest release needn't descend from the one `stable` points at, so `GitHub::BranchRef` updates the branch with `force: true`, or creates it when GitHub answers 404 for it. It is the one ref update Cutter forces. A fast-forward lost: a release from trunk after a fix released from `release/1.0` doesn't contain that fix's commit, and GitHub would refuse it. A push with git lost to GitHub's API for references, as it did for the build cop's `bisect/` branches: a push needs the commit fetched first, and changes nothing about which token GitHub refuses.

### Which token moves it

GitHub refuses the run's token a ref at a commit whose workflow files differ from the default branch's ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)). So the run's token moves `stable` when the released commit's folder `.github/workflows` is the same as the default branch's, and a GitHub App's token moves it when they differ, as the build cop uses its App only where GitHub refuses the run's token ([ADR 0005](../decisions/0005-the-build-cop-uses-a-github-apps-token-only-where-github-refuses-the-runs-token.md), [setdef/Cutter#44](https://github.com/setdef/Cutter/issues/44)). Without an App, `StableMove` tries nothing: it writes a warning and a line of the summary that say `stable` stays where it is and why, and the step succeeds, since the release is published and recorded. When the branch points at the commit already, it asks nothing about the workflow files.

`GitHub::WorkflowFolder` finds the difference from GitHub's contents endpoint: it lists `.github` at the commit and, with no `ref`, at the default branch's tip, and compares the type and SHA of the `workflows` entry in each. A folder's SHA is its tree's, so two requests cover every file under it, at any depth. The options weighed:

- **The `.github` listings at both, compared by the folder's tree,** chosen. Two requests, and no checkout, and the default branch needs no name, since the endpoint lists it when no `ref` is given.
- **The `.github/workflows` listings, compared file by file.** It lost because it gives the same answer for more code, and a folder inside it would need a listing too.
- **git, in the record step's checkout.** It lost because that checkout holds one branch's tip at depth 1, so it would fetch the released commit and the default branch's tip, with every file, and ask the server for the default branch's name first.
- **The compare endpoint.** It lost because it compares the commit with the merge base, not with the default branch's tip, and lists at most 300 files.
- **The run's token first, and the App's after a refusal.** It lost because GitHub's 403 says only `Resource not accessible by integration`: the App's token would be used after any refusal, such as a rule of the branch's, and every move without an App would fail first.

The comparison counts a file that only the default branch has, though #15 didn't settle whether GitHub counts one: GitHub accepted a ref at a commit with no workflow folder at all. So it may take the App's token, or leave `stable` without one, for a move the run's token could have made; it never tries the run's token for a move GitHub refuses on any rule #15 found.

### The App's key

The release workflow takes the build cop's three App settings, with the same names and meaning: the `app-id` input, the `app-private-key` secret, and the `app-environment` input, which the `release` job names as its environment in the object form with `deployment: false`, as the build cop's job does ([The GitHub App](build-cop.md#the-github-app)). One App serves both. The record step and the release step get the key, on standard input after the token, through `printf`, with `env -u` leaving both out of Ruby's environment, so the `record-command` that Ruby starts has neither. Both use the build cop's App code, so the token is minted, and masked with `::add-mask::`, only when a move of `stable`, or a tag of a run for a branch, needs it.

`GitHub::App#problem` stops the move, after the record, only when the move needs the App, with a warning, and the step succeeds. The build cop stops at once for an App with a problem, and the record step can't: a run of the job again runs the workflow file of the tag's commit, so an App that the caller misconfigured there would keep every run from recording a published release.

The options weighed for the key:

- **On standard input after the token, read by each step that may mint,** chosen. It is how the build cop gets the key. The release step held no key until it made tags ([Making the tag](#making-the-tag)).
- **The key for the record step alone, and the tag made there.** It lost because the release is published in the release step, and GitHub needs the tag before the release.
- **The App's token minted by an action in a step before Cutter's.** It lost for the reasons ADR 0005 gives: a token minted on every run, which reaches Cutter's step through an environment variable.
- **The App held by `RecordStep` beside the port, as the build cop's `Command` holds it.** It lost because the move goes through GitHub's API and not through git, so the deciding code would build a `BranchRef` over a `Connection`, where only the adapters build one.

GitHub puts a whole job in an environment, so every run of the `release` job is in it, a run for a branch included, and the environment's protection rules apply there too. A second job for the record step, with the environment, lost to check 6's rule that `release.yml` has one job ([Traps](#traps)).

### A run again

A run that finds the release published and recorded ends after check 2, with a notice and no failure, unless `stable` lags, and asks GitHub about `stable` only for a release due to move it. When it lags, the run publishes nothing and goes on to the record step, which writes no commit, since each branch records the release already, and moves `stable`. So a move that stops, as for a request GitHub refused, ends with `; a later run of the release job moves stable`, and the record step writes it as a warning and succeeds, as a record that stops does ([A record that stops](#a-record-that-stops)): a run of the job again moves `stable`, and so does the next run for trunk while `stable` lags ([Finishing a release on a later run](#finishing-a-release-on-a-later-run)). Sending every run for a published release on to the record step lost: a run of the job again for an old release would check out each branch to find its heading.

## Issues for a person

A run that leaves a release's work undone, where no later run does it by itself, files an issue in the calling repository and succeeds, so that a person hears of it without opening the run ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)). How an issue is found, written, and closed with no state is [the design of Cutter's issues](issues.md); this section says which runs of the release workflow file one, and for what. `ReleaseConcerns` holds the issues' keys and words.

- **A release, `release` and the tag's name.** A run for a tag files it when a check stops the run, and the run succeeds. The record step files it when the record stops for a cause that a later run meets again, which [A record that stops](#a-record-that-stops) lists, and when the record loses every race, since the record didn't happen though a later run tries again. It files it too when GitHub refuses a request before the record commit with a status that `GitHub::Error#repeats?` says a later run gets as well, as for a token that may not read the changelog, and judges that refusal as it judges the move of `stable`. A record that stops because GitHub failed in any other way, or git failed to fetch or push and GitHub gave no refusal, files nothing. The record step closes the issue once the release is recorded on every branch, and so does a run for the tag that finds the release finished.
- **`stable`, `release stable`.** The record step files it when `stable` stays behind for want of a GitHub App, when the App has a problem, and when GitHub refuses the move with a status that `GitHub::Error#repeats?` says a later run gets too, and closes it once `stable` points at the release. A rate limit is no such refusal, though GitHub gives one as a 403: `Response` raises `GitHub::Limited` for any answer with the headers of a rate limit, whether or not the request asked for `GitHub::Rejected`, and `Limited#repeats?` is false, since the limit clears with time. The move's requests don't ask for `Rejected`, so the status alone would have told a limit from a refusal of the caller's setup.
- **A commit with no App, `release app`.** A run for a branch that can't tag its commit because its workflow files differ from the default branch's and the caller gave no App holds the release with `Hold.app`, which files it. Once `stable` is the default branch, every commit after a change to a workflow file differs from it, so such a project releases nothing from a branch without an App ([setdef/Cutter#63](https://github.com/setdef/Cutter/issues/63)). A run that publishes a release, for a tag or for a branch, closes it.

A run for a tag that a GitHub error stops files nothing and fails as before: telling a refusal that repeats from one that doesn't would take the release's requests asking for `GitHub::Rejected`, as the build cop's do, and a person reruns the job. `RecordStep` and `StableMove` keep what they find in an `Issues::Tally`, which hands the desk everything once, so the record step lists the issues once.

### The options weighed

Each is judged against the requirement, one issue for each problem a run leaves for a person, closed once a later run finds it gone, with no state ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)).

- **One issue for each tag's release, whether a check, the record, or a lost race left it,** chosen. Each is the same work, the release of one tag, so a person reads one issue while it lasts, and the record step that finishes it closes it.
- **An issue for the checks and another for the record.** It lost because a tag whose check stopped a first run and whose record stopped a rerun would hold two issues for one release.
- **Closing a tag's issue when a later tag is released.** It lost because no run can tell that a person gave up on a tag from the tags alone, so the issue of a tag nobody releases stays for a person to close.
- **Filing for a GitHub error of a tag run's checks.** It lost for now because the release's requests raise `GitHub::Error` for every status, so a 5xx would file an issue that the next run, a person's rerun, has no reason to need.
- **`Hold.app` with its concern, and `Hold::RELEASED`, which closes it,** chosen. `PreviewInputs` hands the run's hold back, and the hold settles with the desk, so `UntaggedHold` and `CommitTag` decide what the run holds and hold no desk.
- **A `Tally` that `RecordStep`, `RecordReport`, and `StableMove` share,** chosen. Each keeps there what it found, and the desk lists the repository's issues once a run.

## Carrying fixes to release lines

From 1.0.0 on, Cutter carries each fix to every release line that lives, with no person involved ([setdef/Cutter#59](https://github.com/setdef/Cutter/issues/59), after [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter)). The terms are these:

- **A fix** is the one commit on trunk that adds an entry under `### Fixed` or `### Security` in `## [Unreleased]`. In trunk-based development a fix is one commit with its test, its patch, and its changelog entry.
- **A release line** is a minor version X.Y from 1.0.0 on, once a newer minor or major version has released. It begins when that newer version releases, and Cutter cuts `release/X.Y`, or a package's `<prefix>release/X.Y`, from the newest tag of X.Y then. It lives while its branch exists. Only a person or an agent deletes the branch, which retires the line, and a person or an agent who pushes a fix of the line's own, or cuts the branch again, is in control of it.
- **Carrying a fix** is cherry-picking it with `-x` onto each living line, once it has released from trunk. The line's CI tests it, and the line's passing run releases the patch, as [Releasing a commit with no tag pushed](#releasing-a-commit-with-no-tag-pushed) says of any run for a release branch.
- **What a line lacks** is every fix on trunk since the line began, up to trunk's newest release, whose SHA is in no line `(cherry picked from commit SHA)` of a commit on the line. The branch's history is the record, so nothing is stored between runs ([ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)'s rule, which the release workflow keeps too).
- **A broken line** is one whose tip's CI run failed for a cause of its own: neither a fix Cutter carried nor a revert of one is its tip. Cutter carries nothing there, starts no CI there, and holds a concern for a person.

Before 1.0.0 nothing of this happens: no line has a version below 1.0.0, and no release below 1.1.0 begins one.

### Where it runs

The release job has a third step, after the record step, which runs in two kinds of run. A run that published a release from trunk carries that release's fixes onto every line below its minor version, and cuts the line that the release begins. A passing run of a line carries onto that line every fix it lacks of trunk's newest release. The options weighed, against the requirement, against [ADR 0009](../decisions/0009-a-release-runs-in-the-ci-run-that-tested-its-commit-with-an-apps-token-only-where-github-refuses-the-runs-token.md), a release in the caller's CI run with the run's token and an App's token only where GitHub refuses the run's, and against the rule that `release.yml` has one job ([Traps](#traps)):

- **A step of the release job, in those two kinds of run,** chosen. It has the `changelog` and `packages` inputs, which say what a fix is, the App, and the release that the run published. What a line lacks changes only when trunk releases or the line moves, and those are the runs that carry, so a run for trunk that publishes nothing pays nothing, and a line put right gets what it lacks from its passing run, without waiting for trunk's next release.
- **Every run for trunk.** It lost on cost: between two releases, nothing changes what a line lacks, and each run would fetch the history of every line again.
- **The record step.** It lost because it runs only when a release is recorded, and a line's run that a person's fix turned green records nothing.
- **The build cop.** It lost as it did for [Finishing a release on a later run](#finishing-a-release-on-a-later-run): it takes none of the `changelog` and `packages` inputs, so a caller would give them twice, in two workflows that can drift. A caller may also run it with `revert: false`, or not at all.
- **A job or a workflow of its own.** A second job of `release.yml` would break the rule that check 6 rests on, and a workflow of its own would be a change to every caller's workflows.

### How a carried fix is tested

Cutter pushes the cherry-picks onto the line itself, and the line's CI tests them. When that run fails with a fix, the build cop reverts it as it reverts any commit that turns a branch red, since `release/*` is among the branches it guards by default ([The build cop's inputs](../../reference/build-cop.md#inputs)). The reverted cherry-pick keeps its `(cherry picked from commit SHA)` line on the branch, so the line no longer lacks that fix, and Cutter skips it there for good. A caller who follows [Put a red trunk right](../../how-to/build-cop.md#let-it-revert) has the build cop guard `release/*` with `revert: true`, and changes nothing. The options weighed:

- **A push to the line, and the build cop's revert on red,** chosen. It adds no revert code to the release workflow, the build cop runs a flaky job again before it reverts anything, its watch starts the next run within minutes, and the skip lives in the line's history, with no state and nothing that expires. A fix costs the line one CI run, the run that releases it.
- **The release workflow reverts its own cherry-pick on red.** It lost because the release job of a red run never runs, so the revert would wait for trunk's next release; it can't run a flaky job again first, so a flake would skip a good fix; and on a line the build cop guards too, the two would race, one rerunning and the other reverting.
- **A trial branch for each fix, as the build cop's `bisect/` branches are, and the line moved to it once it passes.** It lost because every fix would cost two CI runs, the trial's and then the line's own, which is the run that releases; a skip would be recorded only in a trial's run, which GitHub deletes after the repository's retention period, after which Cutter tries the fix again; and GitHub refuses the run's token a branch at such a commit as it refuses the line's.

On a line that no build cop guards with `revert: true`, a fix whose CI fails stays on the tip. Cutter carries nothing more there, says so in a warning, and holds a concern titled `` `release/1.0` waits for a revert of a fix ``, which says how to revert it.

### What a line lacks

Cutter finds trunk's commits since the line began with git, in a clone for each line: it fetches trunk's release, leaving out every commit the line holds, with `--shallow-exclude`. That brings exactly the commits of the release that the line lacks, merges and their branches included, at the cost of those commits and one snapshot of the files. It then lists them oldest first, and reads the changelog at each commit that changed it, and at its first parent. A commit is a fix when the entries it adds, one for one by their text, as [What a release listed](#what-a-release-listed) compares them, are all under `### Fixed` or `### Security`, and none is marked breaking. A fix whose SHA is in a line `(cherry picked from commit SHA)` of a commit on the line, as `git cherry-pick -x` writes it, is on the line, carried or reverted. GitHub's compare endpoint gives the commits on the line and their messages, in one request for each hundred.

The options weighed for finding the fixes:

- **git, with the line left out of the fetch,** chosen. One fetch gives the exact set, whatever merges trunk holds.
- **GitHub's API for each commit since the line began.** It lost because telling a fix needs the changelog at each commit and its parent, two requests apiece, and a line a year old would cost hundreds of requests a run, of the 1,000 an hour GitHub allows.
- **The release's changelog sections, matched against the line's changelog by text.** It lost because two fixes can have one text, and the decision defines a fix as a commit, not an entry.
- **A fetch as deep as the compare endpoint's count of commits since the line began.** It lost because with merges, a commit the line holds can lie deeper than that count along one path and shallower along another, so git would list it as lacking.

A commit that adds a feature with its fix, or marks its fix breaking, isn't carried. It would call for a minor or major version on a line that releases patches alone, and every later fix there would wait behind it.

### A batch, in trunk's order

A run carries every fix the line lacks, oldest first, in one push. The line's CI tests them together, and a red batch is bisected by the build cop as any batch is ([Bisecting](build-cop.md#bisecting)), so one CI run serves the common case of one new fix, and a line put right gets its backlog in one run. Carrying one fix in each run lost because a backlog of five fixes would wait for five runs of the line, each started by the one before.

Cutter gives the cherry-pick the line's changelog, with the fix's entries written under their headings in its `## [Unreleased]`, in place of trunk's. Trunk's `## [Unreleased]` holds entries the line never had, so git's merge of the changelog conflicts, or puts the entry under a heading of trunk's, and the guide told a person to keep the line's sections and add only the fix's entry. Cutter does that for every fix. A cherry-pick that conflicts in any other file, or changes nothing on the line, as when a person applied the fix there already, is skipped, and the next fix goes on from the line's tip. A skip is a line of the summary: the line's next carrying run tries the fix again, and finds the same answer for a fetch and no push.

The fix keeps its author, as `git cherry-pick` keeps it, and is committed by `github-actions[bot]`, as the record commit is.

### What a line's tip says

Cutter carries onto a line only when the CI run on its tip passed. In a run of the line itself, that is this run, once every other job of it passed. Otherwise it is the newest run of the caller's CI workflow, the one that calls `release.yml`, for the tip:

| The run on the tip | What Cutter does |
| - | - |
| Passed | Carries what the line lacks. |
| Hasn't ended | Nothing. That run's release job carries once it passes. |
| None, or one that ended neither way, as GitHub ends a canceled run | Starts the CI workflow on the line, so that a run's verdict comes, and its release job carries. |
| Failed, with a fix Cutter carried as the tip | Nothing, and a concern that the line waits for a revert. |
| Failed, with a revert of a fix Cutter carried as the tip | Nothing. The revert puts the line back as it was, and its run tells. |
| Failed for any other cause | Nothing, and a concern that the line is broken. |

A fix Cutter carried is a commit whose message has the line `(cherry picked from commit SHA)`. A person's cherry-pick with `-x` counts as one too, and the build cop treats it the same way.

### Cutting a line

The run that publishes a minor or major version above 1.0.0 from trunk cuts the line of the highest version below it, from that version's tag. No other run cuts one, so a line that a person deleted stays retired, and the cut asks nothing when the release begins no line. A branch that exists already, as one a person cut, is left as it is. With the run's token, the cut starts the CI workflow on the line, whose passing run carries the fixes trunk released since the line's tag.

The options weighed for when to cut:

- **In the run that publishes the newer version,** chosen. It is the moment the requirement gives, and it needs no state.
- **In any run, whenever the line of the minor before the newest is missing.** It lost because it would cut again a line that a person deleted, which retires it.

A cut that fails, as when GitHub refuses it, is a warning and an issue, since no later run cuts again and the line doesn't begin until a person cuts it. `BranchRef#create` makes the branch and never moves one: the cut asks whether the branch exists first, and a branch that a person made in between makes GitHub refuse the creation, where `point` would force it back to the tag.

### Which token pushes

GitHub refuses the run's token a ref at a commit whose workflow files differ from the default branch's ([setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15)), which a line's tip often is once trunk has changed a workflow. So a push of carried fixes, and a cut, use the run's token where the line's tip has the default branch's `.github/workflows` and no carried fix changes a file there, and the App's token otherwise, as the tag and `stable` do ([Which token moves it](#which-token-moves-it)). After a push with the run's token, Cutter starts the CI workflow on the line, since GitHub starts none; after one with the App's token, GitHub starts the workflows that run on a push. Without an App there, Cutter carries nothing onto the line, cuts no branch there, and says so in a notice and in an issue: the line's runs could release nothing either, as [Making the tag](#making-the-tag) says.

### A concern for a person

Each line that a person has to put right is an issue ([setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60), [The design of Cutter's issues](issues.md)), keyed `carry release/1.0`, so one issue stands for the line while it needs a person, whichever of four it is: broken, waiting for a revert of a fix, needing a GitHub App to be carried onto or cut, or not cut because GitHub refused. A line's issue closes only on a look that found the line well, which is a look at a line whose tip's CI run passed. A line whose run hasn't ended, a request that failed, a start of CI on a tip with no run, a line a person cut already, and a branch that moved past the run's commit say nothing of how the line stands, so they close nothing. A line no carrying run looks at keeps its issue. The options weighed:

- **Close on a look that found the line well,** chosen. A line whose failed run is being run again, as the build cop does, keeps its issue until a run passes.
- **Close on any look with nothing for a person,** as the step did first. It lost because a line whose CI run was running again closed its issue, and the next run that carries filed a new one when that run failed: each closing and each new issue notifies whoever watches the repository's issues, and a person who pushes a fix that fails, once for each push, got a new issue each time.
- **Never close an issue of a line that isn't well, and file again only after a person closes it.** It lost because a person would have to close the issue of a problem Cutter can see is gone.

A run can look at one line twice, as when a person cut a line before the release that begins it: the look at the existing branch and the look of the cut. Only a look that found the line well clears its key, and the desk closes an issue before it edits one, so a clearing look beside a look with a concern would close the issue and then edit it, leaving the problem in a closed issue. The look of the cut at an existing branch clears nothing for that reason.

The step never fails the run for a problem a later run decides again, as the record step doesn't ([A record that stops](#a-record-that-stops)): the release is published by then, and every carrying run looks at the lines again.

## Traps

- **A second job in `release.yml`.** Check 6 leaves out only the job that asks. A second job of the release workflow, running beside it, would be listed under the caller's job name as `in_progress` and stop every release; one that the release job needs would count as one of the caller's jobs. The rule is exact while `release.yml` has one job. A second one means deciding again which jobs count. The same holds from the caller's side: a caller that calls `release.yml` from two jobs, as one for each package would, stops every release, which is why the `packages` input takes every package at once.
- **What a rerun sees.** A rerun of the failed jobs reruns them and every job that needs them, and copies the jobs that had passed, with their old conclusions; `filter=latest` then gives a clean list, so a rerun can release. A rerun of a run whose tag was moved stops at check 4. A rerun after a release was published records it when trunk's changelog has no heading for it, and ends after check 2 with a notice when it has, unless `stable` lags behind it, as [Moving `stable`](#moving-stable) says.
- **A draft left by a failed run.** A run that is killed, or whose request to delete its draft fails, leaves a draft. The next run deletes it, whatever the reason it was left, before it creates its own. A token without push access gets no drafts in the list, and so can't delete one either.
- **A changelog over 100 MB.** Cutter asks the contents endpoint for the raw media type, `application/vnd.github.raw+json`, since GitHub's docs give a file's content in the JSON answer only up to 1 MB, and support between 1 and 100 MB only the raw and object media types. The endpoint doesn't support a file over 100 MB, so Cutter can't read a changelog that large, and what GitHub answers it has to be seen on GitHub.
- **A changelog renamed or moved between releases** reads as having no earlier entries, because the changelog at the earlier release's commit is read at the path the `changelog` input names now. Every entry then counts as new.
- **An entry with the same text as one already released,** written again before the record commit, isn't new, by the rule in [What a release listed](#what-a-release-listed). After the record commit, it is.
- **An entry reworded on trunk after the tag** no longer has the text the tagged commit listed, so the record leaves it under `## [Unreleased]`, and the release's dated section has the old words. The next release lists it again.
- **What the reader skips, the dated section lacks.** An entry's lines in a comment or a fenced code block are in neither its text nor the release's notes, so the dated section doesn't have them, though the record takes them out of `## [Unreleased]` with the entry.
- **A heading is the only sign that a release is recorded.** A run for a published release records it again when trunk's changelog has no `## [X.Y.Z]` heading for it, on each branch whose changelog lacks one, whether the record stopped or someone removed the heading, and the dated section it writes is made from the tagged commit's entries. The record step looks for the heading again on each try, after it fetches the branch's tip, since another run may have recorded the release between check 9 and the fetch, or while a try lost a race. When it finds one, it writes nothing, makes no commit, and starts no workflow, since the step starts the caller's workflow only for a commit it pushed. The step succeeds.
- **A build that ignores `version`.** The release step can tell only that the version job named the release's version, not that the build used it, so a build job without the stamp step publishes files of another version under the release's name. Every job that builds release files reads `version`.
- **A tag made with the App's token starts a CI run.** GitHub starts the workflows that run on a push of a tag made with an App's token, so the release is tested again for the tag, whose release job then finds nothing left to do. A tag made with the run's token starts nothing.
- **A release branch whose workflow files differ from the default branch's** holds every release of its runs without an App, since GitHub refuses the run's token the tag there.
- **A merge of artifacts with a pattern of `*`** takes the version job's `cutter-version` too, and the release publishes it.
- **A run for a branch finishes one release.** It looks at the newest release published before its commit, so when an older release's record stopped too and a newer one is recorded, the older one stays unrecorded until a person runs its tag's release job again. The record step for a package's release in a run that previews several packages finishes the first package's, and a later run the next.
- **The run for a tagged commit leaves its release to the run for the tag.** `History` counts no tag on the commit itself, so trunk's run for the commit that a tag is on doesn't see the tag's release, and the run for the next commit finishes it. That is also what keeps the two runs for one commit from recording one release at once in the usual case.
- **A `stable` that only a person can move.** Without an App, when the workflow files at the highest release differ from the default branch's, `stable` lags, so each run for trunk goes on to the record step, fetches each branch to find the heading, and warns that `stable` stays. The warning repeats on every such run until a person moves `stable` or a higher release moves it. The release step can't tell this case from one the record step can put right, since it holds no App and doesn't compare the workflow files.
- **A run for a branch dates the record the day it runs.** `exe/record` gives `ReleaseRecord` the day the record step runs, so a release recorded by a later run is dated that day, not the day it was published.
- **A release that someone made before using Cutter is recorded too.** A run for trunk can't tell who published the newest release, so when trunk's changelog has no heading for it, the run records it, with the `record-command` and that release's version. The reference tells callers to check for the heading first.
- **A trunk whose rules require signed commits** refuses the record commit, which git makes unsigned. A commit made through the Git Data API would carry GitHub's signature.
- **A refusal with `[remote rejected]`** stops the record, whatever its reason, and only the two `[rejected]` reasons, `non-fast-forward` and `fetch first`, start another try. If GitHub's server answers a race it sees only at its ref update, after its advertisement, with `[remote rejected]`, the record stops instead of trying again. No probe has shown which answer GitHub gives then.
- **A record that stops fails no job.** A later job of the caller's that needs the release job runs, and reads `published` and `record` as the release step set them. A person who looks for a red run to learn that a record stopped finds none: the warning, and the line of the summary, say so.
- **The history search costs a request per tag.** `History` asks one compare request for each tag above the release before, highest first. Tags with high versions that aren't in the tagged commit's history, such as tags on another branch, each cost one.
- **actionlint rejects two lines of `release.yml`,** `job.workflow_repository` with `job.workflow_sha`, and `queue: max`, though GitHub supports both ([setdef/Cutter#24](https://github.com/setdef/Cutter/issues/24)). `.github/actionlint.yaml` ignores exactly those messages, in `release.yml` alone, so actionlint still checks everything else there. A new message of the same wording elsewhere in the file would be ignored too; the patterns come out when actionlint learns the syntax.
- **A record commit on a release branch carries that branch's workflow files.** [setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15) found that GitHub refuses the run's token a ref that would point at a commit whose workflow files differ from the default branch's, through the API and through git alike, and didn't show which rule GitHub applies. A record commit changes only the changelog and what the `record-command` changes, never a workflow file, and the release of 0.1.0 pushed one to trunk ([setdef/Cutter#5](https://github.com/setdef/Cutter/issues/5)). Whether GitHub takes it on `release/1.0`, whose workflow files may differ from the default branch's, rests on GitHub alone. If GitHub refuses it, the record stops with `GitHub refused the push to release/1.0:` and git's reason; Cutter has no way around the refusal, and adds none.
- **What only a real tag run on GitHub can show.** Cutter's tests prove what the stand-in for GitHub's API, bare git repositories, and the operating systems CI runs them on can show. A fact that only GitHub can show is listed here. It is proven by running the release that brings it in the first setdef repository that uses that release, not by probe runs on throwaway branches. The stand-in answers what each test tells it to, so the adapter's tests prove what Cutter sends and how it reads answers of the shape the tests give; they can't prove that GitHub answers in that shape. These rest on GitHub alone: that a draft created and published with the run's token, with no target commit, is allowed when trunk's tip changes workflow files (a release made with `gh release create --verify-tag` was, as setdef/Cutter#2 records); that GitHub publishes a draft that has no file, as a release with no `artifact` input makes (the tests show that Cutter sends the request, and not what GitHub answers); the compare endpoint's `ahead` and `identical` statuses for a commit and a branch (checked against public repositories on 2026-11-28, unauthenticated: a compare with a branch the repository lacks answered 404, and one with a branch whose name has a slash, written as it is in the path, answered `identical`); a push of the record commit to a release branch, a package's included, and a `workflow_dispatch` there; the compare endpoint's answers for a branch whose name has several slashes, such as `gems/invoice/release/1.0`; the names GitHub stores renamed files under; the contents endpoint's raw answer for a file between 1 and 100 MB, and for a file in a private repository; and `queue: max` holding a third tag's run. For a run for a branch that finishes a release: that the expressions `steps.release.outputs.record-tag` and `steps.release.outputs.record-commit`, with a hyphen in the output's name, give the record step the release step's outputs, and that a record commit that a run for trunk pushes, and the `workflow_dispatch` after it, behave as they do in a run for a tag. For `stable`: that `GET git/ref/heads/stable` answers 404 for a repository with no such branch; that the contents endpoint lists `.github` with no `ref` at the default branch's tip, and gives the `workflows` folder's entry the SHA of its tree; that the run's token may create `stable`, and update it with force, at a commit whose `.github/workflows` tree is the default branch's; that GitHub refuses the run's token, or accepts it, at a commit that lacks a workflow file the default branch has; that the App's token, minted with Contents and Workflows write, may create and force `stable` at a commit whose workflow files differ, while `stable` is the default branch too; that the `release` job runs as before with an empty `app-environment`, and that its record step reads a key kept in the environment that the job names; and that GitHub hands that secret of several lines to the step's environment, and `printf` to Ruby, with its line breaks. For a release with no tag pushed: that `POST git/tags` with the run's token makes a tag object, and `POST git/refs` its reference, at a commit whose workflow files are the default branch's, and that the run's token gets 201 for the tag object at a commit whose files differ, as setdef/Cutter#15 found, while the App's token gets 201 for the reference there; that a tag ruleset that restricts creations refuses the run's token, and the App's, unless they may bypass it; that a tag made with the run's token starts no workflow, and one made with the App's token starts the workflows that run on a push of a tag; that the `tagger` that Cutter sends, with `github-actions[bot]`'s name and email address, is the one GitHub keeps; that `actions/upload-artifact` with `overwrite: true` keeps the record when the version job runs again in a rerun, and that `actions/download-artifact` in the release job gets it from the same run, in an attempt after the first included; that a `>-` folded expression for `concurrency.group` and the steps' `if:` reads as one expression; and that a boolean input reaches the step's environment as `true` or `false`.

- **`stable` is forced.** A commit a person pushes to `stable` is gone at the next release that moves it. A release that moves no `stable`, such as a patch below the highest release, leaves it.
- **The comparison of workflow files is with the default branch.** Once `stable` is the default branch, a release's workflow files are compared with the highest release's before it, not with trunk's.

- **A fix right after the commit a line began at.** The fetch that leaves out what the line holds makes the oldest fetched commits shallow, and git takes a shallow commit for one with no parent: its cherry-pick would add every file, and conflict in each. The fetch is deepened by one commit after the fix list is read, so each oldest commit has its parent.
- **A skipped fix is tried again by each carrying run.** A conflict or a change the line has already costs a fetch and a cherry-pick in every run that carries onto the line, and never a push. To keep a fix off a line for good, a person cherry-picks it there with `-x` and reverts it, which leaves its SHA in a line `(cherry picked from commit SHA)`.
- **A line waits on a carried fix's red run while nothing reverts it.** Without the build cop guarding the line with `revert: true`, the line carries nothing more until a person reverts the fix, and its issue says so.
- **A carried fix shares the line's run with a record commit.** A line's passing run that published a patch pushed its record commit first, so the line's tip has moved past the run's commit and it carries nothing; the record commit's run, which the record step starts, carries next.
- **What only a real run on GitHub can show, for carrying fixes.** That GitHub's git server takes `--shallow-exclude` with a branch's full ref, and `--deepen=1` after it, and answers a fetch whose every commit the line holds with `no commits selected for shallow requests`, as git 2.54's server does; that the list of a workflow's runs filters by `branch` and `head_sha` together; that the run's token may push a cherry-pick to a release branch whose `.github/workflows` tree is the default branch's, and create such a branch at a tag's commit, and that GitHub refuses either where the trees differ, which only the App's token may then do; that a branch created through the API with the App's token, and a push with it, start the workflows that run on a push; that `job.check_run_id` gives the carry step its job's ID as it gives the release step; that the expression in the step's `if:` reads `published` before the record step's outputs exist; and that the build cop, guarding `release/*`, reverts a carried fix whose batch's run failed, and its watch sees the runs that the carry step started.

## What it doesn't do

- It moves no `stable` branch for a package, and releases a package's tag from no release branch but the package's.
- It doesn't build or test anything. It publishes the files the caller's run uploaded, as ADR 0009 records, and none when the caller names no artifact.
- It never moves or deletes a tag, and never sends a target commit.
- It doesn't check who pushed a tag. GitHub keeps the one tag `v1.0.0` to admins, under a tag ruleset that targets exactly that tag, and lets anyone who may push tags push every other.
- It previews nothing on a branch that isn't trunk or a release branch, and never fails a run for one, whatever the branch's name. Only a `packages` input it can't read stops such a run.
- It finishes no release but the newest published before the commit of a run for trunk or a release branch, and at most one in a run.
- It never makes `v1.0.0` or a prerelease tag, since the version rules pick neither, and it releases no package of several from a run for trunk.
- It never tags a commit before every other job of its run passed, and never tags an older commit after a newer one's tag.
- It reads no commit messages, and decides no version from them.
- It reads no part of the changelog but `## [Unreleased]`, and no Markdown in it but headings and list items.
- It doesn't retry a request. It stops, and a rerun starts the release again from check 1.
- It escapes no file name for `SHA256SUMS`, and follows no symbolic link. It stops and says why.
- It waits for no job. A job still running when the release job asks has not passed.
- It never forces a push, and runs nothing from the caller's checkout but the `record-command`. Moving `stable` is the one forced update of a ref, through GitHub's API.
- It moves `stable` only to the highest release, and never before the release is recorded.
- It carries no fix onto a line before 1.0.0, or onto a line of the minor version of trunk's newest release or above it, and none from a release off trunk.
- It never cuts a line but in the run that publishes the version that begins it, so it never cuts again a line that a person deleted.
- It never carries a commit that adds a feature with its fix, or a fix marked breaking, and never carries a merge.
- It never reverts a carried fix. The build cop does, as it reverts any commit that turns a branch red.
- It keeps no record of what it carried but the lines `(cherry picked from commit SHA)` on each line.
