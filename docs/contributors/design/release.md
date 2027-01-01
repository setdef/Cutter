# The release workflow's design

This page is for the people who change `prepare.yml`, `release.yml`, and the jobs that publish a release elsewhere. Three decisions hold them up: by [ADR 0027](../decisions/0027-cutter-commits-a-version-number-and-its-dated-changelog-heading-to-the-branch-immediately-and-tags-that-commit-after-test-automation-passes.md), Cutter commits a version to the branch before the tests, and tags that commit once they pass; by [ADR 0028](../decisions/0028-the-run-that-tested-a-commit-releases-it-with-a-github-apps-token-only-where-github-refuses-the-runs-token.md), the run that tested the commit releases it, with a GitHub App's token only where GitHub refuses the run's; and by [ADR 0018](../decisions/0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md), Cutter's Ruby uses the standard library alone. Many GitHub facts here are shared with the build cop and listed in [its design](build-cop.md#the-facts-it-rests-on).

## GitHub behind a port

The deciding code in `lib/cutter/` reaches GitHub only through a port shaped by what a release asks, such as whether a commit is on `trunk`, and gets a boolean back. A port shaped like GitHub's REST API would hand every check JSON and statuses, and every check's tests would build GitHub's answers by hand. So the deciding code's tests run in memory against a fake, and when GitHub answers otherwise than expected, the fix stays in `lib/cutter/github/`.

The adapters' tests run against a WEBrick server on the loopback address, not WebMock. WebMock patches `Net::HTTP` in the process, so the adapter's sockets, timeouts, and headers would never run in a test.

Each script reads its inputs from environment variables that GitHub sets from the step's `env:`, never from `${{ }}` in a `run:` script, where GitHub pastes the caller's text in before the shell parses the line. The token and the App's key come on standard input, as CONTRIBUTING.md's Security section requires of a secret.

## Two jobs and a note

The first job of a run makes the commit, and the last one tags it. What the second has to know of the first is in a note, `PreparedNote`, which travels as the artifact `cutter-prepared`: the commit and its tags, or that the branch was red.

- **An artifact, not an input.** The caller would have to pass an input from one job to the other, and Cutter couldn't tell a caller who left the line out from a run with nothing to release.
- **A missing note proves nothing.** The download may have failed, and the job would pass as if there were nothing to release. So a failed download fails the job, and without a note the job looks for the run's commit on the branch.
- **The commit is read again before the tag,** since the branch moves while the tests run. `BranchVersions` answers for `prepare`, the release, and the build cop what Cutter did on the branch, so they can't disagree.
- **A job run again finds its commit by the address of its run,** which is in the commit's message. Whoever rewrites that message has the job make a second commit.

## Which events release

`Trigger` lists the events that Cutter releases for, `push` and `workflow_dispatch`, and passes a run of any other before a job asks GitHub anything. `release.yml` repeats the list in each condition that keeps a secret, an environment, or the releases' concurrency group from such a run, since a workflow can't ask Ruby there, and a test holds the two together. Listing the events to pass instead lost: GitHub has dozens, and each one missing from the list turned a run red, which could cost a commit ([setdef/Cutter#331](https://github.com/setdef/Cutter/issues/331)).

The same list says which runs tell anything about a branch or a commit: those that the build cop reads, the look for a red branch before a version, the look at whether an older version's branch passed, and the search for a release's run for WinGet. GitHub lists a fork's pull request among the runs of the branch whose name the fork's branch has, and a scheduled run beside the pushes. The ways that lost:

- **A red run of another event counts, and a green one doesn't.** A stranger's pull request, or a scheduled run in an outage, would turn trunk red.
- **Every run counts.** A green run of another event would clear a failed push, and Cutter's commit would never be taken back.
- **An issue for another event's red run.** It is a new kind of issue for a failure that GitHub already tells people of.

## Making the commit

`prepare` works in a checkout, with git, where everything else before a release goes through GitHub's API: the `record-command` needs a working tree. Each try starts from the branch's newest commit, not the run's, so that what others pushed meanwhile is in the release and is tested with it. After three lost races, the next run does it.

- **Nothing is made while the branch is red,** by the newest run that ended there. The tests would fail for both commits, and the build cop would have one more to take back.
- **Nothing is made while an earlier version is neither tagged nor taken back.** Two untagged versions on one branch would leave the build cop to take back the older one from under the newer.
- **Nothing is made on top of a commit that takes Cutter's back.** The branch stands as it did when the version failed, and the same version would fail again. A push that came between the two is a reason to try, and so is any after them: waiting for another push in either case would leave the changes of the version to a person.
- **Cutter's commits are found by their author.** GitHub gives the newest 100 commits of a branch in one request, and somebody may push more than that before a version is taken back. `prepare` would then make a version on top of one that never came out.
- **A run is started for what waits,** by the release job, once the version before is out or a red branch is green. Without it, a change pushed during a release would wait for the next push.
- **The `record-command` runs with the token out of its environment, and beside a process that has it.** It is code of the project's trunk, which whoever may push there can change anyway. A job without the token would have to hand its files to the one that pushes, in an artifact that any job of the caller's can upload too.
- **The late entries of the changelog are reported once the commit is made,** in `LateDesk`, so one issue desk settles both.

## What a run releases

A run releases what `prepare` made, in `PreparedStory`, or a person's tag of 1.0.0, in `TagStory`. Each story answers the same questions, so nothing after it asks which kind it has. The two differ in whose fault a problem is: a person hears in an issue why their tag can't be released, while the notes and the heading of Cutter's commit are Cutter's to get right.

Every other tag that a person pushes is left alone. To release it would be a second way to release ([ADR 0027](../decisions/0027-cutter-commits-a-version-number-and-its-dated-changelog-heading-to-the-branch-immediately-and-tags-that-commit-after-test-automation-passes.md)), from a commit that needn't state its version.

A person pushes the tag of 1.0.0 together with its commit, before the tests, where Cutter tags its commits after them ([setdef/Cutter#350](https://github.com/setdef/Cutter/issues/350)). ADR 0027 rules a tag before the tests out for Cutter, since a failure would use the number up. For 1.0.0, the person who pushed the tag can delete it, and Cutter then counts the number as free, since it goes by the tags that are there. The price is a hold: a 1.0.0 that failed keeps every later version back until that person has deleted the tag and reverted the commit.

Pushing the tag after a green run lost. Cutter's commit waits for its tests alone, and is tagged as soon as they pass. A person's would wait for the person to come back, which may take days. Meanwhile trunk would state a version that isn't out, and Cutter would have to hold every other one. `AwaitedStable` does that for a commit that somebody pushes without its tag.

Three things can keep a commit from its tag, and each ends the job in the way that the build cop needs. A revert counts by its message alone, as `git revert` writes it. Asking git whether it undoes the whole change lost: a person who resolves a conflict in the changelog writes a revert that git can't confirm, and the change would go out. A version held back by mistake comes out a run later.

- **Another job didn't pass, or somebody reverted the commit, or one that the version has.** The job succeeds and says why, and [the build cop](build-cop.md#cutters-commit-first) takes the commit back. Failing for a skipped job lost: the build cop would run the release job again for nothing, and then report the version number as what broke the tests. So a job that neither passed nor failed gets an issue, since nobody opens a green run.
- **The run built no files, or files that can't be published.** The job fails, since a later run of the same commit would build the same. The build cop then takes Cutter's commit back.
- **GitHub failed.** The job fails, and the build cop runs it again, as [When a job fails](#when-a-job-fails) says.

## A download that fails partway

`actions/download-artifact` unpacks an artifact while it arrives, so a step that fails can leave some files whole, some cut off, and some missing ([setdef/Cutter#356](https://github.com/setdef/Cutter/issues/356)). The folder alone doesn't show that, so each job or action that goes on past the step gives Cutter the step's `outcome` in `CUTTER_ARTIFACT_DOWNLOAD`. A step that GitHub skipped has the outcome `skipped`, which isn't a failure. `continue-on-error` stays, so that Cutter is the one to say what went wrong: in the release job, a failure of GitHub's for the build cop to run again, and in the jobs after it, which stay green, an issue for each release or, in a preview, a line in the summary.

The release job asks GitHub whether the run uploaded the artifact, since the step fails for a missing artifact too, which is the commit's fault. The other jobs can't ask, since the token their callers give them doesn't ask for `actions: read`, and from a folder with no file in it they can't tell which of the two happened.

A preview then gives both causes. The jobs that publish from the artifact, for npm and PyPI, run `actions/download-artifact` again when the download failed, with the artifact's name as `pattern` in place of `name`, into a folder of its own. With `pattern`, the action succeeds and brings nothing when no artifact matches. So a step that succeeds and leaves its folder empty shows that the run didn't upload the artifact, and anything else is a failed download ([setdef/Cutter#359](https://github.com/setdef/Cutter/issues/359)). Cutter publishes nothing from the second folder, since a pattern can match another artifact than the one of that name. The ways that lost:

- **`pattern` alone.** The action reads it as a glob, so a caller whose artifact has a name such as `npm[x]` would have to rename it.
- **Asking GitHub's API,** as the release job does. It takes a permission that callers don't grant.

## The release before a commit

For the version and for the notes, Cutter compares a commit with the release before it, and counts that release differently. For the version, it is the highest earlier tag, released or not: a tag never moves, so once a run for `v0.4.0` stops, `0.4.0` is used up. For the notes, it is the highest earlier tag that GitHub has published, so the entries of a stopped release don't vanish from the next one's notes.

On a release branch, only what is new since the counted tag calls for the version: the highest earlier tag whose version could have what it listed ([setdef/Cutter#303](https://github.com/setdef/Cutter/issues/303)). The notes still go by the published release. On trunk, a stopped release's change still counts, since trunk can release whatever it calls for. `NextAncestry` answers for the commit that `prepare` is about to make: a tag on the branch's newest commit itself comes before that one, though it comes before the newest commit in no history.

`CountedTag` goes from the newest published release, or a version the changelog dates, up to the commit, and judges each tag by what it listed since the counted tag before it, [entries under dated sections](#entries-under-dated-sections) included. Cutter finds those against the published release, so it leaves out one that the changelog at the counted tag's commit has as often: that tag had it. The ways that lost:

- **The highest published release.** Once the release of X.Y.0 is deleted, what broke in it would call for the next minor version, which a release branch can't release, for as long as it lives.
- **The highest earlier tag, released or not.** The run for a tag may stop at a change that its version can't have, and that change would then go out in the next patch.
- **Whether GitHub has a release of the tag.** A deleted release and a stopped run leave the same tags and releases.
- **Judging each tag by all it listed since the published release.** After the releases of `v2.0.0` and `v2.1.0` are both deleted, `v2.1.0` still lists what broke in 2.0.0, which no minor version could have by itself.

## What a release listed

What a release listed is the entries under `## [Unreleased]` at its tagged commit. No release's notes are stored anywhere: the tags, the releases, and the changelog's history hold everything. After a release, every entry there is new. In a project whose tags are older than its use of Cutter, or on a release branch cut from such a tag, `## [Unreleased]` may still hold what the release listed, so only the difference is new.

An entry reworded since the tagged commit keeps its identity ([setdef/Cutter#99](https://github.com/setdef/Cutter/issues/99)), so a run in between doesn't release a version for reworded words alone. But a commit can also change an entry's words because it changes what the software does, such as a pin that moves again, and take the place of a released entry with an entry for something else ([setdef/Cutter#153](https://github.com/setdef/Cutter/issues/153)). Counting such an entry as the release's loses the change: no later version calls for it, and nobody hears of it. An entry that is new by mistake costs one needless version. So Cutter counts an entry as reworded only on evidence, and as new otherwise.

The evidence is what else the commit changed. Cutter reads the commits after the tagged one along first parents, and follows a released entry only through those that change the changelog and other documentation alone, taking such a commit to change nothing the software does. Within one such commit, a diff of the two listings shows which entry took which one's place. The ways that lost:

- **The diff of the two commits' listings alone.** It shows that an entry stands where a released one stood, and nothing of whether it says the same.
- **Similar words, or the same numbers and code.** In this project's history and that of others, a commit that adds a feature often adds one clause to an entry, and keeps more of its words than a commit that only explains it better. `0.22.12` and `0.22.13` differ in one character.
- **The same text or nothing.** It can't lose a change, and releases a version for each reworded entry, which #99 rules out.
- **Whether anything but documentation differs between the two commits.** Trunk moves on, so any commit of code would turn a rewording beside it into a new entry, as in the case #99 reports.
- **The type in a commit's message,** such as `docs`. Cutter doesn't ask its callers to write one, and a message is text anyone can write.

Documentation is the changelog, and Markdown in a README, another changelog, or a folder named `doc` or `docs`. Other Markdown may be what a project ships, such as templates or the pages of a website.

The commits don't always show which it is. A commit of documentation may add to a released entry a change that an earlier commit of code made and left out of the changelog, put a wholly new entry where a released one stood, or merge two released entries into a new statement, and the Markdown of a README or a `docs` folder may be what a project ships. So whenever Cutter counts a reworded entry as the release's, the run says which one, and when to add it again. It can't say so of an entry that takes up the old words of a released entry that was reworded, since that one matches by its text.

An entry whose change rises keeps no identity, whether or not its words changed: one that gains the `**Breaking:**` marker, or moves under a heading whose change is higher, is a new entry, and calls for the version its change does ([setdef/Cutter#127](https://github.com/setdef/Cutter/issues/127)). Here a missed entry costs more than a line: the release it was counted with went out with a smaller change, and with the entry counted as that release's, no later release calls for the change either. A rewording that keeps or lowers the change keeps the identity.

Where several entries took the place of several released ones, each added entry, from the most change down, takes the released entry of the least change at or above its own, and one that finds none rose. Comparing each added entry with the highest released change in its place lost: a breaking entry written beside a reworded breaking one, where a fix went, would pass for the one released breaking entry.

### Entries under dated sections

git can put an entry that a commit adds under `## [Unreleased]` into the section that Cutter has just dated, when the commit is rebased or merged over Cutter's: the lines around the entry moved there, so git finds no conflict ([setdef/Cutter#168](https://github.com/setdef/Cutter/issues/168)). Read by its place alone, the entry is history, and its change ships in a release whose notes and version don't mention it. So Cutter compares each dated section with what its release listed, and counts an entry that a commit of code added as new. The ways that lost:

- **An issue for every such entry.** A person would do by hand what the commit already shows. Meanwhile another entry releases the change, under a version that may be too low when the change breaks something.
- **A release of every such entry.** A person may add a forgotten note to a dated section on purpose, and that mustn't release a version. The files the commit changed are the evidence, as for a reworded entry, and a commit of documentation alone leaves the question to a person.
- **Moving the entry back to `## [Unreleased]`.** Cutter would rewrite the project's dated history, and by a guess. The entry stays where it is, so the next release's section repeats it.
- **The commits' diffs of the dated sections alone.** They miss a merge whose first parent never had Cutter's commit, where the whole section is new. They also cost requests for each commit on every run, where comparing the listings costs one request until they differ.
- **The dates of the commits,** since a rebase keeps the author's date, which is then before that of Cutter's commit. An entry that git moved in a working tree, as `git pull --autostash` does, is committed after it, and looks like one written there on purpose.
- **A check in the caller's CI.** Each project would have to add it, and it would turn a branch red for work Cutter can do.

A section that the newest release's commit already had is compared with itself there, so a project's history from before Cutter costs nothing. A section dated since is compared with what its release's tagged commit listed. Cutter copies a section from a release branch to trunk after the release, so that commit isn't always the newest release's.

An edit of a dated section is followed as a rewording is, but through commits of code too: no edit there states a change by itself.

Cutter diffs the two listings in its Ruby, because Ruby 4.1's standard library has no diff and ADR 0018 rules out a gem. GitHub's compare patch lost: it lists at most 300 changed files.

## The changelog reader and writer

Cutter reads a changelog with a reader written for it, since it needs one section of one format, and ADR 0018 rules out a Markdown gem. The reader skips a paragraph instead of refusing it, since Keep a Changelog's example has one under a release's heading. It refuses a `###` heading that isn't one of Keep a Changelog's six. Reading the entries under such a heading as a patch lost: Cutter would give a wrong version in silence, such as a patch for a `### Breaking` entry.

`prepare` finds the entries to move under the dated heading with the reader's code, so the two agree on which lines are entries, and edits the lines in place, so every other line stays as it was. Rebuilding the section from its entries lost: it would drop the paragraphs, comments, and link definitions that the reader skips.

The section of a version from a release branch is copied to trunk's changelog, in a commit of its own, after the release. The first commit of a release branch may lack the headings of releases before it, when an earlier Cutter tagged them, so `EarlierRecords` writes those too, each from its tagged commit. Copying them from trunk's changelog lost: people may have added entries to the section since, which the branch doesn't have.

## When a job fails

The build cop counts every failed job of a run, so a job of Cutter's that failed for GitHub could get a commit reverted that had nothing to do with it ([setdef/Cutter#169](https://github.com/setdef/Cutter/issues/169)). The adapter turns every way the network or the server can fail a request into a `GitHub::Error`, so the code that decides rescues one class ([setdef/Cutter#172](https://github.com/setdef/Cutter/issues/172)). Rescuing `StandardError` lost: a defect in Cutter would pass for a failure of GitHub's. What happens then depends on the job:

- **`prepare` succeeds, and the tests go on without a release.** Nothing is lost yet, and a later run makes the version. A refusal that every run meets gets an issue. The steps that download Cutter and its Ruby excuse themselves in the workflow, since none of Cutter's Ruby runs before them.
- **`release` fails, and in a run for a branch the build cop runs it again for a day.** The version is on the branch by then, and the next one waits for it, so the release can't be left to a later push. Its last step runs only for a failure of GitHub's, and the build cop knows it by its name, as it knows a job that never got a runner ([Reruns and runs with no verdict](build-cop.md#reruns-and-runs-with-no-verdict)). The `failure` output tells the step whose fault it was, since a build that failed to make its files has to count against the commit.
- **A job after the release succeeds, and files an issue.** The release is out, and a red run would send the build cop after its commit. No later run publishes that version by itself.

A desk that can't file an issue fails its run elsewhere, so that nothing is lost in silence. In the caller's workflow on a branch that would be the same red run for GitHub's failure, so there `Issues.ci_desk` gives a desk that only warns.

A step after the tag may fail too. The job run again goes on from what is there: it finds the tag, deletes the draft of the earlier try, and publishes.

## The Ruby a job runs Cutter on

`exe/install-ruby` downloads Outfit's Ruby in each job, by the URL and SHA-256 in `mise.toml`, so callers' jobs, Cutter's gates, and contributors use one pin. The ways that lost:

- **`ruby/setup-ruby`.** It doesn't install Outfit's builds.
- **`jdx/mise-action`,** which Cutter's CI uses. It would run a third party's action and download mise in every job that holds a caller's token, to do what `curl`, `sha256sum`, and `tar` do on the runner.
- **The URL and SHA-256 in each workflow file.** Six steps would need the same edit for each new Ruby.

## The run's token first

Cutter asks GitHub for each tag, move of `stable`, and push of backported fixes with the run's token, and turns to the App's token only when GitHub refuses ([setdef/Cutter#243](https://github.com/setdef/Cutter/issues/243)). The probes in #243 show GitHub's rule in a public repository: it takes a commit when each of its workflow files, by path and content, is at the tip of some branch. The files may be on several branches, a missing file doesn't count, and neither does a tag's commit. None of GitHub's docs gives the rule for the run's token. By asking, Cutter doesn't rest on it.

A refusal alone doesn't bring in the App's token, which would then also get past a tag rule or a missing permission: GitHub's 403 to an API request doesn't say why. So Cutter also asks whether the commit's `.github/workflows` tree differs from the default branch's, whose files are at a branch's tip. Where it doesn't differ, the refusal is of the caller's setup. The ways that lost:

- **Comparing with the default branch's tree alone, before asking.** It holds back every commit whose files are on another branch's tip, such as each one on trunk once `stable` is the default branch and trunk changed a workflow file.
- **Comparing each file with every branch's tip, before asking.** It costs a request for each branch in every run that releases, rests on a rule GitHub doesn't document, and may be out of date by the time Cutter makes the ref.
- **Reading git's reason for a refused push,** which gives the workflow file. GitHub doesn't document its wording, and its answer to an API request has no reason in it. The run's message has git's reason, so a person can tell a rule on the branch from the workflow files.

A refused tag doesn't use a version up, since GitHub refuses the reference and keeps only a tag object that nothing refers to.

## Several packages, and which jobs count

The jobs check leaves out exactly one job, the one whose ID is the release job's `job.check_run_id`. A rule by name fails, since GitHub names a called job `release / release` and a caller's job may carry that name. A job that runs beside the release job is still in progress, so the jobs check stops the release; that is why the reference says every other job goes in the release job's `needs:`.

That rule is exact only while a run has one release job, and while `release.yml` has one job. So a repository of several packages calls the release workflow once, and everything that Cutter does after a release is a step.

A job that GitHub skipped hasn't passed, in every project ([setdef/Cutter#347](https://github.com/setdef/Cutter/issues/347)). In a run where no job failed or was canceled, GitHub skips one only for an `if:`, its own or that of a job it needs, and its API gives the conclusion `skipped` and nothing of why. An `if:` that is right leaves the same record as one that turned the tests off by mistake. So a project says that a job had nothing to do by letting it run with its steps skipped, for which GitHub's API gives `success`. That takes a runner for a moment. A mistake in a step's `if:` still passes, but no job drops out for the `if:` of another. The ways that lost:

- **Taking a skip for a pass.** After one mistake in the `if:` of the tests, every version would come out untested, from runs that are green.
- **Reading the workflow file for the reason.** The file has the condition, and nothing of whether it is right.
- **Going by how the job ended when it last ran.** Tests that a mistake turned off passed when they last ran, too, and on another commit.
- **A setting with the names of the jobs that may be skipped** ([setdef/Cutter#157](https://github.com/setdef/Cutter/issues/157)). A job is on that list because a project means to skip it at times, and a wrong skip of it looks like a right one there as well.

One commit is for every package that has something new, and gets a tag for each ([setdef/Cutter#116](https://github.com/setdef/Cutter/issues/116)). Commits apart would need a run each, one after another. The price is that a build that fails for one package stops them all, as a broken trunk does.

The outputs `versions` and `releases` are objects keyed by prefix. An array lost: a caller indexes an object by a prefix in an `if:` or an `env:`, and GitHub's expressions can't find an item of an array by a field.

The packages share the run's one artifact, and a file goes to the package whose tag prefix, the longest, its path starts with, the rule that gives a tag its package. The ways that lost:

- **An artifact for each package.** An artifact's name can't hold the `/` that most prefixes have, so each package would need a setting that maps its prefix to a name, and the download step, which runs before Cutter's Ruby, would have to fetch every artifact of the run.
- **A pattern of file names in each package's settings.** It is a setting to write and keep right for each package, where the folder needs none.

A file under no prefix stops every package, since Cutter can't tell whose release it is, and a wrong guess publishes a file under another package's name.

## The settings file

A project keeps its settings in `.config/cutter.yml`, so no input is given twice in step ([setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)). An input is left only for what a workflow file alone can give: an artifact's name, a secret, and an environment.

Cutter reads the file as Psych's `safe_load` reads YAML, and doesn't add rules to what YAML allows. A YAML 1.2 reader written for Cutter lost to "Reuse before you build", and refusing YAML that Psych accepts would make Cutter's opinion a rule to write, test, and document. The cost is that Psych reads a plain value by YAML 1.1's rules, such as `no` as false, which an editor that follows YAML 1.2 reads as a string; the reference says to quote such a value. Cutter publishes the same rules for editors in `schema/cutter.schema.json`, and the tests run one table of files through the schema and Cutter's check, so the two agree.

## Publishing through a draft

The release is created as a draft of the existing tag with no target commit, its files and `SHA256SUMS` are uploaded, and then it is published.

- **No target commit,** because GitHub refuses one from the run's token when the commit's workflow files differ from the default branch's, the problem behind ADR 0028.
- **A draft,** so nobody sees a release without its files, and because GitHub still takes files on a draft in a repository whose releases it keeps immutable.
- **The prerelease mark on the draft,** because the draft is the one request that creates the release, so no release is published without the mark its version calls for. The mark follows the version's prerelease part, with no setting, since GitHub never makes a prerelease the latest release.
- **The latest mark on the request that publishes,** because GitHub can't make a draft the latest release, and makes each release it publishes the latest unless that request says otherwise, so a patch of an older line took the mark ([setdef/Cutter#179](https://github.com/setdef/Cutter/issues/179)). Cutter compares the versions itself, by the rule that moves `stable`. GitHub's `legacy` value lost: GitHub's docs say that it goes by the release's creation date as well as its version, and not which of the two wins. Marking the highest release again after each lower one lost: it is a request that can fail once the release is out, and changes something only where a release from before Cutter compared versions, or a person, moved the mark.
- **After the tag,** so that a tag that GitHub refuses, or a revert that lands while the files upload, leaves no draft behind. A job that stops between the two leaves a tag without a release, which the job run again finishes.
- **`SHA256SUMS` last,** because GitHub may store a file under another name than it was sent, and only its answer to each upload gives the stored name.

## What GitHub allows

GitHub allows the runs of a repository 1,000 requests an hour together, and refuses the rest ([setdef/Cutter#315](https://github.com/setdef/Cutter/issues/315)).

- **A look at what is left before each tag,** in `RequestsLeft`, by the headers of GitHub's last answer, so the look costs no request. Short of what the release and its aftermath take, the job stops before the tag, and the build cop runs it again. GitHub says that the number may differ from one answer to the next, so `SPARE` leaves a margin.
- **A wait only for the short limits on many requests at once,** in `PatientConnection`. A request that GitHub refused did nothing, so it can be made again.
- **Each token's allowance apart,** in its connection's `Wire`, since GitHub counts the App's token by itself.

## A release with no files

A project that people install from its tag builds nothing to publish, and GitHub attaches the tagged tree to every release as its source archives ([setdef/Cutter#62](https://github.com/setdef/Cutter/issues/62)). So the `artifact` input may be empty, and the release then has its notes alone. A second input, such as `files: false`, lost: it would be a second way to say there is nothing to publish. A named artifact with no file in it still stops the run. Reading it as no files lost: for a build that failed to make its files, with an upload step set to `if-no-files-found: ignore`, Cutter would publish a release with no files and no warning.

The download step doesn't run for an empty input. `actions/download-artifact` downloads every artifact of the run when it is given neither a name nor a pattern, and nothing would read what it downloaded.

## One release at a time

Every release job waits in one concurrency group, `cutter-release`, but for those of runs that [release nothing by their event](#which-events-release) and those on the build cop's `bisect/` branches. Without it, two branches' releases could move `stable`, or write to trunk's changelog, at once. `prepare` isn't in the group: a push would then wait for a release before its tests start, and git already refuses the second of two pushes.

GitHub works out a job's group before any of its steps runs, so the group can't depend on [the name of the mainline branch](#the-names-of-the-two-branches), which only the settings file gives. A feature branch's release job therefore may wait for a release that is going on. With `queue: max`, GitHub doesn't cancel it for that, and a waiting job doesn't take a runner. The ways that lost:

- **The repository's default branch in the condition.** From 1.0.0 on, that is the branch for stable releases, so two runs for `main` could release at once.
- **An input or a repository variable that repeats the name.** The key in the file has to be enough, and two places drift.
- **A first job that reads the file.** It costs a runner in every run, and the jobs check is exact only while `release.yml` has one job.

## The names of the two branches

A project names its mainline branch and the branch for its newest stable release with the keys `trunk` and `stable` ([setdef/Cutter#277](https://github.com/setdef/Cutter/issues/277)). In the code, `trunk` and `stable` are roles, and `BranchNames` has the names. A tag has them through its project's `TagForm`, since which branches a tag may be released from is part of what a tag means. The rules for a name are in `BranchName` and `BranchNamesRule`.

**A run goes by the names in its commit's file, and a release branch's run by those on the default branch,** which `RunSettings` decides for every step. A release branch may be cut long after a rename from a tag before it, and its file then has the old name or none. Its run would copy the dated section to a branch the project doesn't have, and could move a `stable` that the project keeps for something else. Reading the names at the branch's commit, as the other settings are read, lost: a person would have to put the keys on each living release branch, and again on each one cut later.

The price is a wait. From 1.0.0 on, the default branch is where the last stable release left it, so after a rename it has the old name until the next one is out, or until a person makes the mainline branch the default.

**A name that GitHub has no branch of stops everything.** `NamedTrunk` asks for the branch, and `MissingTrunk` turns the answer into a hold and an issue. Without the question, a run for a release branch would publish its patch and never get the section onto the mainline branch. A run for a feature branch asks too, since in a project that never gave its name, no run is ever for the branch Cutter looks for.

## Starting the per-push workflow

The build cop judges a push by its one commit only when the per-push workflow has a run of the commit's parent, and after a release that parent is Cutter's commit ([setdef/Cutter#158](https://github.com/setdef/Cutter/issues/158)). So each step that starts the caller's CI workflow starts the per-push workflow beside it, through `PerPushWorkflow`, and the summary has a line of its own for that start. One line for both lost: the CI workflow's line says what a later run does when CI doesn't start, and no later run does that for the per-push workflow.

- **The settings file alone gives the name.** An input of the release workflow lost: the caller would give one name in two workflows, where the two drift.
- **A run of the tip is looked for only where Cutter didn't just push.** A commit pushed with the run's token has no run yet. A tip without a CI run may have a per-push run, as when GitHub canceled its CI run, and a second one would test it again.
- **A refused start leaves an issue for its branch,** with a key apart from the release's, since the release is done. One issue for the repository lost: GitHub refuses every start on a release line cut before the workflow existed, and each start on trunk would close the issue that the line's next run files again.
- **The build cop starting a missing run lost.** It would see that the parent has no run only after the next push, and a dispatch runs a branch's tip, never the parent.

## Moving `stable`

From 1.0.0 on, `stable` follows the highest release. The highest release needn't descend from the one `stable` points at, as after a fix released from `release/1.0`, so Cutter forces the branch, through GitHub's API. It is the one ref update Cutter forces, and [ADR 0027](../decisions/0027-cutter-commits-a-version-number-and-its-dated-changelog-heading-to-the-branch-immediately-and-tags-that-commit-after-test-automation-passes.md) has it move the branch whatever is on it. So a project that keeps such a branch for something else has to give Cutter another name, which the reference warns of.

`StableMove` takes the App's token only by [the rule for every ref](#the-runs-token-first).

## Version files

`prepare` writes the new version number in each version file, declared or found, that the branch's newest commit has. A project that has none is released all the same.

- **A project describes a kind of file Cutter doesn't know with a declaration.** A plug-in that the project ships lost: Every kind of file that one project needs would be code for Cutter to run, where a declaration is data.
- **A declaration gives a line, not a key in JSON or TOML.** Ruby's standard library has no TOML parser, so Cutter would carry one, and writing a parsed document back changes its key order, quoting, and spacing, where a line rewritten in place changes nothing else.
- **A declaration is literal text** around the version, not a regular expression. Cutter would run a caller's expression on the caller's file in its process, and one that backtracks would hold the run; literal text can't backtrack.
- **A section ends at a line indented as the line it starts below,** so below `"": {` in `package-lock.json` the search stops at the next key, and never reaches a dependency's `"version"`.
- **Cutter ships kinds for lockfiles.** Bundler, Cargo, and uv refuse a locked install once the manifest's version moves without the lockfile's line, so Cutter writes those lines too ([setdef/Cutter#106](https://github.com/setdef/Cutter/issues/106)).
- **An entry with `paths` covers only places at a version Cutter moves** ([setdef/Cutter#189](https://github.com/setdef/Cutter/issues/189)), where one with a `path` writes over whichever version its line states. One line is a line somebody pointed at, and every match in a folder of pages isn't: the version is what tells the project's current examples from a page about an old release. Covering every match of a `path` lost, since it changes what the settings 1.0.0 accepts mean.
- **The release before a commit, and the one whose version its files state, may be two,** in a project that upgrades from Cutter 2. Its newest tag may be on a commit beside the branch, and the files on the branch state the version before. `NewChanges#written` gives the second: the newest release that the changelog records, since the commit that records a release leaves its version in the files, or whose commit is in the history. The version of the first counts too, for a page that somebody added since. Going by the files' version alone lost: a project may have no file that states it but the places themselves.
- **A project that lists no file with a `path` states its version in the places alone.** Then a place above the release before is what Cutter wrote, or a person raised, so it stands for the version file such a project lacks. It counts only for an entry of which no place states the release before, so a page that mentions a planned version doesn't hold a release back.
- **An entry beside `packages` is every package's, with `{package}` in it.** Repeating the entry in each package lost: it grows with each. The name has to be whole where it starts or ends a text, since one package's name may end another's, and a pin of `pdf-invoice` holds `invoice: "` too. Leaving that to the person who writes the entry lost: the wrong pin is written in silence, and only once the two packages' versions are the same.
- **A run judges whether such an entry covers anything by the texts alone,** whichever version a place states, since the release before of every other package would cost requests for each. An entry whose places all state old versions therefore passes a run.
- **One limit for the files of all entries, 200.** Each file is a request, of the 1,000 that GitHub allows a repository's runs in an hour. A limit for each entry lost: several entries would pass it together. Past the limit, Cutter writes nothing, since a version written into some of the files is the fault the entries exist to prevent.
- **Each place has one writer:** the project's declaration of the line, then an entry with `paths`, then what Cutter finds, then a lockfile's pins. Two writers of one place would each write a pre-release in a spelling the other can't read, and each release would then write it again.
- **A `Gemfile.lock`'s pins come with its kind** ([setdef/Cutter#189](https://github.com/setdef/Cutter/issues/189)). A gem that another requires at exactly its version is stated once for each such gem, so a list of those lines grows with each pair. Only a line that states a version Cutter moves is a pin of this project's: the version of the release before, or the one the project's files state at the commit. Taking every version between the two releases lost, since a person may have pinned one of them on purpose.
- **A higher version that a person wrote wins.** Cutter never lowers a number, so a person who raises the files to `1.0.0` doesn't have to push the tag before the next run.
- **The tree of a person's 1.0.0 is checked before its release,** so a run for a tag whose tree states another version stops, since GitHub attaches that tree to every release as its source archives.

A project that declares no version files has them found ([setdef/Cutter#106](https://github.com/setdef/Cutter/issues/106)), and what was found is then used as declarations are. `UndeclaredFiles` stands for a settings file with no `version-files`, apart from an empty list, which keeps none, as an empty list of rules turns a kind of fix off in `backports`.

- **A found file counts only when it states the version of the release before the commit,** in that release's tagged tree or at the commit, and is then read at the commit, as a declared file is. Fixtures, examples, and vendored packages state other versions, and a project that stamps its version into each build keeps a placeholder, so Cutter leaves all of them alone without a list of folders to skip. Before a project's first release, nothing is found and nothing is asked.
- **The tagged tree keeps a file a person raised by hand** ([setdef/Cutter#118](https://github.com/setdef/Cutter/issues/118)), so a run compares it with the version it calls for and holds, as for a declared file. Choosing at the commit alone lost: no run found a file raised to `1.0.0`, and a run for trunk released another version from a tree that states `1.0.0`. Choosing in the tagged tree alone lost: a manifest added since the release, and every file of a project whose last tag was made before Cutter wrote its version, which states the version before that, would never be found.
- **A found file gone from the commit, or with no line there, is left out,** where a declared one holds the run. Nobody wrote the declaration a run would tell the person to put right, so a project that moved or rewrote a manifest since its release would be held until it declared its files.
- **The trees endpoint lists the commit's files,** one request for the whole tree. The contents endpoint lost: a request for each folder. A listing GitHub cut short, past 100,000 entries or 7 MB, finds nothing, since it leaves files out with no sign of which.
- **At most 100 manifests are read,** a request each, and a tree with more finds nothing, so a repository of many example projects can't spend the run's requests.
- **A package's manifests are found under its changelog's folder alone,** so no package takes another's. Its lockfile may be above that folder: a Cargo or uv workspace keeps one lockfile at its root, and raising a member's `Cargo.toml` without it makes `cargo build --locked` refuse the tree, which writing a lockfile with its manifest exists to prevent. A gem's lockfile may be in any folder, the root's or that of another gem that requires it, and its `PATH` section gives the folder of each gem it locks, so `GemPlace` reads each `Gemfile.lock` in the tree, up to 100, and takes those that lock the gem from its folder. Taking the nearest one above, as for a workspace, lost: it misses another gem's lockfile, and Bundler refuses that one just the same. The lockfile counts when its line for the manifest's package name, which `WorkspaceManifest` reads with a `VersionLine` for a name, states the release before.
- **Each tree is listed once, and each file read once at each commit.** A file found in both trees is one `VersionFile`, by its path and its line's texts, so Cutter writes it once.

## Backporting fixes

The code calls the branch for one minor version a line, and the work carrying. Cutter cherry-picks each fix released from trunk onto every line the project's backport policy keeps living ([setdef/Cutter#59](https://github.com/setdef/Cutter/issues/59), [setdef/Cutter#87](https://github.com/setdef/Cutter/issues/87)). This departs from common trunk-based practice, where one owner approves each cherry-pick: the policy is the project's standing answer, and the line's CI and the build cop's revert stand in for the approval, after [the Tao of Cutter](../../../CONTRIBUTING.md#the-tao-of-cutter).

- **The line's CI tests a carried fix, and the build cop reverts it on red.** The reverted cherry-pick keeps its `(cherry picked from commit SHA)` line, so the line no longer lacks that fix, with no state. Trial branches lost: each fix would cost two CI runs, and the record of a skip would vanish with the run.
- **A run that releases from a line looks at the line again,** by the commit it released. A person who brings a skipped fix over pushes an entry, so the line's run releases it, and no other run of the line need follow that would close the fix's issue or carry what else the line lacks. Waiting for trunk's next release lost: the issue would stay open for as long as trunk releases nothing.
- **git finds what a line lacks,** fetching trunk's release with `--shallow-exclude` of what the line holds, which gives the exact set whatever merges trunk has. GitHub's API lost on cost: telling a fix needs the changelog at each commit and its parent.
- **A commit is a fix when every entry it adds is under `### Fixed` or `### Security`.** The carry step reads one commit at a time, by the diff alone, and counts an entry that took another's place as reworded, the other way round from [What a release listed](#what-a-release-listed). A fix it misses costs a person one `git cherry-pick -x`, where a wrong carry would release a patch for a change nobody made.
- **Versions below 1.0.0 take no fixes unless the project asks,** with one boolean ([setdef/Cutter#289](https://github.com/setdef/Cutter/issues/289)). A breaking change raises the middle number there, so a young project leaves a version behind with each break, and would get a branch and a patch for each. They then go by the same rules as any other version.
- **A line's branch is cut by the push of its first fix,** from its newest tag, as trunk-based practice cuts a branch only when a release needs one. Making the branch through the API at the tag first lost: the line would run CI on a commit that is released already, and the cut would need a token rule and issues apart from the push's.
- **Cutter pushes with the run's token first,** by [the rule for every ref](#the-runs-token-first). The files count as differing where a carried fix changes one too, whatever the line's tip has. Without an App, a refused push carries nothing, and the line's issue says so.

## Pushing gems to RubyGems.org

A gem's releases go to RubyGems.org through a reusable workflow of their own, `rubygems.yml`, which a caller's job after `release` calls with the `releases` output ([setdef/Cutter#52](https://github.com/setdef/Cutter/issues/52)). RubyGems.org's trusted publisher holds the called workflow's file name, since RubyGems.org matches it to the path in the job token's `job_workflow_ref`, so the file's name is part of every caller's setup on RubyGems.org, and renaming it breaks each one.

- **A workflow of its own, not a step or a job of `release.yml`.** The push needs `id-token: write`, and GitHub refuses a whole run whose called job asks for a permission its caller doesn't grant, so `release.yml` asking for it would stop every caller that doesn't push gems. A second job in `release.yml` would ask the same, and break the jobs check besides.
- **The gems of the release GitHub published, not the run's artifact.** RubyGems.org then serves what the release's page lists, the caller names its artifact once, and a job can push only what a published release holds. Each download is checked against GitHub's digest of the file, and a gem whose name carries another version is refused, since RubyGems.org keeps a version once pushed.
- **The gem for the platform `ruby` goes last, and only after the others** ([setdef/Cutter#308](https://github.com/setdef/Cutter/issues/308)). RubyGems and Bundler take it wherever a version has no gem for the computer, and a project may make it one that stops. The job and `cutter connect` both push a gem's files through `ReleasedGem`, whose `PlatformGemsFirst` gives a file that stays back a problem, so the reason reaches the issue as any other problem does. A file named for another version counts toward its gem's name, since a build that ignores the version leaves that platform without a gem, and `ReleasedGem#without` never leaves it out. Going by RubyGems.org's list for which platforms to wait for lost: nothing says which platforms a version should have.
- **The job asks RubyGems.org what it has before it pushes** ([setdef/Cutter#354](https://github.com/setdef/Cutter/issues/354)), once for each gem's name, before it downloads that gem's files. RubyGems.org [limits pushes](https://github.com/rubygems/rubygems.org/blob/master/config/initializers/rack_attack.rb), and a push of a file it has counts, so a run again of a release that met a limit could spend it on those files. The limits in that file leave out the request that lists a gem's versions. Stopping when the list doesn't come lost: a release would wait for a request that it doesn't need, since RubyGems.org answers 409 to a push of what it has, and Cutter counts that as pushed.
- **A run stops at RubyGems.org's limit** ([setdef/Cutter#355](https://github.com/setdef/Cutter/issues/355)). RubyGems.org counts the pushes of all gems together, so one `PushLimit` serves the whole run, of the job and of `cutter connect`. Waiting for the limit to pass lost, since it would hold a runner. A file that waits is a `WaitingFile` and not a message, so that code can tell it from a file that RubyGems.org refused: an issue gives setup advice for a refusal alone, and the files that wait share one warning.
- **Cutter's Ruby exchanges the token and pushes, with Net::HTTP.** The key then lives in the process alone. `gem push` reads the key from `GEM_HOST_API_KEY` or a credentials file, and RubyGems' `configure-rubygems-credentials` action exports it into the environment of every later step of the job. On GitHub Actions, `gem push` also attests the gem by running `sigstore-cli` through `gem exec`, which downloads it when it isn't installed. Cutter attests nothing.
- **A preview reads the run's artifact,** which the gems of the next release come from. The newest release on GitHub needs no input, and lost: it shows what a run published already, never what a build would.
- **The job never fails for a gem it can't push.** It warns and files the release's issue, since a red job in the release's run sends the build cop after the commit just released. A run of the job again pushes what RubyGems.org lacks. Only [what RubyGems.org's limit holds back](#what-rubygemsorgs-limit-holds-back) brings such a run by itself. Another run of the release workflow would have to ask RubyGems.org, on every run, which versions it has. An issue that GitHub refuses, and a download of Cutter or its Ruby that fails, get a warning, as [When a job fails](#when-a-job-fails) says. The run's page alone then says that the gems wait. A red job would reach more people, and lost to keeping a released commit from being reverted for GitHub's failure.

### What RubyGems.org's limit holds back

A later run pushes what the limit held back without a person ([setdef/Cutter#353](https://github.com/setdef/Cutter/issues/353)). The build cop's schedule is what runs in a project without a push, so `WaitingGems` has the build cop run the release's `rubygems` job again, as it does the [`winget` job](#hearing-what-microsoft-says), with the same `ChannelJobs`, and leaves alone what that section lists.

- **The sign is a step.** The last step of the job runs only when the limit holds files back, and GitHub's list of a run's jobs gives each step's conclusion. Reading the job's log lost: it is a download for each job, and a reworded message would break the build cop. A store of Cutter's lost to [ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md).
- **Giving up is the job's.** It stops leaving the sign once the release is 2 days old, so the build cop stops by itself.
- **One job in a run of the build cop,** the oldest release's. RubyGems.org counts all of an owner's pushes together, so jobs run at once would meet one limit.
- **Requests grow with commits.** The releases of one commit share its run. The list of tags gives each tag's commit, and the list of releases doesn't.
- **A canceled job leaves no sign,** and the release's issue stays for a person. Running every canceled job again lost: a person may have canceled it to keep a gem from going out, and RubyGems.org keeps a version once pushed.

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

- **The project's GitHub App, and no other credential.** GitHub lets a run push to its own repository alone. One App does for all of an owner's repositories, and its token ends after an hour, where a deploy key is one more secret for each repository and works until somebody deletes it. A GitHub App that trusts a workflow would need no stored key. It lost since GitHub offers it to organizations alone, with a policy for each branch, made on its website. A schedule in the tap, with the token of its own runs, lost: it runs late, GitHub turns it off after 60 days without activity, and it can't file an issue in the project.
- **Known by its addresses, not by a setting.** A recipe that installs a project's files has their addresses, so no name can drift from it.
- **Ruby's lexer edits the formula.** Each byte that Cutter doesn't change stays, and Cutter runs none of the formula. `brew bump-formula-pr` lost: it writes one address, where a formula for several systems has more. Prism lost since it is a gem, and [ADR 0018](../decisions/0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md) rules one out.
- **A fault counts only when the recipe there doesn't have it.** Homebrew adds rules, and the runner's Homebrew moves with its image. Requiring a formula with no fault would hold every project's next version for a rule that nobody knew. `brew audit` for every system at once stops at a system that the formula isn't for, so after a fault each system is checked apart, for the formula and for the one there.
- **`brew audit` alone.** It passes a formula that mixes the addresses of two versions, so Cutter moves all of them. `brew install` and `brew test` lost: they run the project's program.
- **The check in a job without the key.** Homebrew reads a formula by running it, as Ruby, so whoever may push to the tap can run code where `brew audit` runs. `Recipes::Checking` checks there, and `Recipes::Job` works out each formula again without running it and pushes only what the check passed, by a digest of the path and the text. If the check handed the formulas over, code in that job could change them. The worst that such code can do is let its own fault through. Scoop's check only reads a manifest, so its job is one.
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

A job that runs again turns the release's run, an old and green one, into a run that goes on. That has effects, read off the code, which the conditions in `Again` and `ChannelJob` avoid:

- **The build cop** counts such a run by its attempt before, but `RunList#pass_before` goes by the newest attempt alone. A branch that turned red meanwhile would get a longer batch, back to the pass before. So nothing runs again while a branch has a step to take or to wait for.
- **The build cop's `watch`** follows a run that the run's token started, as for a change that waited for a release, until 6 hours after GitHub created it. It would hold a runner until the job ends, so no job of such a run runs again sooner. A run that a push started keeps its actor when it runs again, and the watch leaves it alone.
- **A workflow whose runs for a branch share a group** makes a push wait for the job, or cancels it. So nothing runs again while a run of the workflow goes on. A push that comes during the job can still cancel it, and a canceled job counts as one that didn't run.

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
- **Every tag** gives whether anything is new, the taken-tag check, and the next number. Counting what is new since the last stable release would release a beta at every passing run.

A release without a prerelease part gets the first view alone. On a beta's commit, every tag's view finds nothing new, and would keep the release that ends the betas from its version. `ProjectNews` picks the view by the tag, and the news, not the setting, picks the rule that calls for a version. Choosing the rule by the tag's form lost: the form is the project's, the same for every tag.

A tag of a version without a prerelease part that isn't out yet holds back the commits after it, since only that tag's run releases it ([setdef/Cutter#151](https://github.com/setdef/Cutter/issues/151)). A beta's tag never does ([setdef/Cutter#146](https://github.com/setdef/Cutter/issues/146)): no run releases a beta's tag that a person pushed, and its number counts as used.

Cutter releases the major version once the project takes the setting out. A person who had to push its tag would be waited for a second time, where [ADR 0027](../decisions/0027-cutter-commits-a-version-number-and-its-dated-changelog-heading-to-the-branch-immediately-and-tags-that-commit-after-test-automation-passes.md) leaves a person 1.0.0 alone.

A pre-release's number is in the version files, as any version's is, and each kind of file Cutter ships takes the version as its ecosystem's tool writes it. One spelling for every kind lost: Bundler refuses a frozen install when `Gemfile.lock` states `2.0.0-beta.1`, where it writes `2.0.0.pre.beta.1`. A project's own declaration always takes Semantic Versioning's spelling, so Cutter can't keep in step a declared file whose tool spells a pre-release otherwise. A file is read back in its kind's spelling, so everything that compares versions compares one.

Cutter counts no pre-release as a higher release when it moves `stable`, or a patch to an older line would leave `stable` behind. No pre-release starts a release line, yet the first one makes the minor version before it, such as 1.4, a line: the carry step counts the lines below trunk's newest release, and that is the pre-release, whose minor version is 2.0.

## Cutter's own releases

Cutter releases itself from `.github/workflows/ci.yml`, by calling its own `prepare.yml` and `release.yml` as a project does. Those calls are what shows, before a release, that both run on GitHub. setdef's repositories share [20 jobs at once](https://docs.github.com/en/actions/reference/limits), so the workflow spends runner minutes only on what people who use Cutter rely on ([setdef/Cutter#258](https://github.com/setdef/Cutter/issues/258)): the workflows, on the Linux runner they ask for.

- **One kind of runner, and one job after another.** No job starts after a check that failed. A job on Windows for every push lost: it took 12 of a run's 19 minutes to test a system that only one workflow of Cutter's runs on. Whoever changes code that behaves otherwise on Windows or macOS runs the gates there before the push.
- **The gate leaves out what a passing run proved:** a commit whose whole tree is one that passed, as after a revert, and RubyCritic when no file it reads has changed. It asks GitHub for the tree among the 100 newest passing runs.
- **The build cop's `bisect/` branches leave nothing out.** The build cop compares what a job finds at two commits at the same time. A pass taken from an earlier run would have it revert a good commit during an outage.
- **The checks run in turn.** Running RubyCritic beside the others would save up to a minute, and lost: RubyCritic failed in each of three tries beside them on four cores.
- **The archives are made in every run, on Linux.** Fledge builds an app for another platform when nothing in it has to be compiled, and `cutter` has no gems. A change that breaks the archives then shows in its own run.
- **A release tries the app for Linux on x86-64, and none of the others.** They have the same code of Cutter in them, and Fledge tests the Ruby they carry on each of those systems. Emulating the systems on Linux lost: a release would wait on an emulator that the run downloads, to test Fledge's work again.
- **`archives.yml` makes the archives without a release.** An input of `ci.yml` for it lost: the build cop and the search for a passing run would take such a run for one that tested a push.

## Traps

- **An entry under a dated section of which the release listed nothing else.** Cutter takes such a section for history that a person wrote later, so it misses an entry added to a section whose every other entry was reworded.
- **A second job in `release.yml`,** or a caller that calls it from two jobs, breaks the jobs check, which leaves out only the job that asks.
- **A changelog renamed or moved between releases** reads as having no earlier entries, so every entry counts as new.
- **A trunk whose rules require signed commits.** GitHub refuses Cutter's commit there, since git makes it unsigned.
- **A line cut from an old tag.** GitHub refuses the run's token the push that cuts it once a workflow file of the tag is at no branch's tip, and takes every later push, since the line's branch then has them.
- **A line whose newest tag has no release, and whose branch gets a commit with no fix.** What the tag listed counts as new for the notes, so the branch releases it under the next version. That is right for a release that stopped, and wrong for one that a person deleted for a fault. GitHub's answers don't tell the two apart.
- **A fetch answered 403 for a rate limit** reads as a refusal, as in [the build cop](build-cop.md#traps).
- **A RubyGems.org trusted publisher matches any commit of Cutter.** Any workflow of the caller's repository that calls `rubygems.yml` can push, on any branch, and only an environment in the publisher narrows that, which is why `cutter connect` refuses a job without one.
- **Each kind reads a pre-release in its spelling whatever the `breaking` setting.** A project with `auto-release` compares a file that states `2.0.0.pre.beta.1` with the version it calls for, and a version with a leading zero, such as `1.02.0`, holds a run as a version Cutter can't read, as it does for every project.
- **Microsoft's labels.** `Review` has the names of those that Cutter acts on. Microsoft may add or rename one, and Cutter then says nothing of it, unless its bot also asks for the author's feedback.
- **A line cut from a tag that an earlier Cutter made.** Its workflows are the tag's own, so they pin that Cutter, and the line is released by that one's rules. Cutter can't change the pin, since it is in a workflow file.
- **A tag that Cutter 2 put on a commit beside the branch.** `version_base`, in `BuildCop::Commit` and `GitHub::Comparison`, reads such a commit as standing where its parent does, so the project's next version counts on from it. Projects that upgrade from 2.11 or 2.12 may have one as their newest tag.
- **A download that merges the artifacts of a run** with the pattern `*` takes `cutter-prepared` in too, and Cutter then publishes its note.
- **An artifact whose name doesn't match itself as a glob,** such as `npm[x]` or `#wheels`. The second step of [a download that fails](#a-download-that-fails-partway) brings nothing for it, so a failed download that left no file reads as an artifact that the run didn't upload. Escaping the name lost: it takes a step and a script in both jobs, for names that hardly anybody gives an artifact.
- **A push between the last look at the branch and the tag.** They are separate requests, so Cutter doesn't see a revert that lands in the moment between them.
- **What the tests can't show.** The stand-in for GitHub's API answers what each test tells it to, so these rest on GitHub alone. For the release: that a job that waits in the group of releases isn't canceled; that the note reaches the release job when only that job runs again; and a tag, a move of `stable`, or a push with the App's token, with the workflows GitHub then starts. For the jobs after it: each registry's answer to a token exchange and to a publish; that GitHub's runner lets a job write among Homebrew's folders; that a job of a called workflow with `cache-mode: none` starts; a push to a tap or a bucket with the App's token; the fork, the branch, and the request that the WinGet account's token makes; and the labels that Microsoft's bot puts on and takes off.

## What it doesn't do

- It doesn't release 1.0.0, or any tag but that one that a person pushes.
- It doesn't retry a request, but for GitHub's short limits. Running the job again starts over from the first question.
