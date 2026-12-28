# The build cop's design

This page is for the people who change Cutter's build cop. It rests on [ADR 0018](../decisions/0018-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md) (Cutter's Ruby, with the standard library alone), [ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md) (no state between runs), and [ADR 0022](../decisions/0022-the-build-cop-uses-a-github-apps-token-only-once-github-has-refused-the-runs-token.md) (a GitHub App's token only once GitHub has refused the run's).

## Deciding apart from acting

The deciding code in `lib/cutter/build_cop/` reaches GitHub only through two ports, `BuildCop::_GitHub` for a run and `BuildCop::_Watching` for the watch, and git only through a clone. Each port is the set of questions the build cop asks, not GitHub's REST API, so every case of the reference is decided in memory against a fake, and only the adapters read JSON and statuses. The adapters share `GitHub::Repository` with the release workflow's client, so the build cop's questions stay out of the release's.

A branch's next step is a value that the deciding code returns, and `Live` then takes it. So a test reads a decision without a fake that acts, and what the build cop says is about the step that it takes.

The step comes from a chain of objects, each deciding one part: which run counts, whether its failure stands or needs a rerun, which commits are suspects, and what to do with the culprit. Each part's tests set up only what it reads, and later work fits as a new part, as bisecting and the GitHub App did. One object with a lazy list of checks, as the release workflow uses, lost: each part answers with a different step, not a pass or a stop. The facts about a commit come from GitHub's API, not from `git` in the clone, so the deciding code's tests don't need a repository; the clone does only what needs git, the revert and [telling a revert](#telling-a-revert).

## Stateless

Every run decides from GitHub's answers alone ([ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)). So for each step that spans runs, the build cop leaves a sign in those answers that the next run reads:

- A run's attempts show whether its failed jobs ran again, and whether a rerun is still going.
- The CI runs on `bisect/` branches show which commits a bisection tried, and how each did. GitHub keeps a run's `head_branch` after the branch is deleted, so the trials' runs outlast their branches.
- The jobs of those runs, and of the branch's, show when each started and ended, so a later run can tell in what order two commits passed and failed, and how long a failure has lasted. Those of a canceled attempt show it too.
- A commit on the branch that git finds undoes the culprit, with the line `This reverts commit SHA.`, shows that the branch is put right while CI on it runs.

The runs it reads are those of [the events that release](release.md#which-events-release).

A new step that spans runs needs such a sign. Cutter's issues are never one: a run reads them only to update or close them.

## Reruns and runs with no verdict

The build cop blames a commit for a job only once that job has failed twice, so it never reverts a good commit for a flaky one. Going by the run's attempts lost ([setdef/Cutter#266](https://github.com/setdef/Cutter/issues/266)): a job that first runs in a rerun, once the job it needs has passed, has failed once in a run that failed twice. An attempt that didn't run a job again lists it with its old times, so two failures of a job are two starts. With no state, the build cop can't tell its rerun from a person's, so it waits for either. GitHub cancels a rerun that waits in a caller's concurrency group when a newer push queues behind it, and the rerun never runs, which leaves the run's latest attempt with no verdict; the build cop then asks GitHub for the attempts before it, one request each, and only for such a run.

For two kinds of red run, the build cop doesn't blame a commit through a rerun. A job that no hosted runner took ran none of the commit's code, and neither did [a release job that GitHub failed](release.md#when-a-job-fails), so a run whose every red job is one of these is rerun until the run is 24 hours old, or has had GitHub's limit of reruns, and then reported ([setdef/Cutter#156](https://github.com/setdef/Cutter/issues/156)). A count of attempts lost there: attempts are spaced by how long GitHub takes to give up on a job, so a count says little about how long GitHub had to find a runner. The age comes from the run's `created_at`, which a rerun keeps, so no state is needed. A run that GitHub couldn't start has no jobs, and GitHub refuses to rerun it, so it is judged by its commits at once ([setdef/Cutter#103](https://github.com/setdef/Cutter/issues/103)): a commit that breaks a workflow file leaves CI unable to start, which is as red as a failing test, and no later run with jobs comes until someone reverts it.

A job that was canceled is a third way for a job to be red, and the adapter tells it from a failure by its conclusion alone ([setdef/Cutter#171](https://github.com/setdef/Cutter/issues/171)). A rerun in which it was canceled again shows as little as a rerun that was canceled, so both share one limit of attempts. In a trial that another job failed, the canceled job counts as one that the commit never got to, so the looks at a lasting failure go on ([setdef/Cutter#265](https://github.com/setdef/Cutter/issues/265)): in a matrix that an outage fails, GitHub cancels a different job in each look. The ways that lost:

- **The annotation that says why GitHub canceled the job.** It would tell a job past its `timeout-minutes`, which the commit may have made hang, from one that a failing sibling took down. The endpoint is part of GitHub's checks, which callers don't grant the build cop's token, and the annotation's wording is in none of GitHub's docs.
- **Reporting at the first canceled job.** A rerun often settles it, since the sibling's failure may be flaky, or come after the job ends.
- **Judging a neighbor of the commit instead.** A matrix that cancels a job at one commit does it at the next too, so it lost as it did for [a job that didn't run](#bisecting).

## Bisecting

Each run of the build cop takes one step of a bisection, and learns the earlier steps from the CI runs on `bisect/` branches. A run that waited for each trial and searched to the end lost: it would hold the repository's one build cop concurrency group for as long as several CI runs, and nothing would wake it, since GitHub doesn't send a `workflow_run` event when a CI run started with the run's token ends.

- **The branches are made through GitHub's API for references,** one request each. Pushing them from the clone lost: it needs the commit fetched first, and GitHub refuses the run's token the same commits either way.
- **A trial fails only on the jobs that failed on the branch, by name.** Judging a trial by its run's conclusion lost: a job that fails at an older commit for another reason would make the build cop blame the wrong commit.
- **A trial's red run is rerun by the same rule as the branch's,** so the build cop never blames a commit for a flaky job on a trial. A new run of the whole workflow lost: it would drop the jobs that passed, and the build cop would judge it as a first attempt again. The last suspect's trial needs no rerun once the commit before it has passed: the branch's run failed twice at the same commit.
- **The trials' branches are deleted once the bisection finds its commit.** Deleting each trial's branch once its CI run ends lost: a branch left while the bisection goes on shows a person reading the repository what the build cop is doing. A trial loses its branch sooner only when the build cop stops it, because each failed job has passed there while others still run.
- **The first suspect's parent is tried too,** since it last passed on the branch, perhaps long ago.
- **The last suspect is tried too, once every other passes** ([setdef/Cutter#169](https://github.com/setdef/Cutter/issues/169)). The build cop blames a commit only for a failure it saw again where it tried the commit, and until then only the branch's run has shown this one to fail. A failure from outside the code, or of a job that does its work on trunk alone, would otherwise be blamed on it. Trying it before the others lost: every bisection would cost a CI run and a step more, and this way only one that ends at the last suspect does. For a run that never started it isn't tried, since GitHub answers 422 to a dispatch of a workflow it can't parse ([cli/cli#12610](https://github.com/cli/cli/issues/12610)), and the build cop would take that for a fault of the caller's setup.
- **A job that didn't run in a trial is no pass.** A trial passes a commit only when each job that failed on the branch ran there and passed. Trying a neighbor of a commit whose trial skipped the job, as `git bisect skip` does, lost: a job that never runs on a `bisect/` branch would cost a CI run for every suspect, and end in the same report. A job that the workflow at the commit lacks counts as a pass only when the branch's run before the batch lacked it too, so that a commit of the batch added it. Counting any missing job as passed lost: a job that runs on trunk alone, by its event, is as absent on a `bisect/` branch.

## Jobs the last passing run skipped

GitHub reports a skipped job as a success, so a run's conclusion doesn't say which jobs passed in it. The build cop therefore judges each failed job from the run in which that job last passed ([setdef/Cutter#222](https://github.com/setdef/Cutter/issues/222)). `FailedJobs` groups the failed jobs by that run, and hands each group a `Failure` narrowed to its jobs, so every later part judges and names those jobs alone.

- **The last passing run is asked first,** though a red run after it may show a job's pass more recently. A project that never skips a job then gets the same batch as by the run's conclusion, at the cost of one request.
- **A group's step gives way to the next group's when it leaves the branch to a person.** One step for all the failed jobs lost: with an advisory out, the audit job's report would keep a commit that broke a skipped job on the branch.
- **Trying only the newest commit's parent lost.** It shows that the newest commit isn't to blame, and nothing of which commit is.
- **Taking a run that skipped any job for no pass lost.** Where some job is skipped in most runs, the batch of every other job would grow to days of commits.
- **A per-push run with such a job is bisected,** with the per-push workflow. Leaving it to the CI workflow, as for commits pushed together, lost: that workflow may not have the job, and then nobody would hear of it.
- **Each job is judged alone only once judging them together leaves the branch to a person** ([setdef/Cutter#264](https://github.com/setdef/Cutter/issues/264)). A bisection by several jobs follows the first that fails, which for a failure from outside is the first commit, and never comes to the commit that broke another. Judging each job alone from the start lost: two jobs that one commit broke would cost a bisection each. `JobsApart` goes by the newest run in which the job passed, red or not, since the last run that passed as a whole may be days old while an advisory lasts.
- **A run that lacks the job counts like one in which it passed,** since a commit after it added the job. Reporting such a job lost: a commit that adds a failing job, or renames one, would leave trunk red until a person acts. Reading the workflow files of two commits to see which added the job lost too: a matrix may come from a script's output or a file of any name.
- **`Listing` tells a missing job from a skipped one** by the skipped jobs' names. GitHub lists a skipped matrix as one job, under the job's name or with its expressions unfilled, as in [a run of astral-sh/ruff](https://github.com/astral-sh/ruff/actions/runs/51368435536), and a skipped call under the call's name. A name whose expression comes first covers every job, and then the build cop reports the run.
- **The search ends after 50 runs.** Each run costs a request, in every run of the build cop while the branch is red, and GitHub allows a repository's runs 1,000 an hour. A project with a run every 10 minutes has over 400 in three days.

When the branch turns green in the middle of such a bisection, `Leftovers` finds the same runs again, so it also ends the tries of commits from before the last passing run.

## The commit before

A rerun tells a flaky job from a broken one, and says nothing of a failure that began outside the repository, so the build cop blames a commit only for a job that failed there, then passed at the commit before it, and then failed at the commit again ([setdef/Cutter#235](https://github.com/setdef/Cutter/issues/235)). One object, `Retrial`, holds that judgment for a run of one commit, for a per-push run, and for the commit a bisection ends at. What differs between them, such as what to do when nothing can try the commit before, is in the finding each hands it.

- **An order of jobs, by when they started,** not of runs: a try runs the whole workflow and a rerun only the failed jobs, so two runs that started together may reach the failed job at different times. The failure on each side of the pass is what rules out a failure from outside that began or ended in between. It also carries a branch through the end of an outage: a commit that failed only during it passes when it runs once more.
- **Counting only jobs that ran at once lost.** Of two jobs that overlap by a minute, one may meet an outage before that minute and the other miss it after. And a project with one runner, or a job shorter than the wait for a runner, may never get an overlap, which would leave its broken commits to a person.
- **Both are started together,** the commit before first, once the commit has failed twice. Starting the commit before beside the first rerun lost: each flaky job would cost a run of the whole workflow, on runners that other work waits for. Waiting for its job to end before the commit runs again would tell the end of an outage for certain. It lost: every revert of a commit that did break the branch would come later by a run of the job. The price is an outage that ends while both run.
- **Once the commit before has passed since the commit failed, only the commit runs again,** and that run starts after the pass, so one is enough, and no limit on such rounds is needed. A build cop that ran both again each time could go round forever. The limits left are for reruns that GitHub cancels.
- **When its pass came before the commit failed, one job runs again at the commit before.** GitHub reruns a job that passed, with the jobs that need it and without those before it, which spares the build. The build cop picks the job that started first, since a job that needs another that failed, such as a gate with `if: always()`, would pass on the other's old result.
- **A failed run that lacks the job blocks it.** GitHub's answer doesn't say which jobs a job needs, so a try that failed at another job is taken for one that couldn't get as far. Reading the needs from the workflow's file lost: it takes a YAML reader for matrices, expressions, and called workflows, to save a project whose failed job never runs on a `bisect/` branch the wait until the other job passes there.
- **A try from before the branch went red counts for nothing,** and neither do its canceled runs. The build cop starts another, whose age the limits of a lasting failure go by.
- **One job that passes before is enough.** With an advisory out, the audit job fails at both commits while a test that the commit broke fails at one. Asking every failed job to pass before would leave that commit on the branch.
- **A look runs one commit,** the one before. While it fails, whatever the commit does shows nothing. Looks at doubling intervals work without state, since the job's end and the run's `created_at` give the next one. The end of a canceled attempt's job counts, or an outage that hangs the job would get a look in every run. GitHub refuses to rerun a run that never started, so each look at one is another run, and the time counts from the first. A look at each scheduled run lost, at 48 runs a day for an advisory that lasts.
- **Running the job again in the commit before's old run on the branch,** through GitHub's endpoint for one job, would do without a `bisect/` branch, and would try jobs that run on the branch alone. It lost: a failure would turn that run red and take away the branch's last pass, and GitHub runs the job's dependents again too, which may publish something.
- **A refused try reverts as before.** GitHub would refuse the next run too, so the step that asks for the try has the revert to fall back to. A try whose every job GitHub skipped, which ends `skipped`, reverts the same way. When GitHub refused the App's token, the step returns that as its problem too, so a person hears of it. Leaving the commit there until a person puts the App right lost: a caller who gives no App gets the revert, and the branch would stay red longer for giving one.
- **A stopped run still counts.** Once the build cop has its answer, it cancels the try, and reads the jobs of a canceled attempt in the next run: GitHub keeps the conclusion and the times of a job that ended before. Stopping the try only after a revert lands lost: a commit the build cop never reverts would keep its try running to the end.
- **A try stops once each failed job has ended there,** passed or failed, since the rest of the run takes runners and shows nothing. GitHub refuses to rerun a job of a run that goes on, and lets one job of a canceled run run again by its ID. Running the failed jobs again there lost: GitHub would run the canceled ones too. The run stays `cancelled` however the job goes, so `Answer` judges by the job. In a bisection, a trial that failed runs to its end: once it were stopped, the watch would have nothing to wait for, and each failing trial would cost a wait for the schedule.
- **A run that never started** skips the try, since there is no job to compare and GitHub refuses to rerun it.

## A per-push workflow

A caller may name a workflow that runs once for each push, so a red run there shows its commit ([setdef/Cutter#37](https://github.com/setdef/Cutter/issues/37)). Its step comes first, and when that step acts on GitHub it is the branch's only step in the run. The build cop can blame one commit for both workflows' red runs, and two reverts of it in one run would make the second push lose the race and fail the run. A step that pushes, reruns, or starts nothing can't lose that race, so the CI workflow's step follows a per-push `Clear` or `Report` in the same run.

## Reverting beside later lines

git reports a conflict when two changes touch, even when neither changed the other's lines, so in a changelog that gets an entry per commit, git can revert only the last commit ([setdef/Cutter#154](https://github.com/setdef/Cutter/issues/154)). For a file that conflicts, the build cop asks git for two diffs with no context, one of what the commit changed and one of what later commits changed since. Together they show where each of the commit's lines stands on the branch and whether a later commit touched it, and the lines come out by those places.

`Reversal` makes that tree both for the revert the build cop pushes and for [telling a revert](#telling-a-revert), so a later run knows the revert by making it again. No sign beyond the line `This reverts commit SHA.` is needed. A trailer that says how the revert was made lost: anyone can write one, and it says nothing about what the commit undid.

The ways to make the revert that lost:

- **`git revert` with `-X ours` or `-X theirs`, or a `union` merge.** `-X theirs` drops the later commit's lines, and the other two keep the reverted commit's.
- **`git apply --reverse --unidiff-zero`.** With no context, git looks for the lines by their text near a line number, so it can take out the same text that another commit wrote elsewhere in the file.
- **`git blame`,** to find the lines the commit wrote. It needs every commit since, and the clone fetches only the branch's tip and the commit with its parent.
- **A merge driver of Cutter's.** git would call it for every file both sides changed, and not only those that conflict, and through a shell.
- **`CommonLines`,** which compares entries for the release workflow, in place of git's diff. Its table grows with the product of the two files' lengths.
- **Reading the changelog as a changelog.** It would leave the same conflict in every other file that commits add lines to, such as a list of pins.

A line that a later commit added among the reverted commit's lines is a conflict, though the lines around it could come out: it may be the body of a method or the entry under a heading that the revert would take away. The build cop sees that only by position, so a heading added at the end of a file goes, and a later entry under it stays.

## Telling a revert

A commit counts as a revert of a suspect only when its message has the line `This reverts commit SHA.` with the suspect's SHA and `git merge-tree` finds that its tree is what the build cop's revert of the suspect makes there ([setdef/Cutter#47](https://github.com/setdef/Cutter/issues/47)). git judges what git made, so a revert of a binary file or of a commit with thousands of files counts, and a commit that only mentions the SHA, or undoes part of the change, doesn't.

- **GitHub's patches lost:** GitHub leaves out the patch of a diff with binary data, lists at most 3,000 files of a commit, and Ruby's standard library can't read a unified diff.
- **`git patch-id` lost:** a patch ID covers the lines around each change, so a revert made after a nearby change gets another ID.

The judgment errs one way. A revert it misses makes the build cop try the culprit's revert again, which git finds empty or conflicting, so the run stops or reports until CI on the real revert ends. A false match would make the build cop leave a red branch alone. The judgment runs in a separate clone, so it can't check out over a revert committed but not yet pushed.

## Cutter's commit first

A run that tests a release has Cutter's commit on top of everybody else's ([ADR 0027](../decisions/0027-cutter-commits-a-version-number-and-its-dated-changelog-heading-to-the-branch-immediately-and-tags-that-commit-after-test-automation-passes.md)). The build cop takes it back before it reverts any commit that the version has, for two reasons: its changes to the changelog would make the revert of another commit conflict, or leave its heading with nothing below, and a suspect judged with the version number in the tree could be blamed for what the number broke.

`OwnCommit` also takes it back once the run that made it can't release it any more ([setdef/Cutter#329](https://github.com/setdef/Cutter/issues/329)). `UntaggedVersion` decides that, and `KeptVersion` decides about a commit that has to stay. No version starts while one is neither out nor taken back, so a commit left behind would stop the project's releases for good. The build cop looks for one on each branch before it looks at the branch's newest run, since a push that came meanwhile may have made the branch green or red by itself.

- **The address of the run in the commit's message finds the run,** and the tag shows whether the version is out. Judging by the branch's newest run lost: it says nothing of a commit that an earlier run made.
- **A run that goes on may still release it,** and so may one whose failed jobs run again. The build cop runs them again by [the rule for every run](#reruns-and-runs-with-no-verdict), though a newer run has ended. Taking the commit back at the first failure lost: a flaky test would cost each version that somebody pushes after.
- **A commit at fault that the version has ends the wait.** `Culprit` asks `OwnCommit` before it makes any revert, for the per-push workflow too, which finds such a commit while the version is still being tested ([setdef/Cutter#330](https://github.com/setdef/Cutter/issues/330)). A commit that came after Cutter's is reverted right away.
- **A commit whose tag is there stays.** People may have the version already. In a repository of several packages, one tag is enough, and a person hears of the packages without one. The branch's other steps go on beside that, since only a person ends such a wait.
- **A commit that no run of this repository made is left to a person.** A fork has the commits of the repository that it comes from, and may lack its tags.
- **The revert goes through [the same `Reversal`](#reverting-beside-later-lines) as any other,** since an entry that somebody added meanwhile stands beside the lines that go, and one that somebody reverted is gone from among them.
- **A green run right after the revert reports the version number,** in `NumberAtFault`. The sign needs no state: the newest commit takes Cutter's back, and in the run before, which made it, a job failed twice. The commit below it isn't to blame, since its tests pass. A version that ended another way says nothing of its number.
- **`prepare` taking it back lost.** It runs only when somebody pushes.

`CutterCommit` defines the title of each commit that Cutter writes, those of earlier Cutters included, since a project's branch still has them. `BuildCop::Commit#refusal` asks it which ones the build cop leaves alone.

## Watching the runs it started

GitHub doesn't send a `workflow_run` event when a run that the run's token started with `workflow_dispatch` ends, and GitHub runs scheduled workflows late or not at all under load ([setdef/Cutter#48](https://github.com/setdef/Cutter/issues/48)). So a second job waits for the runs the build cop started and then starts the caller's build cop workflow again. It is a separate job, in a separate group, where GitHub cancels the older watch, so a watch never holds the build cop's group. It picks the runs to watch by their `actor`, `github-actions[bot]`: GitHub keeps the pusher as the actor of a push's run that the build cop reran, and GitHub does send `workflow_run` when that rerun ends. A token that isn't the run's, such as the App's, would make GitHub send the event, and lost to ADR 0022: GitHub doesn't refuse the run's token a dispatch.

The watch asks again after a failure that a later answer may not repeat, and doesn't leave it to the schedule as the `build-cop` job does, since the watch exists for when the schedule is late ([setdef/Cutter#152](https://github.com/setdef/Cutter/issues/152)). A dispatch made again may start a second build cop run, which does no harm with no state.

## Hearing from Microsoft

A run asks what Microsoft says of the project's releases on WinGet, too ([setdef/Cutter#284](https://github.com/setdef/Cutter/issues/284)), since the build cop's schedule is the one thing in a project that runs without a push. `Command#run` yields the branches' turns once the steps are taken, and `exe/build-cop` hands them to `WinGetHearing`, so none of WinGet's code is among the build cop's. [The release workflow's design](release.md#hearing-what-microsoft-says) says why it works this way, and what it leaves alone while a branch is red. A request to GitHub that fails there warns, and changes nothing about the branches.

## Failing, or filing an issue

A run exists to carry on without a person, so it files an issue and succeeds only where a person has to act ([setdef/Cutter#57](https://github.com/setdef/Cutter/issues/57), [setdef/Cutter#60](https://github.com/setdef/Cutter/issues/60)). Every other problem is decided again by the next run from GitHub's answers. Each problem is an object of one of two classes and acts on itself, so the code that takes the steps never tests a problem's class:

- **A `Later`** is a cause the next run may not meet: a lost race, a 5xx, a timeout, a failed `git fetch`. The run warns and succeeds without retrying.
- **A `Refused`** is a cause every run meets until a person changes the caller's setup: GitHub refusing the App's installation, a workflow name, a start, a rerun, or a `bisect/` branch with a 4xx; git's fetch or push refused with 401, 403, or 404. Without that judgment, a run whose token may not push would leave the revert unpushed under green runs, with a warning nobody opens.

The adapters ask for `GitHub::Rejected` only on the requests whose refusal comes from the caller's setup. Any other 4xx can come from something that changed after the build cop read it, such as a run deleted after the list, and stays a `Later`; so does a 4xx to the read of the settings file. 408, 429, and a 403 that GitHub marks as a rate limit are never a refusal, since they clear with time.

A branch has one issue while it stays red for a person, whatever the reason, and every refusal of the caller's setup shares the one key `build-cop setup`, since a person puts all of them right in the calling workflow ([the design of Cutter's issues](issues.md)). Only the `build-cop` job files for a settings file that it can't use; the watch reads the same file later and would file a second issue for one cause.

## The GitHub App

The build cop asks GitHub with the run's token first, and mints the App's token the first time GitHub refuses one of two steps: the push of a revert that changes or may change a workflow file, and a `bisect/` branch at a commit before one that does ([setdef/Cutter#243](https://github.com/setdef/Cutter/issues/243)). Why it asks instead of working out GitHub's answer is in [the release workflow's design](release.md#the-runs-token-first). What tells a refusal for the workflow files from one for the caller's setup is the list of files the commits change, which the build cop read already, where the release workflow compares two trees. The token covers the repository alone, with Contents and Workflows write. Every other request uses the run's token. The reasons are in [ADR 0022](../decisions/0022-the-build-cop-uses-a-github-apps-token-only-once-github-has-refused-the-runs-token.md); the release workflow uses the same App and the same code.

The step is decided before GitHub answers, so a refusal changes the step while it is taken. The step then gives another in its place, an `Instead`, and the `Turn` of the branch takes that one: the same step with the App's token, or a report. The report leaves the branch to the CI workflow's red run too, as a report of a per-push run does. The ways that lost:

- **Asking GitHub while deciding.** Every part that decides would then change something.
- **The report as a problem of the revert, like a refusal by a branch rule.** The `action` output would say that the build cop reverted a commit it only reported, and a per-push revert that GitHub refuses in every run would keep the CI workflow's red run waiting for good.

A commit may change a workflow file when GitHub's list of its files is at GitHub's limit ([setdef/Cutter#111](https://github.com/setdef/Cutter/issues/111)). Few such commits hide one: every list checked was sorted by path, which GitHub's docs don't promise, so a workflow file is missing only after 3,000 paths that sort before it, or when the commit renamed it to a path that sorts later.

`Step#mask` writes `::add-mask::TOKEN` to standard output as soon as `GitHub::AppToken` mints the token. That is the one place Cutter writes a secret, and it doesn't break CONTRIBUTING.md's rule never to print one: GitHub's runner never echoes that command into the job's log, and shows the value as `***` from then on. Don't remove the mask as a breach of the rule.

The key arrives on standard input after the token, as the token does. A caller may keep it in the environment whose name the `app-environment` input holds, which only the `build-cop` job enters, with `deployment: false` so GitHub doesn't record a deployment. A job's environment can't depend on what its steps find, so the environment's protection rules apply to every run of the job.

## The branches it guards

The build cop guards the mainline branch, by [the name in the settings file](release.md#the-names-of-the-two-branches), and each release branch. The settings have no list of branches, since a branch that Cutter releases from and that nobody guards would keep a version that failed its tests.

A package's release branches, such as `invoice/release/1.0`, are guarded by the prefixes in the settings file. A pattern for a `release/*` in any folder lost: the build cop would revert commits on a person's branch such as `sam/release/1.0`, which Cutter doesn't release from, and it would miss a package whose prefix is no folder, such as `receipt-`.

Before it guards the mainline branch, the build cop asks whether GitHub has it, and stops as for a settings file it can't use when it doesn't. GitHub goes on listing the red runs of a branch after a rename, and a revert of one would push the old branch back into being.

A release branch that somebody deleted has runs in GitHub's list too, and gets no step ([setdef/Cutter#341](https://github.com/setdef/Cutter/issues/341)). So once a release branch has runs, the build cop asks GitHub which ones are there, in one request for each prefix with such a branch. Taking a 404 to a later question for a deleted branch lost, since a commit or a run that is gone gives one too.

## The facts it rests on

Facts about GitHub that more than one part of the build cop depends on. The probes and their runs are in the issues linked.

- GitHub doesn't start a workflow for an event the run's token causes, except `workflow_dispatch` and `repository_dispatch`, and starts the workflows that run on a push for a push made with an App's installation token ([GITHUB_TOKEN](https://docs.github.com/en/actions/concepts/security/github_token), [Triggering a workflow](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/trigger-a-workflow)). So the build cop starts the caller's workflows after a push with the run's token, and none after one with the App's.
- GitHub doesn't send a `workflow_run` event when a CI run that the run's token started with `workflow_dispatch` ends. It sends one when a rerun of a push's run ends, and keeps the pusher as that run's `actor` ([setdef/Cutter#48](https://github.com/setdef/Cutter/issues/48)).
- `workflow_dispatch` takes a branch or a tag, not a commit, and the run tests the branch's tip at the time. So each trial gets a branch.
- In a public repository, GitHub refuses the run's token a push or a reference at a commit with a workflow file, by path and content, that is at the tip of no branch, and takes every other. A file that the commit lacks doesn't count, and neither does a tag's commit ([setdef/Cutter#8](https://github.com/setdef/Cutter/issues/8), [setdef/Cutter#15](https://github.com/setdef/Cutter/issues/15), [setdef/Cutter#243](https://github.com/setdef/Cutter/issues/243)).
- GitHub's endpoint for one attempt of a run gives that attempt's conclusion and jobs, those that a rerun of the failed jobs carried over among them, with the times at which each ran in the attempt it ran in ([a run of setdef/Cutter](https://github.com/setdef/Cutter/actions/runs/51821390973)), and its list of runs keeps a run's `head_branch` after the branch is deleted ([ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)).
- GitHub's endpoint that reruns one job takes a job that passed, with the run's token, and after the run's branch is deleted, and runs the jobs that need it too ([a probe's requests](https://github.com/setdef/cutter-probe/actions/runs/51989882707), [the run it reran](https://github.com/setdef/cutter-probe/actions/runs/51989896146)). It takes a job that failed too, of a run that was canceled, answers 403 while the run goes on, and the run ends `cancelled` however the job goes ([a probe's requests](https://github.com/setdef/cutter-probe/actions/runs/52000040517)). Every job gets another ID in each attempt, one that didn't run again included, which keeps its times. After a cancel, a job that had passed keeps its conclusion and its times. A run whose only job ran past its `timeout-minutes` ends `cancelled`, as the job does.
- GitHub's matrix fail-fast ends a sibling that was running with the conclusion `cancelled`, its steps, and its runner's name, as in [a run of encode/httpx](https://github.com/encode/httpx/actions/runs/50755603383). A job past its `timeout-minutes` ends the same way, as in [a run of python/cpython](https://github.com/python/cpython/actions/runs/51248116834), while a step past its own limit fails ([StepsRunner.cs](https://github.com/actions/runner/blob/main/src/Runner.Worker/StepsRunner.cs)).
- GitHub cancels a run waiting in a concurrency group when a newer one is queued, unless the group has `queue: max`.
- GitHub runs a `schedule` or `workflow_run` workflow from the newest commit on the default branch, so the build cop reads its settings file there, and delays or drops scheduled runs under load.
- GitHub answers a rate limit with 403 or 429, and marks a primary limit with `x-ratelimit-remaining` of 0 but a secondary one only at times ([Rate limits for the REST API](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api)). A 403 with neither header can't be told from a refusal without reading the body, whose wording GitHub doesn't document.

## Traps

- **A name from the calling repository is the caller's text.** Wrap each name a summary line holds in `Verbatim`, so a branch or job name can't add Markdown.
- **A fetch answered 403 for a rate limit.** git passes on the status and none of GitHub's headers, so the build cop reads such a fetch as a refusal until a later fetch gets past.
- **A refused `bisect/` branch with no workflow change after its commit.** The branch's tip has the commit's workflow files, so GitHub has no such reason to refuse it, on a `release/X.Y` either. The build cop takes the refusal for one of the caller's setup, and files the `build-cop setup` issue.
- **A per-push workflow whose pushes share a group.** GitHub replaces the waiting run with a newer push's, the next run tests several commits, and the build cop leaves its red runs to the CI workflow.
- **A `bisect/` branch that two judgments share.** The CI workflow and the per-push workflow try a commit on the same branch, and so do two guarded branches with a commit in common. Of the two workflows, the first to be done with the commit deletes the branch and stops only its workflow's runs there. The other creates the branch again when it needs it, in the same run too, so all of a run's steps share one `TrialBranches`, which each step tells what it created, deleted, or stopped. Of two guarded branches, one whose step leaves it to a later run claims the tries its red run asked for, and no step for the other ends them. The claims are complete once every branch is decided, before any step is taken.
- **A green run that skipped the job.** When a newer run passes without running the job that a red run failed, the branch counts as green, and a bisection for the job stops until the job fails again.
- **A push between a revert and the run it starts.** The started run tests the branch's tip, so no per-push run tests the revert alone.
- **A matrix job canceled before it got a runner.** Its conclusion, empty steps, and missing runner's name are those of a job no runner took, so in a trial it gets the longer limit of reruns.
- **A trial's job names.** A trial is judged by the names of the jobs that failed on the branch, so when a person renamed a CI workflow's jobs within the batch, the trials of the commits before lack the new name, and the build cop blames the commit that renamed it, even for a failure that an earlier commit brought in.
- **A run created a moment before the watch lists.** GitHub may not list it yet; the next run of the build cop picks it up.
- **Runs that other workflows started with their run's token** have the same `actor`, so the watch watches them too.
- **A `bisect/` branch made with the App's token.** GitHub starts every caller workflow that runs on a push to any branch for it.
- **The last step of the release job.** The build cop knows a job that GitHub failed by that step's name, which `JobEnding` has too. A test compares the two, so change them together.
- **What the tests can't show.** The stand-in for GitHub's API answers what each test tells it to. Runs on GitHub have shown the build cop run failed jobs again on trunk, and bisect and revert there with each token. These rest on GitHub alone:
  - **The build cop on a release branch.** No run has shown it put a red `release/X.Y` right ([setdef/Cutter#13](https://github.com/setdef/Cutter/issues/13)). Runs have shown `workflow_dispatch` start CI on such a branch, and GitHub accept the run's token's push to one whose workflow files differ from the default branch's, of a commit that changes none of them (setdef/Cutter#243).
  - **The turn from the run's token to the App's,** and a revert or a `bisect/` branch that GitHub takes from the run's token past a workflow change. Probes have shown the refs alone (setdef/Cutter#243), and none in a private repository.
  - **A commit whose list of files is at GitHub's limit,** reverted or bisected with the App's token.
  - **The end of an outage.** Only the fakes have shown the build cop carry a branch from a failure at both commits to a green one.
  - **Comparing two commits.** A probe has shown GitHub rerun a job that passed and cancel a run, and only the fakes have shown the build cop do either.
  - **The mask.** Nothing Cutter runs prints the App's token after it is masked, so no job's log shows whether the runner hides it.

## What it doesn't do

- It runs none of the caller's code, and deletes only `bisect/` branches.
- It leaves a batch's `bisect/` branches where they are when it reports a trial because a job of the branch's never got a runner, or didn't run, in it. It deletes them once the branch is green or holds a revert.
- It doesn't say which failure outside the repository it met. The jobs' logs do.
