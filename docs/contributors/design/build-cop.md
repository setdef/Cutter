# The build cop's design

This page is for the people who change Cutter's build cop. It explains how the build cop's parts fit, why they are shaped as they are, the traps in changing them, and what the build cop deliberately leaves undone. What the build cop does for the projects that call it is in [the build cop's reference](../../reference/build-cop.md), [Put a red trunk right](../../how-to/build-cop.md), and [Why the build cop reverts](../../explanation/build-cop.md). It rests on [ADR 0002](../decisions/0002-cutters-workflows-run-cutters-ruby-from-a-checkout-of-cutter-at-the-commit-the-caller-pinned-with-only-rubys-standard-library.md): Cutter's Ruby, from a checkout at the caller's pin, with the standard library alone. It also rests on [ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md): the build cop keeps no state between runs. The contract of each class is in its doc comments in `sig/cutter/build_cop.rbs` and `sig/cutter/github.rbs`.

## The parts

The build cop is built as [the release workflow](release.md#the-parts) is, in four layers:

| Part | Where | What it holds |
| - | - | - |
| The workflow | `.github/workflows/build-cop.yml` | One job, `build-cop`: it checks out Cutter at the caller's pin, installs Ruby, and runs `exe/build-cop`. |
| The script | `exe/build-cop` | Wiring alone: it reads the token, builds the connection to GitHub and the clones, and hands the step's variables to `BuildCop::Command`. |
| The deciding code | `lib/cutter/build_cop/` | Each branch's next step, decided from its CI runs and commits, and the hands that take the steps. It reaches GitHub only through a port, and git only through a clone. |
| The adapters | `GitHub::BuildCopClient`, `BuildCop::Clone` | The port's production side over `Net::HTTP`, and the clone's over `git`. |

The port is the `BuildCop::_GitHub` interface. It asks what the build cop needs to know and do: each branch's CI runs since a time, an earlier attempt of a run, an attempt's red jobs, the commits between two commits, the files a commit changes, the `bisect/` branches there are, a rerun of a run's failed jobs, the start of a workflow, and the creation and deletion of a branch. It is shaped by those questions, not by GitHub's REST API, for the reason [the release workflow's design](release.md#github-behind-a-port) gives. `GitHub::BuildCopClient` answers it. It shares `GitHub::Repository` with the release's `GitHub::Client`, for the connection, the token's check, and the start of a workflow, and keeps the build cop's questions out of the release's client.

`test/support/fake_ci.rb` is the port's fake, with `test/support/fake_ci_attempts.rb` adding a run's earlier attempts, and `test/support/fake_clones.rb` the clone's, so every case of the reference is decided in memory. The adapter's tests run against the stand-in, the clone's against bare repositories in temporary folders, and `test/support/build_cop_run.rb` runs `exe/build-cop` in a child Ruby through `ChildRuby.capture`, against the stand-in and a bare repository, as `release_run.rb` runs `exe/release`.

## One decision for each branch

A run decides one next step for each guarded branch, from objects that each decide one part, in the order of the reference's [What a run does](../../reference/build-cop.md#what-a-run-does). A `Guard` holds a branch's runs of each workflow, and decides for the per-push workflow first, as [A per-push workflow](#a-per-push-workflow) says. For the CI workflow:

1. `Branch` holds one branch's CI runs, newest first, and finds the newest run that counts, judging each by its latest attempt that ended, as [Which runs count](#which-runs-count) says. A green branch, or one with no counted run, gets a `Clear`.
2. `Failure` is that run, when it failed. It asks GitHub for the red jobs of the attempt that judged it, once. `Reruns` decides first: while the run's latest attempt is a rerun that hasn't ended, the step is a `Clear` that waits for it; before an attempt after the first has failed, a `Rerun`, or a `Report` once the run has 3 attempts. After an attempt after the first failed, `Runnerless` decides, then the branch, in `Branch#judge`: for the CI workflow, the batch.
3. `Batch` holds the commits the run tested since the newest earlier run that passed, and its suspects: those commits less each one a later commit of the batch reverts, and that revert. Reverts pair off oldest first, so a revert of a revert, and a second revert of a commit, stay suspects, since the first puts the commit's change back and the second reverts what the first undid. A commit on the branch after the run's that reverts a suspect makes the step `Clear`. No suspect makes it a `Report`, and one makes it a `Culprit`. Several go to `Unbranchable`, which makes the step a `Report` when the build cop can't push their `bisect/` branches, and then to `Bisection`, as [Bisecting](#bisecting) says.
4. `Culprit` is that one commit. `Commit#refusal` and the check for a changed workflow file give the reasons the build cop never reverts it, each a `Report`. Otherwise it tries the revert in a clone of the branch, and the step is a `Revert` that holds the committed revert, or a `Report` that names the files it conflicts in.

Each decision is a value with the step's `action`, `commit`, and `run` outputs, its line of the summary, whether it leaves the branch red, and `take`, which takes the step with the hands it's given. `Outcome` takes each step and writes the outputs, the summary, and the annotations, and `Command` turns a missing token, a bad `days` input, and an error of GitHub or git into a stopped run.

Deciding is apart from acting. `Live` hands rerun the jobs, push the revert, push and delete `bisect/` branches, and start CI; `Idle` hands, for `revert: false`, do nothing. Both modes decide by the same code, so a report-only run says exactly what a reverting one would do. The one difference outside the hands is the run's status: with `revert: true` a step that leaves a branch red fails the run, and with `revert: false` it doesn't, since the run only reports.

### The options weighed

- **The decisions as a chain of objects, each deciding one part,** chosen. Each part's tests set up only what the part reads, and the parts are where later work fits: bisecting is `Bisection`, after `Batch`, and #12's GitHub App lifts the workflow checks in `Culprit` and `Unbranchable`.
- **One object with a lazy list of checks,** as [the release's checks](release.md#the-checks) are. It lost because the build cop's steps aren't checks that pass or stop: each part answers with a different next step, and a list would need each check to know which step it stands for.
- **A port shaped like GitHub's REST API,** with the deciding code reading JSON. It lost as it did for the release.
- **The facts about a commit from the clone,** with `git show` and `git rev-list`. It lost because the deciding code's tests would then need a git repository for every case, while the API's answers come through the fake. The clone does only what needs git: the revert.
- **A `revert: false` mode that decides less,** skipping the clone. It lost because the report would then say "would revert" for a commit whose revert doesn't apply. The clone fetches and reverts in a temporary folder, which changes nothing on GitHub.

## Which runs count

A run counts by its latest attempt that ended `success`, `failure`, or `timed_out`, the conclusions GitHub shows as green and red. `success` counts as passed, and the other two as failed. A run none of whose attempts ended in one of the three, and a run whose only attempt is still in progress, counts as neither, and the build cop passes over it, so its commits fall into the next counted run's batch.

A run's own conclusion is that of its latest attempt alone, and that can hide a failure. A rerun of a run's failed jobs that waits in a concurrency group is canceled when a newer push queues behind it, and then it never runs again: on 2026-12-02, setdef/Cutter's run 46805418096 had attempt 1 ended `failure` and attempt 2 ended `cancelled`, and the run's own conclusion said `cancelled`. A caller's CI without the [concurrency group for reruns](../../reference/build-cop.md#a-concurrency-group-for-reruns-and-started-runs) has such runs.

`CIRun#settled` finds the attempt that judges a run. When the run's latest attempt counted, or is the first, it asks GitHub nothing. Otherwise it asks for the attempt before the latest, and for each earlier one, until one counted. The build cop looks at runs newest first and stops at the first that counts, so it asks only for runs newer than that one, and usually once for each. The `SettledRun` it returns is the run as that attempt judges it. `Failure` reads the red jobs of that attempt, since the latest attempt of run 46805418096 lists no jobs at all: a newer push canceled it before any job started.

`SettledRun#rerun?` is true only when the attempt that judges the run is after the first, so a rerun counts once it has failed or timed out. A rerun that was canceled, or that ended any way but success, failure, or timed out, never ran the failed jobs to a result, so it isn't one, and no commit is reverted for it. `Reruns` decides what each state of the run's attempts means:

| The run's attempts | The step |
| - | - |
| The latest is after the first and hasn't ended | A `Clear` that waits for it. The step reverts nothing and reruns nothing. |
| The first failed, and no later attempt ended as passed or failed, with fewer than 3 attempts | A `Rerun`. |
| The same, with 3 attempts | A `Report`: the build cop leaves the run to a person. |
| An attempt after the first failed or timed out | The run is judged by its commits, as any failed run. |
| An attempt after the first passed | The branch is green, and the build cop leaves it alone. |

`Reruns::ATTEMPTS` is the 3, the first attempt and two reruns, the bound [setdef/Cutter#30](https://github.com/setdef/Cutter/issues/30) sets. A run waits on the latest attempt whatever its earlier attempts were, so a build cop run that starts while a rerun it made is queued or in progress judges nothing, and a flaky failure never gets a good commit reverted before its rerun ends.

### The options weighed

- **One request for an attempt of a run, `GET /repos/{owner}/{repo}/actions/runs/{id}/attempts/{n}`,** chosen. It answers the run object of that attempt, with its `conclusion` and `run_attempt`, and the build cop asks for it only for a run whose latest attempt didn't count.
- **The list of the workflow's runs,** which the build cop already reads. It lost because GitHub gives each run in it with the conclusion of its latest attempt alone, with a `previous_attempt_url` that says only where the attempt before it is.
- **Following `previous_attempt_url`.** It costs the same one request, and it lost because the path is easy to build from the run's ID and the attempt's number, which saves checking where a link GitHub gave leads.
- **The jobs of every attempt, with `filter=all`.** It lost because a run's attempt conclusion isn't a job's, and a list of jobs is paged by 100 for the whole run, where one attempt's object is one small request.
- **Asking for the attempt before the latest of every run,** counted or not. It lost because a run whose latest attempt counted needs no request, and the build cop reads every run of the last days twice an hour.
- **`Reruns`, a decision that `Failure` asks before it judges a run,** chosen for waiting for a rerun and for rerunning a run whose rerun was canceled. It answers with a step, as `Runnerless` does, and it is the one place that knows how many attempts a run gets, so #30's bound reuses it.
- **The wait and the bound inside `CIRun#settled`.** It lost because `settled` answers which attempt judges a run, and a step is the deciding objects' to answer.
- **The bound inside `Runnerless#decision`.** It lost because a run whose rerun was canceled isn't runnerless, and `Runnerless` decides only after a rerun has failed.
- **A `Wait` step with its own `action` output.** It lost because it would add a fifth value to the `action` output that callers read, for a step that does nothing: `Clear` has the action `none` and a summary that says what it waits for.
- **Waiting only for a rerun the build cop made.** It lost because the build cop keeps no state and can't tell its rerun from a person's.

A job is red when its conclusion is anything but `success`, `skipped`, or `neutral`.

## A job that never got a runner

GitHub cancels a job that no hosted runner took in time. Its job object then has the conclusion `cancelled`, no steps, an empty `runner_name`, and a `runner_id` of 0, and its check run carries the annotation "The job was not acquired by Runner of type hosted even after multiple attempts". This is how GitHub's API gave job 140032344398, `Build (arm64-darwin)`, of attempt 1 of setdef/Fledge's run 45854906499, read through the jobs and check-run annotations endpoints on 2026-11-28 ([setdef/Cutter#30](https://github.com/setdef/Cutter/issues/30)).

`RunJobs.runner?` judges such a job from the job object alone: canceled, with no steps and no runner's name. It reads no annotation, because a job that ran no step ran none of the commit's code, whatever the reason, and an annotation costs a request for each such job.

`RedJob` keeps that judgment as a separate kind, and `Runnerless` decides for a run whose every red job never got a runner. After the first rerun, which every failed run gets, it reports the run and reverts nothing, since no commit failed. #30's bounded reruns go in `Runnerless#decision`: it would answer a `Rerun` while the run has fewer than `Reruns::ATTEMPTS` attempts, and a `Report` after. A run with any job that ran and failed is judged by its commits, as any other.

## Bisecting

`Bisection` halves a batch's suspects, oldest first, the way `git bisect` does. A `Span` holds what is known: the index of a suspect that passed, -1 for the parent of the first, and of one that failed, which starts at the last, since the branch's run failed there. `Bisection#search` asks for the middle suspect's `Trial`: a failure keeps the earlier half, a pass the later, and a trial with no result makes the step `Bisect.next`, which is a `Bisect` that pushes the trial's branch and starts CI there, or a `Clear` that waits while CI there is queued or in progress. With one suspect left, `Found` decides: what `Culprit` decides for it, or a `Report` when its parent fails too. Both are wrapped in `Bisected`, which deletes the batch's `bisect/` branches once the step is taken.

A suspect's parent passed in a trial of the same search, except the first suspect's, which last passed on the branch. So `Bisection` tries the first suspect's parent too, before it blames the first suspect, and that is how the build cop finds a commit whose parent fails the same jobs. A batch of N suspects takes the ceiling of log₂ N trials, and one more when the first suspect is the one left.

`Trial#failing` judges a trial's newest run that passed or failed, as `CIRun#settled` finds it. The trial fails when a job that got a runner failed in it and in the branch's run, by name, so a run that failed only other jobs passes, and so does a job that never got a runner, which ran none of the commit's code. The build cop doesn't run a trial's failed jobs again.

`Trials` holds the runs of the CI workflow keyed by branch, which `Inputs` already reads, so a trial's runs cost no request. It asks GitHub for the `bisect/` branches there are once, and only when a bisection reaches a trial: `Live` creates a trial's branch only when it isn't there, and starts CI again on a branch with no run that ended, as after a start that GitHub refused, and `Bisected` deletes only branches that are there.

`Unbranchable` checks the files of each suspect and of each commit on the branch after the run, and reports the batch when one of them changes a file in `.github/workflows/`. A `bisect/` branch at a commit before such a change holds workflow files that differ from the branch's, and GitHub refuses a reference made with the run's token at a commit whose workflow files differ from the default branch's ([ADR 0003](../decisions/0003-a-release-runs-as-the-last-job-of-the-calling-projects-ci-run-for-a-tag-from-that-existing-tag-with-the-runs-token.md), [setdef/Cutter#11](https://github.com/setdef/Cutter/issues/11)).

### The options weighed

- **Each run of the build cop takes one step of the search, and learns the earlier steps from the CI runs on `bisect/` branches,** chosen, since the build cop keeps no state ([Stateless](#stateless)). The search is the same in every run, so it reaches the same trials in the same order, and a trial's result is the same whichever run reads it.
- **A run that waits for each trial's CI run to end, and searches to the end.** It lost because a build cop run would then last as long as several CI runs, its job holds the one build cop concurrency group meanwhile, and a CI run started with the run's token sends no `workflow_run` event to wake anything that waits.
- **Branches made and deleted through GitHub's API for references,** chosen. One request each, no fetch of the commit, and the stand-in for GitHub's API answers them in the tests.
- **Branches pushed with `git` from a clone,** as the revert is. It lost because a push needs a fetch of the commit first, and gains nothing: GitHub refuses a branch at a commit with other workflow files whichever way it's made.
- **The trial's state from the `bisect/` branches alone.** It lost because a branch says nothing about its CI run, and the runs outlast the branch: once `Bisected` deletes the branches, a later run that judges the same batch still finds the same commit, and pushes nothing again.
- **Delete each trial's branch once its CI run ends,** since the run keeps its result. It lost because the reference says that the build cop deletes the branches once it finds the commit, and a branch left while the bisection goes on shows the person reading the repository what the build cop is doing.
- **Judging a trial by its run's conclusion.** It lost because a trial runs the whole CI workflow, and a job that fails there for another reason, at an older commit, would then blame the wrong commit.
- **Setting aside a commit and its revert within a batch,** chosen, in `Batch#suspects`. A bisection that tried a reverted commit would find it again and try to revert it twice.

## A per-push workflow

A caller may name a second workflow, with the `per-push-workflow` input, that gives each push a run of its own ([setdef/Cutter#37](https://github.com/setdef/Cutter/issues/37)). `PerPushBranch` holds a branch's runs of it, and differs from `Branch` in three places. `PerPushBranch#judge` takes the newest run before the red one whose commit is another, which is the run of the commit's parent when each push has a run, and hands it to `Pushed`. `Pushed` judges by that run: when it passed, `Batch` decides for the commits since it, which is one commit for a push of one, so `Culprit` reverts it, and a revert of it already on the branch makes the step `Clear`, as for the CI workflow. When the parent's run failed, `Pushed` judges the parent's run first, with a `Failure` of its own, by the same chain; when it hasn't ended, the step is a `Clear` that waits for it. `PerPushBranch#several`, for a run of several commits pushed together, and a red run with no run before it make the step a `Clear` that leaves the commits to the CI workflow, which bisects. And `PerPushBranch` calls its runs `per-push run` in the summary, through the label `Branch#settle` gives a `SettledRun`.

`Guard#decisions` decides for the per-push workflow first. When that step's action isn't `none`, it is the branch's only step, and the CI workflow's red run waits for a later run of the build cop. Otherwise the CI workflow's step follows it. `Live` starts both workflows after a revert, and the CI workflow alone on a `bisect/` branch.

### The options weighed

- **The input `per-push-workflow`,** chosen. It names what the build cop relies on: each push has a run, so a red run shows its commit, and the run before it is the parent's.
- **`fast-workflow`,** after setdef/Fledge's and setdef/stryker_for_ruby's `fast.yml`. It lost because speed is why a project wants the workflow, not what the build cop relies on: a fast workflow whose pushes share a group and replace one another tests batches, and the rule for a revert doesn't hold for it.
- **`push-workflow`.** It lost because the CI workflow runs on every push too.
- **One input that lists both workflows,** such as `ci-workflows`. It lost because the build cop judges the two differently, and a list can't say which is which.
- **The parent's run as the newest earlier run of another commit,** chosen. The runs are already read, and `Batch` checks that one commit lies between the two runs, so a push of several commits shows as several.
- **The run whose commit is the red commit's first parent.** It lost because it needs the commit's parents first, a request more, and finds nothing the chosen way misses: the parent of a commit pushed with others has no run either way.
- **The oldest red run since the newest passing run.** It lost because a red run whose parent's run is still going would be judged against an older run, before the parent's verdict.
- **The per-push workflow's step first, and the CI workflow's only when that step is to do nothing,** chosen. Both workflows' runs can blame one commit, and two reverts of it in one run of the build cop would make the second push lose the race and fail the run.
- **Both workflows' steps on every run.** It lost to that race.
- **The CI workflow's red run waiting while the per-push workflow is red at all.** It lost because a red per-push run that can't be judged alone, such as one of several commits pushed together, would then keep the CI workflow from bisecting them.
- **A step of its own for a run that can't be judged alone.** It lost, as the `Wait` step did in [Which runs count](#which-runs-count): a `Clear` with a summary that says why does nothing, as such a step would.
- **The label on `CIRun`.** It lost because a run is the same run whichever branch reads it; how the summary names it belongs to the branch that settles it.

## Stateless

Every run decides from GitHub's answers alone ([ADR 0004](../decisions/0004-the-build-cop-keeps-no-state-between-runs-and-decides-each-branchs-next-step-from-githubs-answers-alone.md)). A run's attempts show whether its failed jobs ran again, and whether a rerun is still going. A bisection's CI runs on `bisect/` branches show which commits it tried and how each did. A revert's line `This reverts commit SHA.` on the branch after the failed run's commit says the branch is put right, so the next run, which still sees the failed run as the newest counted one until CI on the revert ends, leaves the branch alone. The build cop writes that line in every revert's message, and git writes it in each revert it makes.

## The revert

`Clone` makes the revert with `git` in a new folder, through the same `Checkout`, `Remote`, and `Credentials` as [the record commit](release.md#making-and-pushing-the-commit-with-git), so the token reaches git the same way and never its command line. A fetch takes the branch's tip and the culprit at depth 2, since a revert needs the commit and its parent. `git revert --no-commit` applies it, and a failure that leaves unmerged paths is a revert that doesn't apply cleanly; any other failure stops the run. The commit's author and committer are `github-actions[bot]`.

The push never forces. A push that lost a race stops the run with the message that the branch moved, and the next run decides again on the new tip. It doesn't try again, unlike the record, since the commit that came first may be the fix.

After a push, `Live` starts the caller's CI workflow on the branch, since GitHub starts none for a push made with the run's token.

## The facts it rests on

These come from other setdef repositories' runs and GitHub's documentation, as [setdef/Cutter#8](https://github.com/setdef/Cutter/issues/8) records them:

- A push made with the run's token that changes a file in `.github/workflows/` is refused: setdef/Lota's revert run 43682948361 was refused three times with "refusing to allow a GitHub App to create or update workflow `.github/workflows/prepush.yml` without `workflows` permission". So `Culprit` reports such a commit instead of reverting it.
- A CI run started with `workflow_dispatch` by the run's token sends no `workflow_run` event when it ends: setdef/Lota's dispatched runs 43575009709 and 43575011900 started no run of its revert workflow. So the caller's schedule is how the build cop learns the result of the CI it starts after a revert.
- GitHub runs a `schedule` or `workflow_run` workflow from the newest commit on the default branch ([Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)).
- A run started with `workflow_dispatch` checks out the last commit on the branch it was started on, and `workflow_dispatch` takes a branch or a tag, not a commit ([Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows), [Create a workflow dispatch event](https://docs.github.com/en/rest/actions/workflows#create-a-workflow-dispatch-event)). So the build cop tries a commit on a branch of its own.
- GitHub's API for references lists the references that start with a prefix, `GET /repos/{owner}/{repo}/git/matching-refs/heads/bisect/`, as an array; creates one from `ref` and `sha`, answering `201`; and deletes one, answering `204`. Creating and deleting need the Contents permission, write ([REST API endpoints for Git references](https://docs.github.com/en/rest/git/refs)), read on 2026-12-02.
- A `workflow_run` workflow that lists two workflows runs when either completes: "If you specify multiple `workflows` for the `workflow_run` event, only one of the workflows needs to run. For example, a workflow with the following trigger will run whenever the "Staging" workflow or the "Lab" workflow completes." ([Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows), read on 2026-12-02). So a caller's build cop lists both workflows in `workflow_run`.
- The run of a commit's parent can't be found for every commit. A run for a push checks out the "Tip commit pushed to the ref", so a commit pushed with others before it has no run of its own; "other `GITHUB_TOKEN`-triggered events do not create workflow runs at all", but for `workflow_dispatch` and `repository_dispatch`, so a revert the build cop pushes has a run only when the build cop starts one; and a run started with `workflow_dispatch` checks out the "Last commit on the `GITHUB_REF` branch", which is the revert unless someone pushed after it first (all from [Events that trigger workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows), read on 2026-12-02). So `Live` starts the per-push workflow after each revert, and a run whose parent's run isn't there is left to the CI workflow.
- A workflow run keeps its `head_branch` after the branch is deleted: on 2026-12-02, after setdef/Cutter's branch `probe/36-concurrency` was deleted, GitHub's list of runs of its workflow still gave all 9 of its runs with that `head_branch`, run 46805418096 among them. So a bisection's trials outlast their branches.
- In a `concurrency` group, GitHub cancels a waiting run when a newer one is queued ([Control the concurrency of workflows and jobs](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency)), and `queue: max` lets up to 100 wait instead. `build-cop.yml`'s job uses one group with `queue: max`, so one build cop run happens at a time in a repository and none cancels another.
- GitHub's endpoint for one attempt of a run, and its list of that attempt's jobs, give the conclusion and the jobs of that attempt as of 2026-12-02 on setdef/Cutter's run 46805418096. GitHub's list of a workflow's runs takes `created` as `>=` and a date-time in UTC, percent-encoded, and gives each run's `head_branch`, `head_sha`, `run_attempt`, `conclusion`, `created_at`, and `html_url`; the compare endpoint lists its commits oldest first, with each one's message and parents, in pages its `Link` header lists; and a commit's endpoint lists its `files`. Each was read on setdef/Cutter's runs and commits on 2026-11-28.

## Traps

- **Permissions in `build-cop.yml`.** The workflow asks for none. GitHub lets a called workflow only keep or reduce the permissions its caller grants ([Reusing workflow configurations](https://docs.github.com/en/actions/reference/workflows-and-actions/reusing-workflow-configurations)), so asking for `contents: write` would cap or refuse a caller that grants `contents: read` for `revert: false`. The job takes the calling job's permissions.
- **A name from the calling repository is the caller's text.** The summary is Markdown, so `Verbatim` reduces each run of whitespace in a name to one space, which keeps a path with a line break from adding lines, and puts a backslash before each character Markdown could read as markup. The escape set is the characters that change what GitHub shows in a sentence, not every punctuation mark, so `build (macos)` stays as it is. Every place the summary takes a name uses it: a job's (`RedJob#in_markdown`), a branch's, a changed workflow file's path, the files a revert conflicts in, the `ci-workflow` and `branches` inputs in the sentence for a run with nothing to read, and a stop's message and a step's problem, which hold the paths and refs that GitHub's and git's answers name. A decision gets its branch from `Failure#shown_branch` and wraps any other name itself, and `Clear`, `Outcome`, and `Command` do it for the names they write, so a new line of the summary that holds a name has to do the same. A revert's message is plain text, so `RedJob#on_a_line` keeps a job's name there on one line, with no escape. The error annotation of a report holds the decision's summary, with the backslashes in it, and the annotation of a problem or a stop holds its message as written.
- **A tag's run.** GitHub lists a run for a tag under the tag's name as its `head_branch`, as Cutter's run 46174551629 for `v0.1.0` shows, so a `branches` pattern that matches a tag's name guards it as a branch.
- **The newest run is by when GitHub created it.** `WorkflowRuns` sorts by `created_at`. A rerun keeps its run's place.
- **The `days` input stops at 400.** GitHub keeps a repository's workflow runs for 90 days by default, and a repository may set a retention period of 1 to 90 days if it is public and 1 to 400 days if it is private, as [Managing GitHub Actions settings for a repository](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository) says. 400 is the longest any repository keeps them, so a `days` above it asks for runs no repository has. A value that isn't a finite number from above 0 to 400 stops the run before any request: infinity can't make a date, and a huge value makes one before year 0. A repository that keeps its runs for 90 days answers a `days` of 400 with the runs it has. `Inputs` hands only a text of up to 20 digits on each side of the point, with an exponent of up to 2 digits, to `Float`, because Ruby warns when `Float` reads a number that overflows or underflows, as it does for `1e999`.
- **A run with no earlier passing run among those the build cop read** is reported, since the build cop can't tell which commits it tested. A `days` input shorter than the gaps between green runs makes this common.
- **A revert that changes nothing,** because the change is already undone by a commit that isn't a revert, makes `git commit` fail, and the run stops with that git failure.
- **actionlint rejects two lines of `build-cop.yml`,** `queue: max` and the `job.workflow_*` contexts, as it does in `release.yml`, and `.github/actionlint.yaml` ignores exactly those messages there.
- **A bisection on a release branch.** `Unbranchable` checks the commits after a batch on its own branch, but GitHub compares a new reference's workflow files with the default branch's. A `bisect/` branch at a commit of a `release/X.Y` branch whose workflow files differ from trunk's is refused, and the run stops with GitHub's answer.
- **A per-push workflow whose pushes share a group.** If a newer push replaces a waiting run, the next run tests several commits, and the build cop leaves every red run of it to the CI workflow. In the how-to's workflow, each push's group is named for its commit.
- **A push between a revert and its started run.** The run that `Live` starts after a revert checks out the branch's tip, so when someone pushed in between, the revert has no run of the per-push workflow, and the next commit's red run is left to the CI workflow.
- **A trial's job names.** A trial is judged by the names of the jobs that failed on the branch, so a CI workflow whose job names change between the batch's commits judges a commit by jobs it may not have.
- **What only a real run on GitHub can show.** The stand-in answers what each test tells it to, so these rest on GitHub alone: that GitHub starts a caller's build cop when either workflow its `workflow_run` lists completes; that the run's token with `contents: write` may create and delete a `bisect/` branch, and that a run started there with `workflow_dispatch` tests that branch's commit; that the run's token with `actions: write` may rerun failed jobs, including those of a run whose latest attempt GitHub canceled before any job ran; that GitHub fetches a commit by its SHA at depth 2; the compare endpoint's list of commits for a branch name with `/` in it; and that a `workflow_run` job can call a reusable workflow ([setdef/Cutter#9](https://github.com/setdef/Cutter/issues/9)), which Cutter's caller, `trunk-build-cop.yml`, settles on its first run.

## What it doesn't do

- It takes no GitHub App, so it reverts no commit that changes a workflow file ([setdef/Cutter#12](https://github.com/setdef/Cutter/issues/12)).
- It runs a runnerless run's failed jobs again only once ([setdef/Cutter#30](https://github.com/setdef/Cutter/issues/30)).
- It stores nothing between runs, and keeps no record of what it did beyond the commits it pushes and the runs it starts.
- It never forces a push, deletes no branch but its own `bisect/` branches, and runs none of the caller's code.
- It doesn't delete the `bisect/` branches of a bisection that ended another way, such as a branch that a person put right meanwhile.
- It doesn't run a trial's failed jobs again, so a flaky job on a `bisect/` branch can blame the wrong commit; the check of the first suspect's parent catches only part of that.
- It doesn't retry a request. A failed request stops the run, and the next run decides again.
