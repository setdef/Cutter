# The release workflow's design

This page is for the people who change Cutter's release and version workflows. Three decisions hold them up: by [ADR 0024](../decisions/0024-the-ci-run-that-tested-a-commit-releases-what-it-built-from-it-with-an-apps-token-only-where-github-refuses-the-runs-token.md), the caller's CI run that tested a commit releases what it built from it, with a GitHub App's token only where GitHub refuses the run's; by [ADR 0026](../decisions/0026-a-run-releases-a-commit-of-cutters-made-on-the-one-it-tested-with-nothing-but-the-version-written-only-where-the-project-asks-for-it.md), that run releases a commit that Cutter made on the one it tested, with the version in the project's files, where the project asks for it; and by [ADR 0018](../decisions/0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md), Cutter's Ruby uses the standard library alone. Many GitHub facts below are shared with the build cop and listed in [its design](build-cop.md#the-facts-it-rests-on).

## GitHub behind a port

The deciding code in `lib/cutter/` reaches GitHub only through a port shaped by what a release asks, such as whether a commit is on `trunk`, and gets a boolean back. A port shaped like GitHub's REST API would hand every check JSON and statuses, and every check's tests would build GitHub's answers by hand. So the deciding code's tests run in memory against a fake, and when GitHub answers otherwise than expected, the fix stays in `lib/cutter/github/`.

The adapters' tests run against a WEBrick server on the loopback address, not WebMock. WebMock patches `Net::HTTP` in the process, so the adapter's sockets, timeouts, and headers would never run in a test.

Each script reads its inputs from environment variables that GitHub sets from the step's `env:`, never from `${{ }}` in a `run:` script, where GitHub pastes the caller's text in before the shell parses the line. The token and the App's key come on standard input, as CONTRIBUTING.md's Security section requires of a secret.

## The checks

A release passes a list of checks, asked lazily, so Cutter asks GitHub nothing more after the first one that fails. The order matters beyond saving requests: a check may rely on what an earlier one proved, as the check that the tag still points at the run's commit relies on the tag being annotated.

Whether the release is already finished is asked right after the tag's name. GitHub starts a second CI run for a tag that a run for a branch makes with the App's token, and that run's jobs may flake; asking later would turn that run red for work already done.

In a run for a tag, the release step stops on a `GitHub::Error`; a run for a branch [succeeds](#a-failure-in-a-run-for-a-branch). Any other error fails the step with its backtrace. No message holds the body of GitHub's answer, which could echo the token.

## The release before a tagged commit

For the version and for the notes, Cutter compares the tagged commit with the release before it, and counts that release differently. For the version, it is the highest earlier tag, released or not: a tag never moves, so once a run for `v0.4.0` stops, `0.4.0` is used up. For the notes, it is the highest earlier tag that GitHub has published, so the entries of a stopped release don't vanish from the next one's notes.

On a release line, only what is new since the counted tag calls for the version: the highest earlier tag whose version could have what it listed ([setdef/Cutter#303](https://github.com/setdef/Cutter/issues/303)). The notes still go by the published release. On trunk, a stopped release's change still counts, since trunk can release whatever it calls for. For the tag of a patch, a commit on the patch's release branch is on the line also when trunk has it, so the run for the tag and the run for the branch can't disagree.

`CountedTag` goes from the newest published release, or a version the changelog dates, up to the commit, and judges each tag by what it listed since the counted tag before it, [entries under dated sections](#entries-under-dated-sections) included. Cutter finds those against the published release, so it leaves out one that the changelog at the counted tag's commit has as often: that tag had it. The ways that lost:

- **The highest published release.** Once the release of a line's X.Y.0 is deleted, what broke in it would call for the next minor version, which a line can't release, for as long as the line lives.
- **The highest earlier tag, released or not.** The run for a tag may stop at a change that its version can't have, and that change would then go out in the next patch.
- **Whether GitHub has a release of the tag.** A deleted release and a stopped run leave the same tags and releases.
- **Judging each tag by all it listed since the published release.** After the releases of `v2.0.0` and `v2.1.0` are both deleted, `v2.1.0` still lists what broke in 2.0.0, which no minor version could have by itself.

## What a release listed

What a release listed is the entries under `## [Unreleased]` at its tagged commit. No release's notes are stored anywhere: the tags, the releases, and the changelog's history hold everything, and a `## [X.Y.Z]` heading, which only the record step writes, is the one sign that a release is recorded. Before that heading exists, `## [Unreleased]` still holds what the earlier release listed, so only the difference is new; after it, every entry is.

An entry reworded between the tagged commit and the record commit keeps its identity ([setdef/Cutter#99](https://github.com/setdef/Cutter/issues/99)), so a run in between doesn't release a version for reworded words alone. But a commit can also change an entry's words because it changes what the software does, such as a pin that moves again, and take the place of a released entry with an entry for something else ([setdef/Cutter#153](https://github.com/setdef/Cutter/issues/153)). Counting such an entry as the release's loses the change: the record step takes it out of `## [Unreleased]`, no later version calls for it, and nobody hears of it. An entry that is new by mistake costs one needless version. So Cutter counts an entry as reworded only on evidence, and as new otherwise.

The evidence is what else the commit changed. Cutter reads the commits after the tagged one along first parents, and follows a released entry only through those that change the changelog and other documentation alone, taking such a commit to change nothing the software does. Within one such commit, a diff of the two listings shows which entry took which one's place. The ways that lost:

- **The diff of the two commits' listings alone.** It shows that an entry stands where a released one stood, and nothing of whether it says the same.
- **Similar words, or the same numbers and code.** In this project's history and that of others, a commit that adds a feature often adds one clause to an entry, and keeps more of its words than a commit that only explains it better. `0.22.12` and `0.22.13` differ in one character.
- **The same text or nothing.** It can't lose a change, and releases a version for each reworded entry, which #99 rules out.
- **Whether anything but documentation differs between the two commits.** Trunk moves on while a release is recorded, so any commit of code would turn a rewording beside it into a new entry, as in the case #99 reports.
- **The type in a commit's message,** such as `docs`. Cutter doesn't ask its callers to write one, and a message is text anyone can write.

Documentation is the changelog, and Markdown in a README, another changelog, or a folder named `doc` or `docs`. Other Markdown may be what a project ships, such as templates or the pages of a website.

The commits don't always show which it is. A commit of documentation may add to a released entry a change that an earlier commit of code made and left out of the changelog, put a wholly new entry where a released one stood, or merge two released entries into a new statement, and the Markdown of a README or a `docs` folder may be what a project ships. So whenever Cutter counts a reworded entry as the release's, the run says which one, and when to add it again. It can't say so of an entry that takes up the old words of a released entry that was reworded, since that one matches by its text.

An entry whose change rises keeps no identity, whether or not its words changed: one that gains the `**Breaking:**` marker, or moves under a heading whose change is higher, is a new entry, and calls for the version its change does ([setdef/Cutter#127](https://github.com/setdef/Cutter/issues/127)). Here a missed entry costs more than a line: the release it was counted with went out with a smaller change, and with the entry counted as that release's, no later release calls for the change either, as in Cutter's record commit for its v0.10.5, where Cutter listed as `### Changed` an entry that a commit after the tag had marked breaking. A rewording that keeps or lowers the change keeps the identity.

Where several entries took the place of several released ones, each added entry, from the most change down, takes the released entry of the least change at or above its own, and one that finds none rose. Comparing each added entry with the highest released change in its place lost: a breaking entry written beside a reworded breaking one, where a fix went, would pass for the one released breaking entry.

### Entries under dated sections

git can put an entry that a commit adds under `## [Unreleased]` into the section that the record commit has just dated, when the commit is rebased or merged over the record commit: the lines around the entry moved there, so git finds no conflict ([setdef/Cutter#168](https://github.com/setdef/Cutter/issues/168)). Read by its place alone, the entry is history, and its change ships in a release whose notes and version don't mention it. So Cutter compares each dated section with what its release listed, and counts an entry that a commit of code added as new. The ways that lost:

- **An issue for every such entry.** A person would do by hand what the commit already shows. Meanwhile another entry releases the change, under a version that may be too low when the change breaks something.
- **A release of every such entry.** A person may add a forgotten note to a dated section on purpose, and that mustn't release a version. The files the commit changed are the evidence, as for a reworded entry, and a commit of documentation alone leaves the question to a person.
- **Moving the entry back to `## [Unreleased]` in the record commit.** Cutter would rewrite the project's dated history, and by a guess. The entry stays where it is, so the next release's section repeats it.
- **The commits' diffs of the dated sections alone.** They miss a merge whose first parent never had the record commit, where the whole section is new. They also cost requests for each commit on every run, where comparing the listings costs one request until they differ.
- **The dates of the commits,** since a rebase keeps the author's date, which is then before the record commit's. An entry that git moved in a working tree, as `git pull --autostash` does, is committed after the record, and looks like one written there on purpose.
- **A check in the caller's CI.** Each project would have to add it, and it would turn a branch red for work Cutter can do.

A section that the newest release's commit already had is compared with itself there, so a project's history from before Cutter costs nothing. A section dated since is compared with what its release's tagged commit listed. The record step may write it after a later release's commit, or copy it from a release branch, so that commit isn't always the newest release's.

An edit of a dated section is followed as a rewording is, but through commits of code too: no edit there states a change by itself.

### One answer for both steps

The release step and the record step ask one object which entries are new and which are the release's, and both read the commits through GitHub's API, though the record step has a checkout. If they disagreed, an entry could be taken out with a release whose notes lack it.

Cutter diffs the two listings in its Ruby, because Ruby 4.1's standard library has no diff and ADR 0018 rules out a gem. GitHub's compare patch lost: it lists at most 300 changed files.

## The changelog reader and writer

Cutter reads a changelog with a reader written for it, since it needs one section of one format, and ADR 0018 rules out a Markdown gem. The reader skips a paragraph instead of refusing it, since Keep a Changelog's example has one under a release's heading. It refuses a `###` heading that isn't one of Keep a Changelog's six. Reading the entries under such a heading as a patch lost: Cutter would give a wrong version in silence, such as a patch for a `### Breaking` entry.

The record step finds the entries to take out of `## [Unreleased]` with the reader's code, so the two agree on which lines are entries, and edits the lines in place, so every line it doesn't take out stays as it was. Rebuilding the section from its entries lost: it would drop the paragraphs, comments, and link definitions that the reader skips.

## A run for a branch

A run for `trunk` or a release branch asks the same objects a run for a tag asks, so the two can't disagree about a version, and previews it. Nobody asked for that release, so a changelog it can't read is a warning, and it shows a version only when a tag of it could pass the branch rule and doesn't exist yet. A branch Cutter releases nothing from passes with a notice ([setdef/Cutter#55](https://github.com/setdef/Cutter/issues/55)): CI runs the release job on the build cop's `bisect/` trials and a caller's feature branches too, and a red release job there sent the build cop rerunning a failure no commit caused.

A tag on the run's commit that GitHub has published is that commit's release, a pre-release Cutter made or a tag a person pushed, and the run names it, so a run again at the commit ends as it does after any release ([setdef/Cutter#147](https://github.com/setdef/Cutter/issues/147)). Every tag counts toward the next pre-release's number, so without this rule a run again at a pre-release's commit called for the next one. Naming that number and holding the release lost: the summary and the version workflow's output would name a version the commit never releases, and a build would stamp it into files nobody publishes.

A tag of 1.0.0 is its commit's release before GitHub has published it too ([setdef/Cutter#181](https://github.com/setdef/Cutter/issues/181)). The run for trunk and the run for the tag start together, and either may end first, so what the run for trunk names can't depend on whether the other has published. The run names any other tag only once it is published, since that tag's run may stop, and a later commit then releases the changes. The version workflow could output nothing for such a commit, as it does for the commits after it. That lost: a build that takes its version from the output would build 1.0.0's commit under the version before it.

So the first thing the release step asks of a commit's release is whether it is published. The version the build carries, a tag on a later commit, and the run's other jobs matter only to a release the run would still make, and asked first, each holds back a release that is out already and says that something else releases the changes.

A run for a pull request passes the same way, before Cutter asks GitHub for anything, since one CI workflow often tests both pushes and pull requests ([setdef/Cutter#175](https://github.com/setdef/Cutter/issues/175)). An `if:` on each job lost: GitHub shows a skipped job and says nothing of why, and a build that reads `versions` with `fromJSON` needs `{}` from a job that ran.

### A failure in a run for a branch

The build cop counts every failed job of a run, so a release job that failed twice for a request to GitHub could get a commit reverted that had nothing to do with it ([setdef/Cutter#169](https://github.com/setdef/Cutter/issues/169)). So `BranchGuard` turns such a failure into a hold, and the job succeeds.

The adapter turns every way the network or the server can fail a request into a `GitHub::Error`, so the code that decides rescues one class ([setdef/Cutter#172](https://github.com/setdef/Cutter/issues/172)). `Exchange` lists the classes Net::HTTP raises for them. Rescuing `StandardError` there lost: a defect in Cutter would pass for a failure of GitHub's, and hold every release under green runs.

The ways to keep such a failure from blaming a commit that lost:

- **The build cop leaves Cutter's release job out of a run's failed jobs.** It knows a job by its name alone, which the caller chooses. The run would stay red too, and the carry step and a person read that.
- **`continue-on-error` on the whole job.** It would hide the failures a commit does cause, such as a settings file Cutter can't use, and a defect in Cutter.
- **Asking GitHub again within the run.** An outage outlasts what a job can wait while it holds the one group of releases, so the run would still need an ending that isn't red.
- **An issue for every failure.** The next run for the branch makes the release, so a person would hear of work that Cutter does. An issue is for a refusal every run meets, and for a tag the run made: it uses its version up, so later runs release the changes and never the tag.

A desk that can't file an issue fails its run, so that nothing is lost in silence. In the caller's CI on a branch that would be the same red run for GitHub's failure, so there `Issues.ci_desk` gives a desk that only warns.

The steps that download Cutter and its Ruby run before any of Cutter's Ruby code, so the workflow itself keeps them from failing a run for a branch.

### The Ruby a job runs Cutter on

`exe/install-ruby` downloads Outfit's Ruby in each job, by the URL and SHA-256 in `mise.toml`, so callers' jobs, Cutter's gates, and contributors use one pin. The ways that lost:

- **`ruby/setup-ruby`.** It doesn't install Outfit's builds.
- **`jdx/mise-action`,** which Cutter's CI uses. It would run a third party's action and download mise in every job that holds a caller's token, to do what `curl`, `sha256sum`, and `tar` do on the runner.
- **The URL and SHA-256 in each workflow file.** Six steps would need the same edit for each new Ruby.

### Finishing a release on a later run

A published release stays published whatever its record step does, and that step can stop. The next run for its branch finishes the newest release published before its commit ([setdef/Cutter#56](https://github.com/setdef/Cutter/issues/56)). The caller's CI runs on every push there, so the work finishes at the next push with no person. Leaving it to the next tag lost, since that may be months away; leaving it to the build cop lost, since it would need the release's inputs too, given twice in two workflows that drift.

## The summary's lines in the log

A caller with several packages reads each package's line of the summary to give its tag task the version, so that the tag and Cutter's computation can't disagree ([setdef/Cutter#74](https://github.com/setdef/Cutter/issues/74)). GitHub shows the summary only on the run's page, so the release step writes each line to the log too, through `LoggedStep`. The record and carry steps write to the summary alone: their lines are no part of that promise, and a second source of lines would give a script lines to tell apart. The other ways lost:

- **A job output that maps each tag prefix to its version.** GitHub gives a job's outputs only inside the run, and its REST API's job holds none.
- **A notice annotation for each line.** GitHub's docs say it allows a step 10 warning and 10 error annotations, and say nothing of a limit on notices, so a repository of many packages could lose lines to a limit no doc gives.
- **A file uploaded as an artifact.** A script would need the artifacts as well as the log, and a caller's step that merges artifacts with the pattern `*` would merge the file in with the files to publish.

A line can hold a name from the caller's repository that the runner would read as a workflow command, so `RunnerLog` pauses the runner's commands around it. Escaping the line, or putting a character before `::`, lost: the log would hold other words than the summary, for a script to decode, and the runner trims whitespace before it looks for `::`. Refusing to write such a line lost: the line is the preview, and a script with no line for a package can't tell why.

## Releasing a commit with no tag pushed

A passing run for `trunk` or a release branch has built and tested the commit it previews, so it tags and releases that commit itself when the changelog calls for a version ([setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54)). 1.0.0 stays a person's tag, since Cutter's version rules never pick it.

### How the build learns the version

The caller's build writes the version into what it builds, before the release job, in the same run. A second reusable workflow, `version.yml`, runs early and outputs it, by the same rules the preview uses. It keeps a record of what it said, which the release job reads, so the release job holds the release, instead of publishing files built for another version, when the two jobs ran other commits of Cutter or had other inputs, or a tag was pushed between them. The alternatives lost:

- **A composite action in the caller's build job** would change that job's Ruby and run once per matrix job.
- **The caller's build reading the changelog** would copy the version rules into every caller.
- **An early job that pushes the tag** would use the version up on a commit whose tests haven't passed.

### What a run built

A run for a branch builds the commit it is for, or a version commit that it cut from that one, which no branch holds. The record in the run says which: it has a `cut` in the second case. `RunBuild` stands for the first, and `CutBuild` for the second, so nothing else in a release has to know of the difference.

- **In the record, not in an input.** An input would be one more line for the caller to get right, and the record already shows whether both workflows ran one commit of Cutter with the same settings.
- **A record that the job couldn't download holds the release,** in `LostRecord`. Without it, a run with a cut looks like one without, and would write a version commit on the branch too.
- **The commit is judged by what it changes,** in `CutJudge`, by the rule that [proves a version commit](#commits-that-prove-nothing-new). Any job of the caller's can upload an artifact under the record's name. So a tag goes only on the run's commit with each version file of its tags raised, and nothing else changed. The commit is then what the run tested, and the changelog and the settings are read at the run's commit, which has the same ones.
- **A record with a cut and no commit writes nothing on the branch.** The cut was held back, and the release step says why by asking the same questions. Writing the version commit on the branch instead lost: the project would get both ways to release, by turns.
- **A package held after the cut leaves the others to go out.** The cut commit states that package's version too, without a release of it. The held version isn't used up, and the record commit brings only the versions that are out, so the package's next release starts where it stood. Holding every package lost: a change to one package that somebody reverted would stop the releases of all.

### Making the cut

`cut.yml` makes the version commit of a run, once the caller's tests have passed ([setdef/Cutter#259](https://github.com/setdef/Cutter/issues/259)). `RunCut` asks what a release would ask, so that nothing is built for a release that is held back, and the release step asks again.

- **Through GitHub's API, not with git.** The commit has a few changed files on a tree that GitHub has, so nothing is fetched. With no author given, GitHub signs it.
- **The lines come from the rule that judges them.** `NewCut` writes what `VersionAllowance` allows, so a cut that Cutter makes can't be refused as somebody else's.
- **A job after the tests.** An early job, as `version.yml` has, would do the work for runs whose tests fail. A step of each build job would make a commit for each.
- **The build cop's branches get a higher version always,** in `TrialCut`. A version may break a build whatever the commit does, and the build cop tells by the commit before. A trial with nothing to release, whose build GitHub skips, would tell it nothing, so it would leave each such failure to a person, and each commit that breaks the build with it.
- **A tag's run and a project that pushes its tags get the run's commit.** One wiring then serves every run of a project's CI.
- **A project that tags tested commits alone gets the run's commit only once that states the version,** in `TestedCut`. Giving it the commit always lost: each version would cost a build that no release can have, on top of the run that the project asks for. A commit that breaks the build then shows in the version commit's run. The build cop finds it by the last run in which the job passed, and its trials build always. GitHub skips the build's jobs in such a run, so the version commit counts a skipped job as passed there, in `JobsBeforeVersion`, where a release counts it as failed.
- **A run again uses the commit that the first try cut,** when a package was released from it already and it has the versions that are left ([setdef/Cutter#319](https://github.com/setdef/Cutter/issues/319)). Otherwise the new commit writes the released versions too. Writing the versions that are left alone lost: the tree of their tags would state the released packages' versions before.
- **No inputs.** Those of `version.yml` are deprecated, and a workflow that nobody calls yet needn't take them.
- **A download that fails, fails the job,** where the release job succeeds. Running the failed jobs again makes the release then. If the job succeeded without a commit, the release would wait for the next push.
- **Two runs may cut one version.** The release step's look at the tags ends that right. A concurrency group in `cut.yml` can't, since it would end with the cut, before the release. The caller can hold one around the cut, the build, and the release.

### The release job's own cut

In a project that sets `tag-tested-commits-only` to `false`, nothing is built between the version commit and the tag of a release with no artifact, so the release job makes the commit itself, in `OwnCut`, with the pieces of `cut.yml` ([setdef/Cutter#259](https://github.com/setdef/Cutter/issues/259)). `Builds` picks it, and from there on the release goes as one from a cut.

- **Only where the project says so** ([setdef/Cutter#319](https://github.com/setdef/Cutter/issues/319)). Going by the missing artifact alone lost: a project may pack an npm package in an artifact of its own, or push a gem in a job after the release, from a tree that states the version before, and nothing in the run tells Cutter so.
- **A value of the key, not a key of its own.** `false` says that Cutter may tag a commit that no run tested, which is the question that `true` answers too. The price is that leaving the key out isn't the same as `false`.
- **Without a job for it.** Asking each such project to add the cut workflow's job lost: it would pay for a runner to do what the release job can.
- **After the look at the run's other jobs,** and at what else holds a release, so that a run that releases nothing doesn't make a commit. `OwnHolds` keeps what it found, since the release says it later, for each package.
- **Only in a run with a record.** A project that calls neither `cut.yml` nor `version.yml` gets its releases from the tags that people push. Releasing for it too lost, though the record says nothing that such a release needs: an update within a major version would publish what nobody asked for.
- **On the branch where the API can't write a file,** as in a tree that GitHub lists in part. Holding the release, as a cut does, lost: such a project had its versions written on the branch before.
- **No CI run tests that commit as a whole.** A version that breaks something shows after the release. A project that sets the key to `false` accepts that.

### What holds a release back

A run releases a project's commit only when no tag of the project sits on a later commit, so an older run that ends late can't release below a newer tag; and when the version job's record, the run's other jobs, and the artifact all agree. A hold is a notice, a warning, or a line of the summary, and the job succeeds, since nobody asked for this release.

A `v1.0.0` tag with no release holds back the commits after it too ([setdef/Cutter#151](https://github.com/setdef/Cutter/issues/151)): only the run for the tag releases 1.0.0, and a later commit released meanwhile would ship its entries as the next version. Only the highest tag before the commit counts. A tag on no branch is before no commit, which keeps a tag that a rebase stranded from holding the project forever, and a project's `v1.0.0` from before it used Cutter, with higher tags after it, holds nothing though GitHub may have no release of it. One tag on no branch does count: that of a version commit of Cutter's, which has nothing over its parent but the version, so it stands [where its parent stands](#a-version-commit-that-no-branch-holds). The hold is part of the preview, not one of the release's checks, so the version workflow outputs an empty version for a build that Cutter won't release, and one package's tag doesn't stop another's version commit.

### A version commit that no branch holds

A version commit may be released from the commit that a run tested, after the branch has gone on from there ([setdef/Cutter#259](https://github.com/setdef/Cutter/issues/259)). `GitHub::Comparison` says where such a commit stands, so every question of history has one answer: the release before a commit, the branch of a tag, and trunk's newest release.

- **By the commit, not its tag's name.** Its subject is Cutter's and it has one parent. A person's tag beside the branch, or one that a rebase stranded, still counts for nothing.
- **In the one answer that Cutter asks for already.** GitHub's comparison of two commits gives the commit where their histories part, and the parents and the message of the first. Asking for the commit apart lost: it costs a request for each tag.
- **Its tag is the release of its parent.** A run again at the parent then ends as it does after any release, where taking the tag for one on a later commit held the run back and left the record to the next push. The files that such a run built may state the version before, so it never publishes: while GitHub has no release of the tag, `UntaggedHold` leaves that to the run that built the version commit.
- **`cutter` asks git the same of a clone,** in `MergedTags`. `git tag --merged` leaves such a tag out.

### What the branch holds back

What landed after a run's commit may stop its release ([setdef/Cutter#262](https://github.com/setdef/Cutter/issues/262)). `BranchHold` is asked last, inside the making of the tag, since a push that lands during the other checks still counts, and it reads the branch anew for each package.

- **The build cop's judgment of a revert,** in `BuildCop::Reverts` and `Checkout#undoes?`, so the two workflows can't disagree about which commit is a revert. When git can't answer, the release holds, where the build cop takes the commit for no revert: a wrong no here publishes what somebody reverted, and a release held by mistake comes out with the next run.
- **The later commits, newest first.** A revert counts unless a later one that counts reverts it, so the third revert in a row takes the change away again. Going oldest first and dropping each reverted pair, as the build cop does within a batch, lost: it forgets that the first of the three took anything back.
- **A package by the files that the reverted commit changed.** Going by the changelog entries that the commit added lost: a commit may change a package without an entry, and that package would ship the change with its next entry. A file outside every package's folder may be anybody's, so it holds them all.
- **The setting that a project already has,** `release-without-tag`, read at the tip too. A setting for holds alone lost: it would be a second way to say that a branch releases nothing.
- **Nothing is asked once the tag is made,** so no push leaves a tag without its release.

### Making the tag

Which token Cutter makes the tag object with, and which its reference, is in `GitHub::NewTag`'s comments, by [the rule for every ref](#the-runs-token-first). The release step makes it, since GitHub needs the tag before the release, which the record step comes after. GitHub starts the caller's workflows for a tag that the App's token made, so a second CI run follows; [The checks](#the-checks) says why it ends with a notice.

### The run's token first

Cutter asks GitHub for each tag, move of `stable`, version commit, and push of carried fixes with the run's token, and turns to the App's token only when GitHub refuses ([setdef/Cutter#243](https://github.com/setdef/Cutter/issues/243)). The probes in #243 show GitHub's rule in a public repository: it takes a commit when each of its workflow files, by path and content, is at the tip of some branch. The files may be on several branches, a missing file doesn't count, and neither does a tag's commit. None of GitHub's docs gives the rule for the run's token. By asking, Cutter doesn't rest on it.

A refusal alone doesn't bring in the App's token, which would then also get past a tag rule or a missing permission: GitHub's 403 to an API request doesn't say why. So Cutter also asks whether the commit's `.github/workflows` tree differs from the default branch's, whose files are at a branch's tip. Where it doesn't differ, the refusal is of the caller's setup. The ways that lost:

- **Comparing with the default branch's tree alone, before asking.** It holds back every commit whose files are on another branch's tip, such as each one on trunk once `stable` is the default branch and trunk changed a workflow file.
- **Comparing each file with every branch's tip, before asking.** It costs a request for each branch in every run that releases, rests on a rule GitHub doesn't document, and may be out of date by the time Cutter makes the ref.
- **Reading git's reason for a refused push,** which gives the workflow file. GitHub doesn't document its wording, and its answer to an API request has no reason in it. The run's message has git's reason, so a person can tell a rule on the branch from the workflow files.

A refused tag doesn't use a version up, since GitHub refuses the reference and keeps only a tag object that nothing refers to.

## Several packages, and which jobs count

The jobs check leaves out exactly one job, the one whose ID is the release job's `job.check_run_id`. A rule by name fails, since GitHub names a called job `release / release` and a caller's job may carry that name. A job that runs beside the release job is still in progress, so the jobs check stops the release; that is why the reference says every other job goes in the release job's `needs:`.

That rule is exact only while a run has one release job. So a repository of several packages calls the release workflow from one job, with every package in its `packages` input. A job for each package lost: each would see the others' jobs, a skipped one counts as failed, and no job could stop a tag whose prefix no package has.

### Releasing several packages from one run

One run for trunk releases each package whose changelog calls for a version ([setdef/Cutter#116](https://github.com/setdef/Cutter/issues/116)), each through the checks of one project's release, so one package's hold holds back no other. Pushing each package's tag lost: each tag's run would test again a commit that trunk's run had tested. Each release tells a report what it did instead of writing the step's outputs, and one report writes them for all: the `commit`, `version`, and `tag` outputs hold one release, so they stay the preview's, and the JSON outputs `versions` and `releases`, keyed by tag prefix, hold each. An array lost to the object: a caller indexes an object by a prefix in an `if:` or an `env:`, and GitHub's expressions can't find an item of an array by a field.

The packages share the run's one artifact, and a file goes to the package whose tag prefix, the longest, its path starts with, the rule that gives a tag its package. The ways that lost:

- **An artifact for each package.** An artifact's name can't hold the `/` that most prefixes have, so each package would need a setting that maps its prefix to a name, and the download step, which runs before Cutter's Ruby, would have to fetch every artifact of the run.
- **A pattern of file names in each package's settings.** It is a setting to write and keep right for each package, where the folder needs none.
- **The folder rule for a run for a tag too.** Such a run releases one package, and callers' tag runs upload the package's files with no folder; the rule would hold all of them back.

A file under no prefix holds back every package, since Cutter can't tell whose release it is, and a wrong guess publishes a file under another package's name.

In a run that writes versions on the branch, some packages may be ready to release while others' files lack their version ([setdef/Cutter#314](https://github.com/setdef/Cutter/issues/314)). `BranchRelease` releases the ready ones and then writes the versions of the others. The ways that lost:

- **Releasing nothing until every version is written.** On a busy trunk, some package's version rises before each run, and no run ever releases.
- **The version commit first.** Its push starts CI while the run still releases. That CI run would count tags that aren't there yet and build the same releases again, and in a caller whose CI cancels the run in progress for a new one, it would end this run between a tag and its release, which uses the version up. A run that stops before the version commit loses nothing, since any later run writes the versions, while only this run has the files it built.
- **The version commit in the record step.** It would need the held packages passed between the steps, and doesn't run when nothing was released.

`VersionCommit` leaves out each version that something holds back, and `VersionChange` leaves out one whose files can't be written at the tip, so the rest go on ([setdef/Cutter#195](https://github.com/setdef/Cutter/issues/195)).

The record step records each release in a commit of its own, from the space-separated tags of `record-tag`, so one whose record stops leaves the others recorded, and each package's `record-command` runs alone. One commit for them all lost on both counts. Each record starts the caller's CI on trunk again.

## The settings file

A project keeps the settings the two workflows share in `.config/cutter.yml`, so no input is given twice in step ([setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)). GitHub hands a called workflow an input's default when the caller gave none, so Cutter can't tell a given input from a default and can't report a conflict. Instead, Cutter reads all five release keys from a file that holds any of them, and the inputs are deprecated ([setdef/Cutter#104](https://github.com/setdef/Cutter/issues/104)). With a file that holds none of them, the workflows read their inputs, so a project that moved only its build cop settings keeps reading what it read before.

Cutter reads the file as Psych's `safe_load` reads YAML, and doesn't add rules to what YAML allows. A YAML 1.2 reader written for Cutter lost to "Reuse before you build", and refusing YAML that Psych accepts would make Cutter's opinion a rule to write, test, and document. The cost is that Psych reads a plain value by YAML 1.1's rules, such as `no` as false, which an editor that follows YAML 1.2 reads as a string; the reference says to quote such a value. Cutter publishes the same rules for editors in `schema/cutter.schema.json`, and the tests run one table of files through the schema and Cutter's check, so the two agree.

## The caller's repository, through the API until the record

Until a release is published, the release job reads the caller's repository only through GitHub's API: tags, history, the changelog, the settings file, the commit's tree, and the version files, declared or found. It runs none of the caller's code, so nothing the caller committed runs with the token while the checks decide. The checkouts before then are for a version commit, whose declared lines Cutter writes with git, and for telling whether a commit [reverts another](#what-the-branch-holds-back). Neither runs anything of the caller's. The record step, after publishing, runs the caller's `record-command`, which the reference documents as the caller's code.

## Publishing through a draft

The release is created as a draft of the existing tag with no target commit, its files and `SHA256SUMS` are uploaded, and then it is published.

- **No target commit,** because GitHub refuses one from the run's token when the commit's workflow files differ from the default branch's, the problem behind ADR 0024.
- **A draft,** so nobody sees a release without its files, and because GitHub still takes files on a draft in a repository whose releases it keeps immutable.
- **The prerelease mark on the draft,** because the draft is the one request that creates the release, so no release is published without the mark its version calls for. The mark follows the version's prerelease part, with no setting, since GitHub never makes a prerelease the latest release.
- **The latest mark on the request that publishes,** because GitHub can't make a draft the latest release, and makes each release it publishes the latest unless that request says otherwise, so a patch of an older line took the mark ([setdef/Cutter#179](https://github.com/setdef/Cutter/issues/179)). Cutter compares the versions itself, by the rule that moves `stable`. GitHub's `legacy` value lost: GitHub's docs say that it goes by the release's creation date as well as its version, and not which of the two wins. Marking the highest release again after each lower one lost: it is a request that can fail once the release is out, and changes something only where a release from before Cutter compared versions, or a person, moved the mark.
- **After the tag,** so that a tag that GitHub refuses, or a revert that lands while the files upload, leaves no draft behind. The price is that the version is used up when nothing publishes the draft, which [What GitHub allows](#what-github-allows) guards against. A draft first, and its tag once the files are up, would leave one request between the two. It lost for now: only a job that is killed at that moment would gain from it, and nobody has tried whether GitHub takes a draft from the run's token for a tag that isn't there.
- **`SHA256SUMS` last,** because GitHub may store a file under another name than it was sent, and only its answer to each upload gives the stored name.

## What GitHub allows

GitHub allows the runs of a repository 1,000 requests an hour together, and refuses the rest ([setdef/Cutter#315](https://github.com/setdef/Cutter/issues/315)). A refusal between a tag and its release uses the version up, and nobody hears of it, since GitHub refuses the issue too.

- **A look at what is left before each tag,** in `RequestsLeft`, by the headers of GitHub's last answer, so the look costs no request. It is taken twice: before a package's checks, since a run that is short would spend the rest on checks for packages that it can't release, and right before the tag, since other workflows use the same requests meanwhile. GitHub says that the number may differ from one answer to the next, so `SPARE` leaves a margin.
- **The record counts too.** Each release keeps some requests back for its record, because the record commit starts the run that goes on with what is left. Using all on releases lost: they would stay unrecorded, and nothing would start that run.
- **A wait only once the tag is out,** in `PatientConnection`. A request that GitHub refused did nothing, so it can be made again. Before the tag, nothing is lost by leaving the package to a later run. `Waits` has room for the short limits on many requests at once, and not for the hour, which the job's timeout has no room for.
- **Each token's allowance apart,** in its connection's `Wire`, since GitHub counts the App's token by itself.

## A release with no files

A project that people install from its tag builds nothing to publish, and GitHub attaches the tagged tree to every release as its source archives ([setdef/Cutter#62](https://github.com/setdef/Cutter/issues/62)). So the `artifact` input may be empty, and the release then has its notes alone. A second input, such as `files: false`, lost: it would be a second way to say there is nothing to publish. A named artifact with no file in it still stops the run. Reading it as no files lost: for a build that failed to make its files, with an upload step set to `if-no-files-found: ignore`, Cutter would publish a release with no files and no warning.

The download step doesn't run for an empty input. `actions/download-artifact` downloads every artifact of the run when it is given neither a name nor a pattern, and nothing would read what it downloaded.

## One release at a time

Every run that may release waits in one concurrency group, `cutter-release`, and so does every other run for a branch, but for a pull request's and those on the build cop's `bisect/` branches. Without it, a run for `v0.4.1` could read the tags while `v0.4.0` was still publishing: it counts the tag for its version but only a published release for its notes, so it would list `v0.4.0`'s entries again.

GitHub works out a job's group before any of its steps runs, so the group can't depend on [the name of the mainline branch](#the-names-of-the-two-branches), which only the settings file gives. A feature branch's release job therefore may wait for a release that is going on. With `queue: max`, GitHub doesn't cancel it for that, and a waiting job doesn't take a runner. The ways that lost:

- **The repository's default branch in the condition.** From 1.0.0 on, that is the branch for stable releases, so two runs for `main` could release at once.
- **An input or a repository variable that repeats the name.** The key in the file has to be enough, and two places drift.
- **A first job that reads the file.** It costs a runner in every run, and the jobs check is exact only while `release.yml` has one job.

## The names of the two branches

A project names its mainline branch and the branch for its newest stable release with the keys `trunk` and `stable` ([setdef/Cutter#277](https://github.com/setdef/Cutter/issues/277)). In the code, `trunk` and `stable` are roles, and `BranchNames` has the names. A tag has them through its project's `TagForm`, since which branches a tag may be released from is part of what a tag means. The rules for a name are in `BranchName` and `BranchNamesRule`.

**A run goes by the names in its commit's file, and a release line's run by those on the default branch,** which `RunSettings` decides for every step. A line's run takes `tag-tested-commits-only: true` from there too ([setdef/Cutter#319](https://github.com/setdef/Cutter/issues/319)), since a line cut before a project set it would tag commits that no run tested. It takes the value `false` only from its own file, which goes with its own workflows. A line may be cut long after a rename from a tag before it, and its file then has the old name or none. Its run would record the release on a branch the project doesn't have, and could move a `stable` that the project keeps for something else. Reading the names at the line's commit, as the other settings are read, lost: a person would have to put the keys on each living line, and again on each line cut later. A patch's tag may be on the mainline branch or on a line, so `RunSettings` asks which. Going by the default branch for every such tag lost: after a rename, the tag that would bring the new name to the default branch would itself be judged by the old one.

The price is a wait. From 1.0.0 on, the default branch is where the last stable release left it, so after a rename it has the old name until the next one is out, or until a person makes the mainline branch the default.

**A name that GitHub has no branch of stops everything.** `NamedTrunk` asks for the branch, and `MissingTrunk` turns the answer into a hold and an issue. Without the question, a run for a line would publish its patch and never get the record onto the mainline branch. A run for a feature branch asks too, since in a project that never gave its name, no run is ever for the branch Cutter looks for. The version workflow doesn't ask: its answer publishes nothing, and the release job of the same run does.

## The record commit

After the release is published, the record step writes the record commit on the branch the tagged commit is on: the dated section in the changelog, and what the `record-command` changes. It is a step, not a job, because the jobs check is exact only while `release.yml` has one job.

It commits with git from a fresh checkout of the branch's tip on each try, since the `record-command` needs a working tree anyway; the Git Data API lost for that reason.

The record commit brings the release's version too, when the branch doesn't hold [the version commit it came from](#a-version-commit-that-no-branch-holds). `ReleasedProject` writes the version into each file on the branch that states a lower one, files that came after the release included, so a project's files and its changelog can't disagree about which release they have. The ways that lost:

- **A version commit of its own beside the record commit.** Each would start the caller's CI, and a run between the two would find a recorded release whose version the files lack.
- **Merging the released commit into the branch.** The build cop takes each commit of a list to hold those before it, so it could revert a good commit, and GitHub refuses a merge commit on a branch that requires a linear history ([setdef/Cutter#259](https://github.com/setdef/Cutter/issues/259)).
- **The files as they are in the released commit.** It would take back what later commits changed in them.

When the released commit is on the branch's tip, the record commit is made on it, so that one push brings both and the tag is in the branch's history. git changes only the parent of the commit for that, since the files are the same either way.

A pre-release has no record, so its version goes to the branch in a commit of its own, `Bringing`, or as the released commit itself while the branch hasn't gone on. The record step makes no second try in a later run: a run can't tell from the tags and the changelog that the branch lacks the version, and would have to read every version file each time. The next release brings its version anyway, and nothing on the way reads the files for more than the release before.

A file that states no version Cutter reads, or whose line a later commit took away, doesn't stop the record: the release is out, and the next run that writes a version reports the file. Trunk's files get no version of a patch from a release branch.

A tag on `release/X.Y` is recorded on the release branch first, then on trunk. Trunk's heading is the sign that a release is recorded, so when the release branch's record stops, a rerun records both.

A line is cut at a release's tagged commit, and the commit that records that release is on trunk alone, so the line's changelog lists the release's entries under `## [Unreleased]` until the line's first patch is recorded ([setdef/Cutter#180](https://github.com/setdef/Cutter/issues/180)). The record of a patch therefore writes the sections of the releases before it that the line's changelog lacks, each from its tagged commit, as its release's notes were. The ways that lost:

- **Copying the sections from trunk's changelog.** Trunk's record may have stopped, and a person or a rebase may have added entries to the section since, which the line doesn't have.
- **Recording the release on the line in the push that cuts it.** It would miss a branch that a person cut, and a release whose record on the line stopped.
- **Leaving the entries of the earlier release under `## [Unreleased]`.** The next patch's version and notes would still be right, since Cutter compares them with the release before, but the changelog would call a released entry unreleased for as long as the line lives.
- **Looking at every tag before the patch.** A project whose old releases have no section, from before it kept a changelog, would get one for each. So Cutter goes back only to the newest release with a heading, and a gap below that one stays.

A record that stops warns, adds a line to the summary, and succeeds, and a later run records the release. A red run reaches nobody who doesn't open it, and the next run for the branch finishes the work anyway.

When GitHub doesn't start the caller's workflow on a record commit, the step warns and succeeds too, and the branch's next run tests the commit with those pushed after it. Failing the step lost: it leaves to a person work the next run does anyway. Starting the workflow from a later run of Cutter lost: that run would have to find a record commit with no run among the branch's runs, and a run started on a branch tests its tip, not the record commit, once anyone has pushed after it.

## Starting the per-push workflow

The build cop judges a push by its one commit only when the per-push workflow has a run of the commit's parent, and after a release that parent is Cutter's commit ([setdef/Cutter#158](https://github.com/setdef/Cutter/issues/158)). So each step that starts the caller's CI workflow starts the per-push workflow beside it, through `PerPushWorkflow`, and the summary has a line of its own for that start. One line for both lost: the CI workflow's line says what a later run does when CI doesn't start, and no later run does that for the per-push workflow.

- **The settings file alone gives the name.** An input of the release workflow lost: the caller would give one name in two workflows, where the two drift.
- **A run of the tip is looked for only where Cutter didn't just push.** A commit pushed with the run's token has no run yet. A tip without a CI run may have a per-push run, as when GitHub canceled its CI run, and a second one would test it again.
- **A refused start leaves an issue for its branch,** with a key apart from the release's, since the release is done. One issue for the repository lost: GitHub refuses every start on a release line cut before the workflow existed, and each start on trunk would close the issue that the line's next run files again.
- **The build cop starting a missing run lost.** It would see that the parent has no run only after the next push, and a dispatch runs a branch's tip, never the parent.

## Moving `stable`

From 1.0.0 on, `stable` follows the highest release. The highest release needn't descend from the one `stable` points at, as after a fix released from `release/1.0`, so Cutter forces the branch, through GitHub's API. It is the one ref update Cutter forces.

A forced move of a branch that a project keeps for something else would lose its commits, so Cutter moves the branch only from the commit of one of the project's tags, which is where Cutter leaves it. The tags are read already, so the check costs no request. The ways that lost:

- **Moving it whenever no commit would be lost,** as when its commit comes before the release's. A project may deploy from the branch, and a move would deploy the release.
- **Counting only tags with a published release.** It costs a request for each tag, and a person doesn't keep a branch for something else at a tag of the project.
- **Failing the release.** The release is out and right whatever becomes of the branch, so the record step warns and files the `release stable` issue.

`StableMove` takes the App's token only by [the rule for every ref](#the-runs-token-first). [setdef/Cutter#44](https://github.com/setdef/Cutter/issues/44) gives no reason for choosing an App over the other ways weighed: a person moves `stable`, Cutter drops it, or Cutter moves it only when the release changes no workflow file.

## Issues for a person

A run for a tag files the release's issue for any GitHub error that stops it, even one that may clear ([setdef/Cutter#67](https://github.com/setdef/Cutter/issues/67)): no later run finishes a tag's release, so the tag waits for a person to run the job again. The record step is the other way round: a later run records a published release, so it files only when a later run would get the same answer. ([The design of Cutter's issues](issues.md) has how issues are found and closed.)

A run for a branch files an issue only for a failure no later run gets past, as [A failure in a run for a branch](#a-failure-in-a-run-for-a-branch) says. One that can't tag for want of an App files the `release app` issue only off the default branch ([setdef/Cutter#78](https://github.com/setdef/Cutter/issues/78)). On the default branch, whose tip has moved on where GitHub refuses the tag, `DifferingWorkflows` holds the release with a notice: filing then closing an issue at each such commit would notify whoever watches the repository.

## Version files

A run releases a version only from a commit whose version files, declared or found, state it. In a run with no cut, [of `cut.yml`](#making-the-cut) or [the release job's](#the-release-jobs-own-cut), Cutter writes a version they lack in a commit on the branch.

- **A passing run writes the version whether or not it would release,** as when the caller sets `release-without-tag` to `false`. Writing only in a run that would release its commit lost: a tag that a person then pushes would point at a tree that states the version before.
- **When the tip states the version and no run tests it, Cutter starts CI there and writes nothing** ([setdef/Cutter#155](https://github.com/setdef/Cutter/issues/155)). GitHub can create the run Cutter asked for on a branch at the commit before the one just pushed. Such a run finds its commit's files behind and the tip's files right, and starts CI again. Waiting before the dispatch until GitHub's API gives the new tip lost: no document says that the dispatch reads what that request reads.
- **A project describes a kind of file Cutter doesn't know with a declaration.** A plug-in that the project ships lost: Cutter would run the caller's code, with a token that can push, before the release.
- **A declaration gives a line, not a key in JSON or TOML.** Ruby's standard library has no TOML parser, so Cutter would carry one, and writing a parsed document back changes its key order, quoting, and spacing, where a line rewritten in place changes nothing else.
- **A declaration is literal text** around the version, not a regular expression. Cutter would run a caller's expression on the caller's file in its process, and one that backtracks would hold the run; literal text can't backtrack.
- **A section ends at a line indented as the line it starts below,** so below `"": {` in `package-lock.json` the search stops at the next key, and never reaches a dependency's `"version"`.
- **Cutter ships kinds for lockfiles.** Bundler, Cargo, and uv refuse a locked install once the manifest's version moves without the lockfile's line, so Cutter writes those lines too ([setdef/Cutter#106](https://github.com/setdef/Cutter/issues/106)).
- **An entry with `paths` covers only places at a version Cutter moves** ([setdef/Cutter#189](https://github.com/setdef/Cutter/issues/189)), where one with a `path` writes over whichever version its line states. One line is a line somebody pointed at, and every match in a folder of pages isn't: the version is what tells the project's current examples from a page about an old release. Covering every match of a `path` lost, since it changes what the settings 1.0.0 accepts mean.
- **The release before a commit, and the one whose version its files state, may be two.** After a release from [a version commit that no branch holds](#a-version-commit-that-no-branch-holds), the commits that came meanwhile come after that release and still state the version before it. `NewChanges#written` gives the second: the newest release that the changelog records, since the commit that records a release leaves its version in the files, or whose commit is in the history. The version of the first counts too, for a page that somebody added since. Going by the files' version alone lost: a project may have no file that states it but the places themselves.
- **A project that lists no file with a `path` states its version in the places alone.** Then a place above the release before is what the version commit wrote, or a person raised, so it stands for the version file such a project lacks. It counts only for an entry of which no place states the release before, so a page that mentions a planned version doesn't hold a release back.
- **An entry beside `packages` is every package's, with `{package}` in it.** Repeating the entry in each package lost: it grows with each. The name has to be whole where it starts or ends a text, since one package's name may end another's, and a pin of `pdf-invoice` holds `invoice: "` too. Leaving that to the person who writes the entry lost: the wrong pin is written in silence, and only once the two packages' versions are the same.
- **A run judges whether such an entry covers anything by the texts alone,** whichever version a place states, since the release before of every other package would cost requests for each. An entry whose places all state old versions therefore passes a run.
- **One limit for the files of all entries, 200.** Each file is a request, and the two runs that release a version read them all, three with the proven-commit workflow. That leaves at least 400 of the 1,000 requests that GitHub allows a repository's runs in an hour for the release and the other workflows. A limit for each entry lost: several entries would pass it together. Past the limit, Cutter writes nothing, since a version written into some of the files is the fault the entries exist to prevent.
- **Each place has one writer:** the project's declaration of the line, then an entry with `paths`, then what Cutter finds, then a lockfile's pins. Two writers of one place would each write a pre-release in a spelling the other can't read, and each run would then write it again.
- **A `Gemfile.lock`'s pins come with its kind** ([setdef/Cutter#189](https://github.com/setdef/Cutter/issues/189)). A gem that another requires at exactly its version is stated once for each such gem, so a list of those lines grows with each pair. Only a line that states a version Cutter moves is a pin of this project's: the version of the release before, or the one the project's files state at the commit. The second is there because Cutter may have written `0.4.1` into the pins when a feature lands and calls for `0.5.0`, before any run released `0.4.1`; without it, the pins would stay at `0.4.1` for good. Taking every version between the two releases lost, since a person may have pinned one of them on purpose.
- **The release step writes the version commit,** since it decides the hold, and nothing after it needs to know. The record step lost: it would need an output only Cutter reads, and would run for a release that isn't published.
- **A higher version that a person wrote wins.** Cutter never lowers a declared version, so a person who raises the files to `1.0.0` doesn't have to push the tag before the next run.
- **The tagged tree is checked as part of the publication,** so a run for a tag whose tree states another version stops, since GitHub attaches that tree to every release as its source archives.

A project that declares no version files has them found ([setdef/Cutter#106](https://github.com/setdef/Cutter/issues/106)), and the version commit and the tag's check then use what was found as they use declarations. `UndeclaredFiles` stands for a settings file with no `version-files`, apart from an empty list, which keeps none, as an empty list of rules turns a kind of fix off in `backports`.

- **A found file counts only when it states the version of the release before the commit,** in that release's tagged tree or at the commit, and is then read at the commit, as a declared file is. Fixtures, examples, and vendored packages state other versions, and a project that stamps its version into each build keeps a placeholder, so Cutter leaves all of them alone without a list of folders to skip. Before a project's first release, nothing is found and nothing is asked.
- **The tagged tree keeps a file a person raised by hand** ([setdef/Cutter#118](https://github.com/setdef/Cutter/issues/118)), so a run compares it with the preview and holds, as for a declared file. Choosing at the commit alone lost: a file raised to `1.0.0` was found by no run, and a run for trunk released the previewed version from a tree that states `1.0.0`. Choosing in the tagged tree alone lost: a manifest added since the release, and every file of a project whose last tag was made before Cutter wrote its version, which states the version before that, would never be found.
- **A found file gone from the commit, or with no line there, is left out,** where a declared one holds the run. Nobody wrote the declaration a run would tell the person to put right, so a project that moved or rewrote a manifest since its release would be held until it declared its files.
- **The trees endpoint lists the commit's files,** one request for the whole tree. The contents endpoint lost: a request for each folder. A fetch with git lost to the rule that the release job reads the caller's repository through the API until a version commit. A listing GitHub cut short, past 100,000 entries or 7 MB, finds nothing, since it leaves files out with no sign of which.
- **At most 100 manifests are read,** a request each, and a tree with more finds nothing, so a repository of many example projects can't spend the run's requests.
- **A package's manifests are found under its changelog's folder alone,** so no package takes another's. Its lockfile may be above that folder: a Cargo or uv workspace keeps one lockfile at its root, and raising a member's `Cargo.toml` without it makes `cargo build --locked` refuse the tree, which writing a lockfile with its manifest exists to prevent. A gem's lockfile may be in any folder, the root's or that of another gem that requires it, and its `PATH` section gives the folder of each gem it locks, so `GemPlace` reads each `Gemfile.lock` in the tree, up to 100, and takes those that lock the gem from its folder. Taking the nearest one above, as for a workspace, lost: it misses another gem's lockfile, and Bundler refuses that one just the same. The lockfile counts when its line for the manifest's package name, which `WorkspaceManifest` reads with a `VersionLine` for a name, states the release before.
- **Each tree is listed once, and each file read once at each commit.** A file found in both trees is one `VersionFile`, by its path and its line's texts, so the version commit writes it once.

## Carrying fixes to release lines

Cutter cherry-picks each fix released from trunk onto every release line the project's backport policy keeps living ([setdef/Cutter#59](https://github.com/setdef/Cutter/issues/59), [setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)). This departs from common trunk-based practice, where one owner approves each cherry-pick: the policy is the project's standing answer, and the line's CI and the build cop's revert stand in for the approval, after [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter).

- **The line's CI tests a carried fix, and the build cop reverts it on red.** The reverted cherry-pick keeps its `(cherry picked from commit SHA)` line, so the line no longer lacks that fix, with no state. Trial branches lost: each fix would cost two CI runs, and the record of a skip would vanish with the run.
- **git finds what a line lacks,** fetching trunk's release with `--shallow-exclude` of what the line holds, which gives the exact set whatever merges trunk has. GitHub's API lost on cost: telling a fix needs the changelog at each commit and its parent.
- **A commit is a fix when every entry it adds is under `### Fixed` or `### Security`.** The carry step reads one commit at a time, by the diff alone, and counts an entry that took another's place as reworded, the other way round from [What a release listed](#what-a-release-listed). A fix it misses costs a person one `git cherry-pick -x`, where a wrong carry would release a patch for a change nobody made.
- **A line below 1.0.0 is a line like any other** ([setdef/Cutter#289](https://github.com/setdef/Cutter/issues/289)), and only the default policy tells them apart. A breaking release raises the minor number there, so a project before 1.0.0 leaves a line behind with each break, and the default gives such a line security fixes alone, while it is the newest. The ways that lost:
  - **The default from 1.0.0 on for every line.** `newest-minors: 1` would cut a branch and release a patch for each plain fix, in projects that never asked for either. `newest-majors: 2` counts 0 as a major version, so a project at 1.3 would get its last `0.X` line back.
  - **A separate key for lines below 1.0.0.** A project would learn a second policy, where the rules it has say the same.
- **A policy's rules count a line below 1.0.0,** where the default doesn't, so that the last `0.X` line can take fixes after 1.0.0 with no more to write than any line. The price is that the default can't be copied into a settings file and stay the same for such a line.
- **A line's branch is cut by the push of its first fix,** from its newest tag, as trunk-based practice cuts a branch only when a release needs one. Making the branch through the API at the tag first lost: the line would run CI on a commit that is released already, and the cut would need a token rule and issues apart from the push's.
- **Cutter pushes with the run's token first,** by [the rule for every ref](#the-runs-token-first). The files count as differing where a carried fix changes one too, whatever the line's tip has. Without an App, a refused push carries nothing, and the line's issue says so.

## Pushing gems to RubyGems.org

A gem's releases go to RubyGems.org through a reusable workflow of their own, `rubygems.yml`, which a caller's job after `release` calls with the `releases` output ([setdef/Cutter#52](https://github.com/setdef/Cutter/issues/52)). RubyGems.org's trusted publisher holds the called workflow's file name, since RubyGems.org matches it to the path in the job token's `job_workflow_ref`, so the file's name is part of every caller's setup on RubyGems.org, and renaming it breaks each one.

- **A workflow of its own, not a step or a job of `release.yml`.** The push needs `id-token: write`, and GitHub refuses a whole run whose called job asks for a permission its caller doesn't grant, so `release.yml` asking for it would stop every caller that doesn't push gems. A second job in `release.yml` would ask the same, and break the jobs check besides.
- **The gems of the release GitHub published, not the run's artifact.** RubyGems.org then serves what the release's page lists, the caller names its artifact once, and a job can push only what a published release holds. Each download is checked against GitHub's digest of the file, and a gem whose name carries another version is refused, since RubyGems.org keeps a version once pushed.
- **The gem for the platform `ruby` goes last, and only after the others** ([setdef/Cutter#308](https://github.com/setdef/Cutter/issues/308)). RubyGems and Bundler take it wherever a version has no gem for the computer, and a project may make it one that stops. The job and `cutter connect` both push a gem's files through `ReleasedGem`, whose `PlatformGemsFirst` gives a file that stays back a problem, so the reason reaches the issue as any other problem does. A file named for another version counts toward its gem's name, since a build that ignores the version leaves that platform without a gem. Asking RubyGems.org which platforms it has lost: a push that succeeds or gets 409 already answers, and nothing says which platforms a version should have.
- **Cutter's Ruby exchanges the token and pushes, with Net::HTTP.** The key then lives in the process alone. `gem push` reads the key from `GEM_HOST_API_KEY` or a credentials file, and RubyGems' `configure-rubygems-credentials` action exports it into the environment of every later step of the job. On GitHub Actions, `gem push` also attests the gem by running `sigstore-cli` through `gem exec`, which downloads it when it isn't installed. Cutter attests nothing.
- **A preview reads the run's artifact,** which the gems of the next release come from. The newest release on GitHub needs no input, and lost: it shows what a run published already, never what a build would.
- **The job never fails for a gem it can't push.** It warns and files the release's issue, as the record step does, since a red job in the release's run sends the build cop after the commit just released. A run of the job again pushes what RubyGems.org lacks: RubyGems.org answers 409 to a version it has, and Cutter counts that as pushed. No later run pushes a release by itself, since a run for trunk would have to ask RubyGems.org, on every run, which versions it has. An issue that GitHub refuses, and a download of Cutter or its Ruby that fails, get a warning in a run for a branch, by the rule of [A failure in a run for a branch](#a-failure-in-a-run-for-a-branch), though here no later run does the work. The run's page alone then says that the gems wait. A red job would reach more people, and lost to keeping a released commit from being reverted for GitHub's failure.

## Publishing packages to npm

An npm package goes out through `npm.yml`, by the plan of [Pushing gems to RubyGems.org](#pushing-gems-to-rubygemsorg), and shares its code for the `releases` output, the issue, and the requests ([setdef/Cutter#280](https://github.com/setdef/Cutter/issues/280)). It differs where npm does:

- **npm publishes, from a Node.js that `mise.toml` pins.** npm signs where a package was built, with a Sigstore statement that Ruby's standard library can't make. Cutter's Ruby alone lost for that: a package would go out without the statement that npm adds for every other project. The runner's npm lost since it is older than trusted publishing, and `actions/setup-node` since a third party's action would run in a job with `id-token: write`. [ADR 0018](../decisions/0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md) stands: Cutter's Ruby still uses the standard library alone.
- **The pin is under `[_]` in `mise.toml`,** which mise ignores, so no contributor and no other job downloads Node.js. `exe/install-node` reads it as `exe/install-ruby` reads Ruby's.
- **One secret in one environment.** npm reads the variables that ask GitHub for the job's ID token from its environment, and has no other way. `Program` gives them to that process alone. Every other secret goes the way of [GitHub behind a port](#github-behind-a-port).
- **An artifact of its own, not the release's files.** mise takes an npm package that is attached to a GitHub release over the app's archive. The file's integrity, which npm gives for each version, takes the place of GitHub's digest: a package that npm has from the same file is done, and one from another file stops the release.
- **Access to every package before the first publish.** An app has a package for each platform, each with a trusted publisher of its own, and npm forgets one that isn't used within 2 days. Publishing until npm says no would leave some of a version's packages out.
- **What a package requires at exactly its own version comes first,** which is how a main package names its platforms'. A setting that lists the platforms lost: it would drift from the build.
- **One wait for each layer of the whole run** ([setdef/Cutter#313](https://github.com/setdef/Cutter/issues/313)). npm can take 25 minutes to show a package it took, so a wait after each package adds those times up for every platform. `NpmStep` judges every release first, and `Convoy` then publishes a layer of each before `Lookout` waits once. Waiting release by release lost: a repository of several apps would wait once for each. The wait ends by the clock, since a look takes time too, and a look that fails counts as not shown: one failed request in an hour of looks would otherwise lose the release. The job's `timeout-minutes` holds five full waits. A job that GitHub ends can't file its issue, so change it and `Lookout::LIMIT` together.
- **npm's answer for one version, not for the package.** The answer for a package comes from a cache of up to 5 minutes, so a run right after another would act on what npm no longer has.
- **No restricted package.** Cutter would have to read which versions npm has with the token of the job, which npm gives for a publish alone. Publishing without that knowledge lost: a patch of an older line would take `latest`, and a main package would wait for platforms' packages that npm never shows. A stored token that reads lost to storing none.
- **The caller's workflow is what npm compares,** so the file name of `npm.yml` isn't part of a caller's setup, where that of `rubygems.yml` is.

## Uploading wheels to PyPI

Wheels go out through an action, `pypi/action.yml`, by the plan of the two channels before it ([setdef/Cutter#281](https://github.com/setdef/Cutter/issues/281)). It differs where PyPI does:

- **An action, not a workflow.** PyPI wants the token's `job_workflow_ref` to be a file of the publisher's repository, so no publisher matches a job of Cutter's workflow. A workflow with a stored PyPI token lost, since the token would work for as long as nobody deletes it. A job of the project's that gets PyPI's token and hands it to a workflow of Cutter's lost, since GitHub drops a job's output that holds a masked value.
- **GitHub's copy of Cutter.** The runner downloads the whole repository at the pinned commit for the action, so nothing checks Cutter out, and `$GITHUB_ACTION_PATH` leads to its Ruby.
- **`continue-on-error` in the project's job.** The runner downloads a job's actions before the first step, tries three times, and then fails the job, so nothing in the action can excuse it. The build cop looks at runs, and the line keeps the run green. Having the build cop leave such a job out lost: it knows a job by a name that the project chooses, and a person would still read a red run.
- **uv uploads, from an archive that `mise.toml` pins.** An upload is a form with each field of the wheel's metadata, and Ruby's standard library can't read a zip. twine lost, since `pip` would have to resolve the packages that it needs in the job.
- **Cutter gets PyPI's token, though uv could.** Cutter then hides it in the log, tells PyPI's reasons apart, and asks for it only once every wheel has passed its checks, since PyPI creates the project of a waiting publisher as soon as it gives a token.
- **One wheel for each `uv publish`, the largest first.** uv uploads what it is given in the order of the names. The limit of size is PyPI's for each project, and no request shows it, so the largest wheel finds out, before another is there.
- **Checks by the name of the file.** PyPI refuses a wheel for many reasons. Cutter looks for those a build that works can still meet, and `uv publish --dry-run` finds a file that is no wheel. The list of platforms that PyPI takes grows with each macOS, so Cutter knows only the one that a plain build on Linux gives.

## Keeping a recipe in another repository

Homebrew and Scoop each install from a file in a repository of the project's owner ([setdef/Cutter#282](https://github.com/setdef/Cutter/issues/282), [setdef/Cutter#283](https://github.com/setdef/Cutter/issues/283)). The code calls such a file a recipe, and what is one package manager's alone is in `lib/cutter/homebrew/` or `lib/cutter/scoop/`. A release goes out by the plan of the channels before it, from the files of the GitHub release, and differs where the repository does:

- **A deploy key.** It is the one credential that reaches a single repository, works for a person's account, and needs no page of GitHub's to be filled in. A GitHub App that trusts a workflow would need no stored key. It lost since GitHub offers it to organizations alone, with a policy for each branch, made on its website. A schedule in the tap, with the token of its own runs, lost: it runs late, GitHub turns it off after 60 days without activity, and it can't file an issue in the project.
- **Known by its addresses, not by a setting.** A recipe that installs a project's files has their addresses, so no name can drift from it.
- **Ruby's lexer edits the formula.** Each byte that Cutter doesn't change stays, and Cutter runs none of the formula. `brew bump-formula-pr` lost: it writes one address, where a formula for several systems has more. Prism lost since it is a gem, and [ADR 0018](../decisions/0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md) rules one out.
- **A fault counts only when the recipe there doesn't have it.** Homebrew adds rules, and the runner's Homebrew moves with its image. Requiring a formula with no fault would hold every project's next version for a rule that nobody knew. `brew audit` for every system at once stops at a system that the formula isn't for, so after a fault each system is checked apart, for the formula and for the one there.
- **`brew audit` alone.** It passes a formula that mixes the addresses of two versions, so Cutter moves all of them. `brew install` and `brew test` lost: they run the project's program beside the key.
- **The checkout is the tap.** Homebrew reads a tap at a place among its folders alone, so Cutter checks the tap out there, on a runner that is gone after the job.

### The first recipe

A first recipe goes by the names of a release's files, and a name that has the release's version before the platform doesn't count ([setdef/Cutter#302](https://github.com/setdef/Cutter/issues/302)). Taking the version out of the name, and writing the recipe under what is left, lost: such a file may be a part that the program downloads, as [Fledge's kits are](https://github.com/setdef/Fledge/releases/tag/v0.35.0), rather than a program.

`test/fixtures/homebrew/` has the formula that Cutter writes for each set of archives. Homebrew's check found nothing in any of them. When you change `FirstFormula`, or what it is made of, put them through it again. In a clone of [Homebrew](https://github.com/Homebrew/brew) that isn't your computer's, make the folder `Library/Taps/acme/homebrew-tools/Formula`, copy one file there as `invoice.rb`, and run its `bin/brew trust acme/tools`, then `bin/brew audit --strict --os=all --arch=all acme/tools/invoice`, with `HOME` set to an empty folder.

## Proposing a release to WinGet

WinGet installs from Microsoft's repository, where a version gets in by a pull request ([setdef/Cutter#284](https://github.com/setdef/Cutter/issues/284)). A release goes out by the plan of the channels before it, from the files of the GitHub release, and differs where Microsoft does:

- **A classic token of a second account.** GitHub lets no token narrower than that open a request in a repository that its owner has no right in. The person's own account lost: whoever got its token from the project could release the project. A GitHub OAuth App of setdef's would save the person a page, and [setdef/Cutter#286](https://github.com/setdef/Cutter/issues/286) asks for one.
- **One job on Windows.** Only `winget validate` needs Windows. Writing the manifests on Linux, checking them on Windows, and opening the request on Linux again lost: GitHub rounds each job up to a minute, the whole job takes a third of one, and the manifests would travel in an artifact.
- **WinGet from its release, unpacked,** and not the runner's. The pin in `mise.toml` says which WinGet checks a manifest, whatever the runner's image has. An app for the Store runs without an install once the libraries that the Store would add are beside it.
- **The package and the account in the settings file, not in inputs,** since the build cop reads them too.
- **Cutter's Ruby writes the manifests, not Microsoft's WinGet Create.** That tool asks a person about what it can't tell, and would be a program more with the token.
- **A manifest is raised as text.** Loading and dumping it as YAML would lose a person's comments, order, and quoting. The lines that state a version, an address, or a hash have forms of their own, and `winget validate` finds what a wrong guess would break.
- **A request's version is read from the paths of its files.** A reviewer may edit a title, and a commit's message is text.
- **What the files say, not a setting.** The names give the processor, and the bytes the kind of a setup program and the program of an archive. A setting for each file lost: it would drift from the build.

### Hearing what Microsoft says

Microsoft answers hours after the job has ended, with labels. `WinGetHearing` reads them in each run of the build cop, and has the job of the release's run settle what a request written anew can settle. The ways that lost:

- **A job that waits for the answer.** It holds a runner, for days when the package is new.
- **A schedule of the WinGet workflow's,** which every project would have to add, and which would run while there is nothing to hear.
- **The release workflow's runs for trunk.** They come with a push alone, so a project that nobody pushes to for a week after a release would hear nothing. The build cop has a schedule.
- **The build cop writing the request anew.** It would need the account's token and Windows.

A job that runs again turns the release's run, an old and green one, into a run that goes on. That has effects, read off the code, which the conditions in `Again` and `WinGet::Job` avoid:

- **The build cop** counts such a run by its attempt before, but `RunList#pass_before` goes by the newest attempt alone. A branch that turned red meanwhile would get a longer batch, back to the pass before. So nothing runs again while a branch has a step to take or to wait for.
- **The build cop's `watch`** follows a run that the run's token started, as for a version commit, until 6 hours after GitHub created it. It would hold a runner until the job ends, so nothing runs again sooner.
- **The proven-commit workflow** waits up to 15 minutes for its parent's newest run. And a CI workflow whose runs for a branch share a group makes a push wait for the job, or cancels it. So nothing runs again while a run of the workflow goes on. A push that comes during the job can still cancel it, and a canceled job counts as one that didn't run.

There is no state, as in [the build cop](build-cop.md#stateless). The sign that a label was answered is that the job started after the label came, whether or not the job could settle it, so no label starts the job twice. How often a label came since the release counts the tries.

### What Scoop changes

- **Strings replaced in place.** Writing the JSON out again would reformat what a person wrote. Ruby's JSON parser gives no place of a value, and Psych reads less than JSON, so `JsonWords` takes the words after `JSON.parse` has accepted the text.
- **The highest manifests move.** A formula says in its name that it stays at a version. Scoop reads no manifest name with an `@`, so Cutter takes a manifest that is behind the project's others for one that somebody keeps there. A naming rule of Cutter's, such as `invoice-1.1.json`, lost since nobody would guess it, and trailing digits, as in `python27`, lost since `7zip` has them too.
- **Scoop's validator, and the runner's PowerShell.** It is the check of Scoop's bucket tests and needs no Windows. The runner has no Scoop, so `exe/install-scoop` downloads the schema and the libraries from one commit, each pinned in `mise.toml`. A check that gives no answer refuses the manifest: the same placeholder fault for the old and the new would cancel out.
- **The first manifest rests on a layout.** A release lists a zip's name and not what is in it, and Ruby's standard library reads no zip, so `FirstManifest` takes the layout that Fledge builds.

`test/fixtures/scoop/` has a first manifest that Scoop's validator passed. When you change `FirstManifest`, run `lib/cutter/scoop/check.ps1` on the fixture again, with `pwsh`, a clone of Scoop, and the fixture as its two arguments.

### What a release makes moot

Each recipe holds one version, so an issue for an earlier release asks for nothing once every recipe that could take it is past it. `Recipes::Installed#past?` asks that of the checkout, after the push. Closing by the version number alone lost: a formula such as `invoice@1.1` still lacks its patches.

## Pre-releases toward a major version

With `breaking: pre-release`, a project reads its tags of the pre-releases Cutter makes ([setdef/Cutter#141](https://github.com/setdef/Cutter/issues/141)). Two views of those tags answer different questions:

- **The tags without pre-releases** give the release before, the version, and the notes. A version raised from a beta would be a beta's version, and notes since a beta would leave 2.0.0's notes short.
- **Every tag** gives whether anything is new, the later-tag and taken-tag checks, and the next number. Counting what is new since the last stable release would release a beta at every passing run.

A run for a person's tag of a version without a prerelease part, `v2.0.0` above all, gets the first view alone. On a beta's commit, every tag's view finds nothing new, and would stop the tag that ends the pre-releases. So the news, not the setting, picks the rule that calls for a version. Choosing the rule by the tag's form lost: the form is the project's, the same for the run for `v2.0.0` and the runs for trunk. Adding the rule to `NewChanges` lost to its size: it already forwards the history's questions.

Cutter holds no run for a branch for a beta's tag that GitHub has no release of ([setdef/Cutter#146](https://github.com/setdef/Cutter/issues/146)). The run for a beta's tag that a person pushes counts that tag in the next number, so it calls for the number after it and stops. No run would ever release such a tag, and holding the runs for its commit and the commits before it would leave their changes unreleased. Cutter still holds the runs for a tag of a version without a prerelease part that has no release, since the run for that tag may release it.

Cutter never releases the major version itself, as #141 requires: it waits for someone to push its tag. #141 records no weighing of that against the rule that every release but 1.0.0 needs no person ([setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54)).

Each pre-release gets a version commit, as any version does, and each kind of file Cutter ships takes the version as its ecosystem's tool writes it. One spelling for every kind lost: Bundler refuses a frozen install when `Gemfile.lock` states `2.0.0-beta.1`, where it writes `2.0.0.pre.beta.1`. A project's own declaration always takes Semantic Versioning's spelling, so Cutter can't keep in step a declared file whose tool spells a pre-release otherwise. A file is read back in its kind's spelling, so the version commit, the tagged tree's check, the files Cutter finds, and the proven-commit rule compare one version.

Cutter counts no pre-release as a higher release when it moves `stable`, or a patch to an older line would leave `stable` behind. No pre-release starts a release line, yet the first one makes the minor version before it, such as 1.4, a line: the carry step counts the lines below trunk's newest release, and that is the pre-release, whose minor version is 2.0.

## Commits that prove nothing new

Each release costs the caller a CI run on its record commit, and each new version one on its version commit, and such a commit often changes nothing its parent's passing run didn't prove ([setdef/Cutter#134](https://github.com/setdef/Cutter/issues/134)). `proven.yml` tells the caller's jobs so, early in that run, and gives them the parent's run. A caller's copy of the rule, as setdef/Fledge keeps one, drifts from Cutter's subjects and kinds of commit, so the rule lives here, beside the code that writes those commits.

- **No in a project that tags only tested commits** ([setdef/Cutter#319](https://github.com/setdef/Cutter/issues/319)). The run of a version commit releases that commit, so its own run has to test it. A record commit gets the same answer, since its run releases a version that is stated and that no run released before, as after a failed request. Leaving record commits proven lost: it saves such a project a run for each release, and breaks its rule on the day that one fails.
- **No on a `bisect/` branch, from the workflow itself** ([setdef/Cutter#304](https://github.com/setdef/Cutter/issues/304)). Leaving it to an `if:` of each caller's lost: a project without one has a job that passes there without a test, and the build cop can blame a later commit that is good.
- **A workflow of its own, not a job of `version.yml`.** It needs `actions: read` to read the parent's runs, and GitHub fails a whole run whose called job asks for a permission its caller doesn't grant, so `version.yml` asking for it would stop every caller that doesn't, as in [Pushing gems to RubyGems.org](#pushing-gems-to-rubygemsorg).
- **The commit's changes, never its subject alone.** A subject is text anyone can write, and a wrong yes lets a caller skip its checks and publish an older run's files. So Cutter answers no to every doubt, with a notice, and the job never fails: a no costs a caller one run of its work.
- **The two trees, entry by entry.** A list of the paths a commit changes misses a change of mode, and the compare endpoint lists at most 300 files. Two recursive listings show every added, deleted, or renamed file, every mode, and every submodule. Folders are left out, since a folder's object changes with any file in it. Cutter answers no for a listing GitHub cut short, as it finds nothing in one in [Version files](#version-files).
- **The blob git would name for the rewritten parent.** A version commit passes only when each changed file's SHA in the commit's tree is the hash of the parent's text with each version line written by the declarations that write version commits, so the rule and the writer can't disagree about a line. A diff of the two texts lost: Ruby's standard library has none, and ADR 0018 rules out a gem. The hash is of the file's bytes, not of the text that the rest of Cutter reads, in which each byte that isn't UTF-8 is replaced, so a file in another encoding is judged as any other.
- **A record commit that brings the version is of the kind `version`.** Its tree states another version than its parent's, so files built from the parent aren't what a build of the commit would make, as for a version commit.
- **A version commit with no run is proven in its turn.** One released by its parent's run gets none, and the record commit may be on it. The proof of each of the two goes by the changes of that one alone, so nothing else can hide between them. Starting a run on the version commit lost: it would prove what the parent's run did.
- **Version files at the parent.** Declared files are the same at every commit, and found ones are found at the parent, where they state the release before, as for the version commit that a run for the parent writes.
- **`record-command` from the settings file alone.** The workflow takes none of the release workflow's inputs, which are deprecated, so a project whose settings come from them can't say it has no `record-command`, and Cutter answers no for its record commits.
- **A job that succeeded or was skipped, in the parent's newest run.** The release job writes a version commit only after it saw every earlier job succeed, so a job skipped in that run comes after the release job, such as one that pushes gems only when the run published, and its skip says nothing about the tree. The build cop counts a run's jobs the same way. An older run that passed beside a newer one that failed is doubt.
- **A wait of 15 minutes, a look every 15 seconds.** The release job that writes the commit is still running when the commit's run starts, and jobs after it, such as one that pushes gems, may run for minutes. A longer wait holds a runner, and every job that needs the answer, for a run that may never end.

## Cutter's own releases

Cutter releases itself from `.github/workflows/ci.yml`. setdef's repositories share [20 jobs at once](https://docs.github.com/en/actions/reference/limits), so Cutter's CI spends runner minutes only on what people who use Cutter rely on ([setdef/Cutter#258](https://github.com/setdef/Cutter/issues/258)): the workflows, on the Linux runner they ask for.

- **One kind of runner, and one job after another.** No job starts after a check that failed. A job on Windows for every push lost: it took 12 of a run's 19 minutes to test a system that no workflow of Cutter's runs on. Whoever changes code that behaves otherwise on Windows or macOS runs the gates there before the push.
- **`cut.yml` and `proven.yml` are called, as a project calls them,** though steps could run their scripts and save two short jobs. Those calls are what shows, before a release, that both workflows run on GitHub. No run of Cutter's CI calls `version.yml`.
- **The gate checks the run's commit, and only the archives are made from the cut.** Cutter's version is in its pages, which no check of the gate reads for it, and in the archives. `bin/archives` runs `cutter lint` on the commit it builds, so the settings and the places that state the version are looked at again there. Running the whole gate on the cut lost: each release would pay for it twice, or a change with a broken test would first get a version commit.
- **The gate leaves out what a passing run proved:** the commits `proven.yml` proves, a commit whose whole tree is one that passed, as after a revert or in a run for a tag, and RubyCritic when no file it reads has changed. It asks GitHub for the tree among the 100 newest passing runs. A cache keyed by the tree lost there: a run for a tag can't read what trunk's runs saved.
- **The build cop's `bisect/` branches leave nothing out.** The build cop compares what a job finds at two commits at the same time. A pass taken from an earlier run would have it revert a good commit during an outage.
- **The checks run in turn.** Running RubyCritic beside the others would save up to a minute, and lost: RubyCritic failed in each of three tries beside them on four cores.
- **The archives are made on Linux, in a job after the cut, which GitHub skips when there is nothing to release.** Fledge builds an app for another platform when nothing in it has to be compiled, and `cutter` has no gems. A change that breaks the archives shows in the run that would release it, and no version is used up: Cutter makes the tag only after every job passed, and holds a release whose artifact is missing. A tag that a person pushes comes before its run, so make the archives with `archives.yml` before you push one.
- **The build cop's `bisect/` branches make the archives too,** of the version that the cut gives them there. Leaving them out lost: the build cop takes a job that didn't run in a trial for no pass, so it would leave each commit that breaks the archives to a person.
- **A release tries the app for Linux on x86-64, and none of the others.** The apps for macOS, Windows, and Linux on ARM64 are published without having run. They have the same code of Cutter in them, and Fledge tests the Ruby they carry on each of those systems. Emulating the systems on Linux lost: a release would wait on an emulator that CI downloads, to test Fledge's work again.
- **`archives.yml` makes the archives without a release.** An input of `ci.yml` for it lost: the build cop and the search for a passing run would take such a run for a run of CI.

## Traps

- **An entry under a dated section of which the release listed nothing else.** Cutter takes such a section for history that a person wrote later, so it misses an entry added to a section whose every other entry was reworded.
- **A package's prefix in the deprecated `packages` input.** `BranchNamesRule` refuses a branch name that is a folder of a package's release branches, and sees only the packages in the settings file. GitHub refuses the push that cuts such a line.
- **A line whose workflows pin a Cutter from before the keys** goes by `trunk` and `stable`, whatever the default branch's file says.
- **A second job in `release.yml`,** or a caller that calls it from two jobs, breaks the jobs check, which leaves out only the job that asks.
- **A changelog renamed or moved between releases** reads as having no earlier entries, so every entry counts as new.
- **A build that ignores `version`.** Cutter publishes its files of another version under the release's name, and can't look inside them.
- **A caller's step that merges artifacts with the pattern `*`** merges the version job's `cutter-version` record in too, and Cutter publishes it. With several packages, a run for trunk finds it under no tag prefix, and holds every package back.
- **A repository of several packages whose build uploads its files with no folder.** Its runs for tags release, and its runs for trunk hold every package back, since no file is under a prefix.
- **A run for a branch finishes one release,** the newest published before its commit, so an older unrecorded release waits for a person.
- **A trunk whose rules require signed commits.** GitHub refuses the record commit there, since git makes it unsigned.
- **The version files and the `record-command`.** The record step runs the command on the branch as it stands after the release, where a later version commit may be, and a command that raises the declared files writes the older version back until the next passing run.
- **A release tagged on a tree that doesn't state its version,** as before a project's files were written by Cutter, gives the tagged tree nothing to find, so a file raised by hand before the next release is found by no run, and a run for trunk would release the version it previews from a tree that states another. The reference tells such a project to push the tag with the commit, which holds the run for trunk, or to declare its files.
- **A line cut from an old tag.** GitHub refuses the run's token the push that cuts it once a workflow file of the tag is at no branch's tip, and takes every later push, since the line's branch then has them.
- **A line below 1.0.0 whose workflows pin Cutter v2.8.0 or earlier,** which releases nothing from one. Cutter cuts it with the workflows of its newest tag. The carry step can't change the pin, since it is in a workflow file, and can't tell what it would have to change with it. So the fix waits on the branch until a person changes the pin, and the summary of the line's run says that it can't release.
- **A line whose newest tag has no release, and whose branch gets a commit with no fix.** What the tag listed counts as new for the notes, so the branch releases it under the next version. That is right for a release that stopped, and wrong for one that a person deleted for a fault. GitHub's answers don't tell the two apart.
- **A fetch answered 403 for a rate limit** reads as a refusal in the record and carry steps, as in [the build cop](build-cop.md#traps).
- **A version commit's parent built the version before.** Its run named the version the commit releases, but built the parent's tree, whose version files state the version before. A caller that takes that run's files publishes them under the commit's tag, so the `kind` output tells a version commit from a record commit, and the reference's example takes the parent's files only on a record commit.
- **A RubyGems.org trusted publisher matches any commit of Cutter.** Any workflow of the caller's repository that calls `rubygems.yml` can push, on any branch, and only an environment in the publisher narrows that, as [Let only some runs push](../../how-to/push-gems.md#let-only-some-runs-push) describes.
- **A major version's tag on a beta's commit.** That commit's version files state the beta's version, so the run for the tag stops, and the tag uses the major version up: it is the release before every later commit. The breaking entries stay under `## [Unreleased]`, since no beta was recorded, so the next run for trunk calls for the next major version's first pre-release. [Release the major version after pre-releases](../../how-to/release-major-version.md) tells a person to raise the files first.
- **Each kind reads a pre-release in its spelling whatever the `breaking` setting.** A project with `auto-release` compares a file that states `2.0.0.pre.beta.1` with its preview, and a version with a leading zero, such as `1.02.0`, holds a run as a version Cutter can't read, as it does for every project.
- **A push between the last look at the branch and the tag.** `BranchHold` and the tag are separate requests, so Cutter doesn't see a revert that lands in the moment between them.
- **Microsoft's labels.** `Review` has the names of those that Cutter acts on. Microsoft may add or rename one, and Cutter then says nothing of it, unless its bot also asks for the author's feedback.
- **What the tests can't show.** The stand-in for GitHub's API answers what each test tells it to, so these rest on GitHub alone: a feature branch's release job that waits in the group of releases; a `stable` move, a version commit, or carried fixes pushed with the App's token, and the workflows GitHub then starts; a per-push workflow that the release workflow starts beside CI, and whether GitHub creates that run at the commit just pushed; the run's token's refs at a commit whose workflow files differ from the default branch's in a private repository, since #243's probes ran in a public one; a pre-release that stays one when Cutter publishes its draft; a tag ruleset that keeps `v1.0.0` from both tokens; the trees endpoint's answer to the run's token in a private repository, which was checked in a public one alone; and the release job getting the version job's record in a rerun's later attempt. For the RubyGems.org workflow: the token's `environment` claim for a job that names an environment with `deployment: false`; RubyGems.org's answer to an exchange it accepts, and to the push; and a run of the `rubygems` job again getting the `release` job's `releases` output from the earlier attempt. For the PyPI action: PyPI's answer to an exchange it accepts, and to the uploads. For the npm workflow: npm's answer to an exchange for a package whose trusted publisher it has forgotten; the publish and its provenance statement; and how soon npm serves a version. For the Homebrew workflow: that GitHub's runner lets the job write among Homebrew's folders; that a push with the deploy key lands; that a job of a called workflow with `cache-mode: none` starts; and what `gh` and GitHub answer when `cutter connect homebrew` adds a key, a secret, an environment, and a formula. For the WinGet workflow: the fork, the branch, and the request that the account's token makes; the labels that Microsoft's bot puts on and takes off after a push; the job of a release's run that the build cop runs again; and that the address with the filled-in form for a classic token goes on working, since GitHub documents such addresses for fine-grained tokens alone.

## What it doesn't do

- It doesn't release the major version after pre-releases, or write it into the version files: a person does both, as [Pre-releases toward a major version](#pre-releases-toward-a-major-version) says.
- It doesn't retry a request. A run gives up at the first failure, and running the job again starts over from the first check, as [The checks](#the-checks) says.
