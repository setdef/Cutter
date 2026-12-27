# The build cop

`setdef/Cutter/.github/workflows/build-cop.yml` is a reusable workflow that keeps trunk, and each `release/X.Y` branch, releasable. A job in your repository calls it whenever a run of your CI workflow ends, and on a schedule. When a CI run on one of those branches fails, the build cop runs its failed jobs again, and if they fail again, it finds the commit that broke the branch and reverts it. Where it can try the commit before, it reverts a commit only once that one has passed a job that the commit failed, and the commit has failed the job again since, so a failure that began outside your repository and lasts doesn't get a commit reverted there. [Trying the commit before](#trying-the-commit-before) lists the cases in which it reverts without that try.

Trunk is the branch you name in your [settings](release.md#trunk-and-stable), and the messages on this page are of a project that keeps the default name, `trunk`.

The steps to set it up are in [Put a red trunk right](../how-to/build-cop.md).

## Calling it

The job in this example passes `true` to the `watch` input.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Build cop

on:
  workflow_run:
    workflows: [CI]
    types: [completed]
  schedule:
    - cron: "11,41 * * * *"
  workflow_dispatch:

permissions: {}

jobs:
  build-cop:
    uses: setdef/Cutter/.github/workflows/build-cop.yml@v2.11.0
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      revert: true
      watch: true
```
<!-- SPDX-SnippetEnd -->

`workflows: [CI]` lists your CI workflow by its `name:`, not its file name. Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says.

GitHub doesn't send a `workflow_run` event when a CI run that the build cop started with `workflow_dispatch` ends, such as the run after a revert or a run on a `bisect/` branch. GitHub also runs the build cop on the schedule, for any run that nothing else started it after. GitHub may start a scheduled run late, or drop it when GitHub Actions is busy, so scheduled runs come at most as often as the cron asks. Each run looks at the branches as they stand, so a missed or late run costs only time.

With `watch: true`, the build cop watches such a run and starts its calling workflow again once the run ends, through the `workflow_dispatch` trigger, as [Watching the runs it started](#watching-the-runs-it-started) describes.

GitHub runs a `schedule` or `workflow_run` workflow from the newest commit on your default branch.

From 1.0.0 on, when `stable` is your default branch, the build cop runs as your newest stable release has it, and a change to the calling workflow on trunk takes effect with the next stable release.

### A schedule in a quiet public repository

In a public repository, GitHub disables scheduled workflows automatically when no repository activity has occurred in 60 days. GitHub's documentation doesn't define "repository activity". Your calling workflow is then disabled, and GitHub doesn't trigger a disabled workflow, so the build cop stops running. No run fails, so your Actions tab doesn't show a failed run for the stop.

Turn the workflow back on in your repository's **Actions** tab: click the calling workflow in the left sidebar, then click **Enable workflow**. `gh workflow enable WORKFLOW` and the REST API's enable endpoint do the same. The same steps turn on a workflow that a person disabled. GitHub's [Disabling and enabling a workflow](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/disable-and-enable-workflows) describes all three.

Cutter doesn't have a way to keep a schedule enabled.

## What a run does

Every run reads your CI runs of the last three days on each branch the build cop guards, decides on one next step for each branch, and takes it. It doesn't keep state between runs: everything it decides comes from your CI runs and your branches' commits.

The build cop judges a CI run by its latest attempt that ended `success`, `failure`, or `timed_out`. That attempt counts as passed when it succeeded, and as failed when it failed or timed out. A run's failed jobs run again as a new attempt, and when that attempt is canceled or hasn't finished, the earlier attempt's failure still counts, so a canceled rerun doesn't hide it. The build cop reverts a commit only for a job that failed twice, or for a run that never started, as the paragraphs after the list say.

A run none of whose attempts ended in one of the three counts as neither, such as one that GitHub canceled while it waited because a newer push took its place. The build cop passes over such a run when it looks for a branch's newest finished run and its last passing run, so the canceled run's commits fall into the next finished run's batch.

For a branch whose newest finished CI run failed:

1. **A failed job could be flaky.** Until one of the failed jobs has failed twice, the build cop runs the failed jobs again, or waits for a rerun that hasn't ended, as the paragraphs after this list describe.
2. **The run tested one commit.** If a job failed twice, and the run's commit is the only one since the branch's last passing run, the build cop reverts it once the commit before it has passed a job that failed and the commit has failed that job again since, as [Trying the commit before](#trying-the-commit-before) describes. For a job that didn't run in the last passing run, it goes by the commits since the job last passed: [A job that didn't run in the last passing run](#a-job-that-didnt-run-in-the-last-passing-run).
3. **The run tested several commits.** Your CI tested a batch of commits in one run. The build cop finds the first one that fails, as [Bisecting a batch](#bisecting-a-batch) describes. Then it reverts that commit, and deletes its `bisect/` branches.
4. **The commit before fails too.** A commit didn't break the branch when the commit before it fails the same jobs, so the build cop reverts nothing and reports the run: [A failure from outside the repository](#a-failure-from-outside-the-repository).
5. **No trial shows the failure.** When the batch's last commit passes on a `bisect/` branch too, the build cop runs the branch's failed jobs once more, since the failure may have ended. When they fail again, the failure comes only on the branch, and the build cop reverts nothing and reports the run. It reports the run too when GitHub cancels that rerun and the next one, and when a job that failed on the branch doesn't run there or is canceled in every attempt.

While a rerun is queued or in progress, the build cop waits for it. It doesn't revert a commit or run a job again, its `action` output is `none`, and its summary says it waits for that attempt. A later run of the build cop judges the run once the rerun has ended.

A rerun that GitHub canceled, as it does a waiting rerun that a newer push replaced, ran none of the failed jobs, so it doesn't count as the run's rerun. The build cop runs the failed jobs again. Once GitHub has canceled two reruns in a row, the build cop doesn't revert a commit, reports the run, and leaves it to a person. A run whose every failed job never got a runner has a longer limit, as the next paragraph says.

Each job counts for itself. When a job that `deploy` needs fails first and passes in the rerun, `deploy` runs for the first time in the rerun. When it fails there, it has failed only once, so the build cop runs it again before it blames a commit for it, however many attempts the run has had. When another job has failed twice by then, the build cop judges the run by that one first, and runs the failed jobs again only when that would leave the branch to a person.

A job that never got a runner ran none of a commit's code, so its failure is no commit's. GitHub cancels a job that no runner took in time, and the job has no steps and no runner's name. A job that GitHub skipped because a job it needs never got a runner isn't a failed job, so it counts for nothing against the run. When every failed job of a run is a job that never got a runner, the build cop runs the failed jobs again, or waits for a rerun that hasn't ended, until one of these limits:

- **24 hours** since GitHub created the run. A rerun doesn't restart this time. A run that is already that old when the build cop first judges it gets no rerun.
- **50 reruns,** which is [GitHub's limit for a run](https://docs.github.com/en/actions/reference/limits), counting the reruns that people asked for.

Then it doesn't revert a commit or bisect, and reports the run, leaving it to a person. A newer run of the branch that passes or fails takes the run's place before either limit. When any job failed on a runner, the build cop judges the run by its commits, as above, and only by the jobs that failed.

A job that was canceled says nothing of a commit either. GitHub cancels the rest of a matrix once one of its jobs fails, unless the matrix has `fail-fast: false`, and cancels a job that runs past its `timeout-minutes`. The build cop blames a commit only for a job that ended `failure` or `timed_out`, and leaves canceled jobs out of the failed jobs in a revert's message. When every red job of a rerun was canceled, the rerun counts as a canceled one does: the build cop runs the failed jobs again until the run has 3 attempts, and then reports the run.

When GitHub can't start a workflow, as when no commit of a reusable workflow's repository matches the ref after the `@` in a `uses:` line, the CI run ends `failure` with no jobs. Such a run never started, so no job ran and there are no failed jobs to run again, and GitHub refuses to run them. The build cop doesn't ask for a rerun of it, and doesn't file a `build-cop setup` issue for it. It judges the run by its commits at once, as it judges any failed run after its reruns: a commit that leaves CI unable to start, most often one that broke a workflow file, is red, and the build cop reverts it. GitHub can refuse a revert that changes a workflow file, as [GitHub App](#github-app) says, and without an App the build cop then reports the commit. Where the build cop's summary says anything about such a run, it says that the run never started.

In a [bisection](#bisecting-a-batch) of a run that never started, a commit whose CI never started fails, and a commit whose CI started passes, whichever of its jobs failed. When jobs failed on the branch, a commit whose CI never started ran none of them, so the build cop can't tell whether it fails them. It starts CI there again, as often as [A failure from outside the repository](#a-failure-from-outside-the-repository) says.

A branch is put right, and the build cop leaves it alone, once a CI run newer than the failed one passes, or once the branch holds a revert of the commit that broke it, as [How the build cop tells a revert](#how-the-build-cop-tells-a-revert) describes.

GitHub can create a run that the build cop asks for right after its revert at the commit before the revert, which leaves the revert with no run. So on a branch that holds a revert, when no CI run of the workflow whose red run it judges tests the branch's tip, the build cop starts that workflow on the branch, the CI workflow or your per-push workflow. Its `action` output for this step is `none`, and it doesn't count as acting on GitHub. With `revert: false`, the summary says what it would start, and it starts nothing.

When the commits a run tested hold a commit and its revert, the two together change nothing, so neither broke the branch. The build cop sets both aside and judges the commits left: when one is left, it reverts that one, and when none is, it reports the run. A revert of that revert, and a second revert of the commit, aren't set aside: the run tested what they change.

A revert is one commit, `revert: SUBJECT`, where SUBJECT is the reverted commit's subject. Its body has the line `This reverts commit SHA.`, the failed jobs that the build cop reverts the commit for, and a link to the failed run. A job that failed in the same run, but that the commit didn't break, isn't in it. When the build cop couldn't try the commit before, the body says that too. Each job's name is on one line, with each run of whitespace in it as a single space. The build cop pushes the revert to the branch without force, and then starts your CI workflow on the branch, and your per-push workflow when you follow one. When GitHub refuses the push of a revert that changes or may change a workflow file, the build cop pushes it with a [GitHub App](#github-app)'s token, if you gave one, and then doesn't start a workflow: GitHub starts the workflows that run on a push, as it does for a person's push, and runs the build cop through `workflow_run` when your CI run ends.

When another push reached the branch first, or git fails to push the revert and GitHub gives no refusal, the build cop doesn't push, writes a warning, and succeeds. Its summary says that its next run decides again on the branch's tip as it stands. When GitHub refuses the push of a revert that changes no workflow file, or the push with the App's token, for example because of a rule of the branch, or answers the push's request with a status of 401, 403, or 404, as it does for a token that may not push, the run fails, since its next run would push the same revert and be refused again.

When GitHub fails to start one of your workflows after a push, because it answers with a status of 5xx or doesn't answer, the build cop starts the other, writes a warning, and succeeds. The revert is on the branch, and the warning says that the next CI run there tests it. When GitHub answers with a status of 4xx, as it does for a workflow with no `workflow_dispatch` trigger, the build cop starts the other too, and the run fails, since every run would get the same answer: [A 4xx answer that every run gets](#a-4xx-answer-that-every-run-gets) says which requests.

In a run's summary, every name from your repository shows as the text it is, with any Markdown in it shown literally and each run of whitespace in it as a single space: a job's name, a branch's name, the path of a changed workflow file, a file a revert conflicts in, the `ci-workflow`, `per-push-workflow`, and `branches` inputs, and the paths and branches in a message about a failed request or a refused push.

### Trying the commit before

A failure can begin outside your repository, with no commit to blame: a security advisory published that day, or an outage of a service your tests reach. Such a failure turns the commit before red too. So the build cop reverts a commit for a failed job only once it has seen three things, in this order, the last two since the branch went red:

1. The commit fails the job.
2. The job starts at the commit before, and passes.
3. The job starts at the commit again, no earlier than it started at the commit before, and fails.

With a pass from before the first failure, or one that started only after the last, the failure may have begun or ended in between. The two commits' jobs need not run at the same time, so one runner is enough. The rule holds for a run that tested one commit, for the commit that [a bisection](#bisecting-a-batch) ends at, and for [a red per-push run](#a-per-push-workflow).

The build cop tries the commit before only once the commit has failed the job twice, so a flaky job that passes when it runs again never gets that far. To try it, the build cop pushes a `bisect/` branch at the commit whose run last passed, or, in a bisection, at the parent of the commit it found, and starts the workflow there with `workflow_dispatch`. Right after that, it runs the commit's failed jobs again. Then it goes by the jobs that failed:

| What the two tries show | What the build cop does |
| - | - |
| A job passed at the commit before, and has failed at the commit both before that and since | It reverts the commit. It doesn't wait for the try's other jobs: it stops the try and deletes its branch. |
| A job passed at the commit before, but started there only after it last started at the commit | It runs the commit's failed jobs again, and nothing at the commit before. When they fail, it reverts the commit. Once every failed job has passed at the commit before, it stops the rest of the try and deletes its branch. |
| A job passed at the commit before, but only before the commit failed it, as in a bisection that tried the commit before first | It runs that job at the commit before again, and the commit's failed jobs right after, and goes by this table again. |
| Each job that ran at both fails at both, in a rerun at the commit before too | It reverts nothing, as [A failure from outside the repository](#a-failure-from-outside-the-repository) describes. |
| The failed jobs are missing from the try's run, or were canceled in its third attempt, and that run failed at another job, in a rerun too, or CI never started there | It takes the failed jobs for ones that couldn't run, since the commit before failed too, and reverts nothing, as [A failure from outside the repository](#a-failure-from-outside-the-repository) describes. GitHub doesn't say why it skipped or canceled a job. |
| Every failed job has ended in the try, and one of them failed, while other jobs there still run | It stops the rest of the try and deletes its branch. Then it runs the job that failed there again, alone with the jobs that need it, and goes by this table again. |
| A job never got a runner in the try, or was canceled there while no other job failed | It runs that job again within the limits for a trial of a bisection, and then reverts nothing and reports the run. When GitHub cancels the whole run, it starts another, up to 3. |
| GitHub refuses to make the branch or to start the workflow there, or the failed jobs are missing from a run there that passed or whose every job GitHub skipped | For a run that tested one commit, it reverts the commit, and the revert's message says that the commit before wasn't tried again. In a bisection, it reports the run, as [Bisecting a batch](#bisecting-a-batch) says. |

The build cop never gives up because of the order in which the jobs ran. When GitHub cancels a rerun that the second or the third row needs, the build cop asks for it again, and once GitHub has canceled two in a row at one commit, it reverts nothing and reports the run.

An outage that ends while the last two jobs both run can still get a commit reverted, when the commit's job meets it and that of the commit before doesn't. So can one that ends and begins again in between.

The revert comes as soon as the build cop has seen the three. When GitHub starts the job at the commit before first, that is once the commit's rerun has failed and the job has passed at the commit before. The try runs your whole workflow, and the commit's rerun only the failed jobs, so when a failed job waits for a long build, it starts in the try after it started in the rerun. The build cop then runs the commit's failed jobs once more, as the second row says.

GitHub doesn't send a `workflow_run` event when a run on a `bisect/` branch ends, so without `watch: true`, a run of the build cop that has to wait for that try learns its result at the schedule's pace.

When the commit passes after all, the build cop stops the try, and deletes its `bisect/` branch. It does the same once a later run on the branch passes, or the branch holds a revert of the commit. When two branches it guards have the commit before in common, it leaves the try alone as long as either branch waits for it.

What the tries have shown stays known, in the jobs of their runs, after the build cop has stopped a run and deleted its branch. When another push beats the revert, when GitHub refuses it, or when the commit is one the build cop never reverts, its next run comes to the same answer without trying either commit again.

When GitHub refuses the [GitHub App](#github-app) that a try's branch needs, the build cop goes on without the try, as the table's last row says, and the run also files an issue, or fails, as [When a run fails](#when-a-run-fails) says.

A run that never started has no jobs to compare, so the build cop judges its commit without this try.

With `revert: false`, the build cop doesn't try a commit, and its summary says which one it would try.

### A job that didn't run in the last passing run

GitHub counts a run as passed when it skipped a job in it, such as one whose `if:` was false or that runs only when certain files change. Such a run doesn't show that the job passed. So the build cop reverts a commit for a failed job only when it has seen that job run and pass without the commit, or when the job wasn't there without it.

For each red run, it asks GitHub for the jobs of the branch's last passing run. When every job that failed passed there, it goes on as [What a run does](#what-a-run-does) says. Otherwise, it judges the failed jobs apart:

1. **The jobs that passed in the last passing run, or that it doesn't have,** come first. The build cop judges them by the commits since that run.
2. **Each other job** is judged by the commits since the newest earlier run in which it passed, or that doesn't have it, even when that run failed at another job. When that is one commit, the build cop tries the commit before it, and when it is several, it [bisects](#bisecting-a-batch) them, so it may revert a commit from before the last passing run.
3. **A job that GitHub skipped in every earlier run,** or that failed in each, leaves the build cop nothing to go by. It reverts nothing for the job, and reports the run with the job's name. It looks only at runs from the last `days` days, and at no more than the last passing run and the 49 other runs before the red one that passed or failed most recently.

The build cop takes the first of these steps that doesn't leave the branch to a person. When each does, and several jobs failed, it judges each failed job alone, by the commits since the newest run in which that job passed. So a failure from outside your repository that fails one job at every commit doesn't keep a commit that broke another job on the branch. When no step is left, it reports the first, and names the jobs of the third kind too. When no run that it reads passed as a whole, it judges each failed job alone at once.

**A commit that adds a job is to blame when the job fails,** and so is one that gives a job another name, or adds a version to a matrix: the job wasn't there before it. The build cop reverts such a commit once the job has failed twice at it and the run at the commit before has no such job. When that run has the job now, as when your CI calls a workflow of another repository at a ref that has moved, the build cop compares the two commits as for any other job. A commit that changes a workflow file to add the job may need a [GitHub App](#github-app).

GitHub lists a matrix that it skipped, or a call of a workflow that it skipped, as one job. The build cop takes a job for skipped, not for missing, when the run lists such a job: `test` for `test (4.1)`, `release` for `release / publish`, or ``Test on ${{ matrix.os }}`` for `Test on linux`.

In this example, `package` runs only when a file in `pkg/` changes, and commit 3 broke it:

| Commit | `test` | `package` | The run |
| - | - | - | - |
| 1 | passed | passed | passed |
| 2 | passed | skipped | passed |
| 3 | passed | skipped | passed |
| 4 | passed | failed | failed |

`package` last passed at commit 1, so the build cop bisects commits 2 to 4 and reverts commit 3. The job has to run on the `bisect/` branches for that: [What it needs from your CI](#what-it-needs-from-your-ci).

### A failure from outside the repository

When the commit before fails the same jobs, the failure isn't the commit's. Neither is it when the commit before can't get as far as those jobs, because another job fails there, as one of the same matrix does when GitHub then cancels the rest, or because CI never starts. The build cop reverts nothing. Its summary, and the issue it files with `revert: true`, say so, list the jobs that failed at both or that the commit before never got to, and link both runs.

Then the build cop looks again by itself. Each look runs the failed jobs at the commit before, and nothing else, until one of them passes. For CI that never started there, which GitHub refuses to run again, a look starts the workflow on the `bisect/` branch again. A look comes once as much time has gone by since the last one as the failure had lasted by then, so a failure that lasts gets fewer and fewer: one that had lasted 15 minutes at the first report gets five or six in 24 hours. The build cop's next scheduled run after that time starts the look. A look that GitHub cancels, as when the failure makes a job hang past its `timeout-minutes`, counts as one.

- **The failure ends.** A job passes at the commit before, and the build cop runs the commit's failed jobs again. When those pass, the branch is green, and the build cop closes the issue. When they still fail, the commit broke the branch too, and the build cop reverts it.
- **It lasts 24 hours,** counted from the start of the try, or the try has had GitHub's 50 reruns. The build cop stops looking, deletes the `bisect/` branch, and leaves the branch to a person. The next run that passes on the branch still puts it right.

In a [bisection](#bisecting-a-batch), the build cop looks again in the same way at any `bisect/` branch whose run can't get as far as the jobs that failed. After 24 hours it leaves such a branch where it is.

A push to the branch while the failure lasts gets a red run too. The build cop judges that run the same way, doesn't blame a commit for it, and keeps the one issue open. When a commit breaks another job meanwhile, the build cop finds and reverts that commit, and reports the failure from outside once no such commit is left.

### A revert beside later lines

`git revert` conflicts when a later commit changed the lines right beside the ones it takes out, even when the later commit left those lines as they were. A changelog to which each commit adds an entry at the end of a list conflicts this way for every commit but the last. The build cop reverts such a commit without a person. In this list, the commit to revert added the second entry, and a later commit added the third:

```markdown
- Reads TSV files.
- Writes CSV files.
- Reads gzip files.
```

The revert takes out the second entry and keeps the third:

```markdown
- Reads TSV files.
- Reads gzip files.
```

The build cop makes such a revert only when all of these hold for every file in which `git revert` conflicts:

- Every line the commit added is in the file as the commit wrote it, and no later commit added a line among those that the commit added together.
- Where the commit changed or removed a line, no later commit changed that line or the ones right beside it.
- The file was there before the commit and still is, and its mode, such as whether it is executable, is the same in all versions.

The revert then takes out the lines the commit added, puts back the ones it removed, and keeps every later commit's lines. Any other conflict leaves the commit to a person, as [What it never reverts](#what-it-never-reverts) says.

The build cop compares lines and doesn't read what they mean. When the commit added a heading with its entry, and later entries came under that heading, the revert takes the heading out too when the entries follow the commit's last line. It then leaves them under the heading before it. CI runs on the revert, as on any other.

### How the build cop tells a revert

A commit is a revert of another, for the build cop, only when both of these hold:

1. Its message has the line `This reverts commit SHA.`, with the other commit's full SHA, as `git revert` writes it.
2. Its files are exactly what the build cop's revert of the other commit makes on the commit's parent: what `git revert` makes, or, where that conflicts, what [a revert beside later lines](#a-revert-beside-later-lines) makes.

The build cop checks the second with git, in a clone of the branch, and needs git 2.40 or later ([Git on the runner](#git-on-the-runner)). So a revert that `git revert` made counts, whatever a person wrote in its message around the line, and so does a revert of a change to a binary file. These don't count:

- A commit whose line only holds another's SHA, such as a fix whose author wrote the line to say which commit the fix replaces.
- A revert that undid part of the other commit's change.
- A revert that conflicted, with the conflict resolved in any other way than [a revert beside later lines](#a-revert-beside-later-lines) resolves it, even when a person undid the whole change. The build cop can't tell such a revert from one that undid part of the change.
- A revert made with `git revert --reference`, or with git's `revert.reference` setting on, for which git doesn't write such a line.

The build cop judges a branch with such a commit as if the commit weren't a revert. To have it leave a branch alone while CI runs on your revert, make the revert with `git revert`, and edit its message as you like.

The build cop uses this test for two questions: whether a commit on the branch after a failed run reverts a commit the run tested, in which case it leaves the branch alone, and whether a commit and its revert are set aside within a batch. It asks git only about a line that holds the SHA of a commit the run tested, never about another SHA in a message. It doesn't ask git about a commit it might revert: it never reverts a commit whose message has such a line, whichever commit's SHA the line holds, as [What it never reverts](#what-it-never-reverts) says.

### Bisecting a batch

The build cop finds the first commit of a batch that fails by halving the batch, one CI run at a time. To try a commit, it pushes a branch named `bisect/` and the commit's full SHA, at that commit, and starts your CI workflow there with `workflow_dispatch`. A run on a `bisect/` branch is judged as a red run on the branch is. When a job fails in it, the build cop runs its failed jobs again, or waits for a rerun that hasn't ended, by the same limits. The commit fails when a job that failed on the branch it bisects, and that got a runner, fails there twice. When every job that failed on the branch passes there, the first time or on a rerun, the commit passes, whichever other jobs failed or still run, and the build cop stops the rest of the run and deletes its branch. When a job that failed on the branch never got a runner in the run, the build cop runs the failed jobs again within the limits for a job with no runner, as [What a run does](#what-a-run-does) gives them. When the job still has none then, the build cop can't tell whether the commit fails it, so it reverts nothing and reports the run. When a job that failed on the branch was canceled in the run, as GitHub cancels the rest of a matrix once one of its jobs fails, and no other job that failed on the branch fails there, the build cop runs the failed jobs again until the run has 3 attempts. Then it reverts nothing and reports the run, and when another job failed in the third, it looks again as [A failure from outside the repository](#a-failure-from-outside-the-repository) says. Then the build cop tries a commit in the half that holds the first failure, and so on, until one commit is left. When that commit is the first of the batch, the build cop tries its parent as well, since the parent last passed on the branch, perhaps long ago, and when the parent fails the same jobs, it reports the commit instead of reverting it. The build cop blames a commit only when it fails again after its parent has passed, as [Trying the commit before](#trying-the-commit-before) says. So when a try decides which commit to blame, the build cop starts the try, and then runs the failed jobs of the commit after it again. When the order came out otherwise, it runs the commit's failed jobs again, after a job at the parent where that passed too early, and the failed jobs on the branch too, which show at once when the failure has ended. When that commit is the last of the batch, only the run on the branch has shown it to fail, so the build cop tries it as well, and reverts it when it fails there once its parent has passed. When it passes, the failure has ended, or comes only on the branch. The build cop runs the failed jobs of the run on the branch again to tell: when they pass, the branch is green, and when they fail, or when GitHub cancels them twice in a row, it reverts nothing and reports the run. It doesn't try the last commit when the run on the branch never started: GitHub refuses to start a workflow at a commit that breaks the workflow.

A job that failed on the branch may not run on a `bisect/` branch: GitHub skips it when its `if:` is false there or when a job it needs failed, and a commit's workflow may lack it, or give it another name. A commit whose workflow lacks a job that the branch's earlier run lacked too passes, since a later commit added the job. In every other case, the build cop can't tell from such a run whether the commit fails the job. So unless the commit fails another job that failed on the branch, the build cop reverts nothing and reports the run, with the job, the `bisect/` branch, and its run in the summary. When a job in that run failed, the build cop first runs the failed jobs again, since the job may run once the one it needs passes, and goes on looking for up to 24 hours: [A failure from outside the repository](#a-failure-from-outside-the-repository).

Each run of the build cop takes one step of a bisection: it pushes a `bisect/` branch and starts CI there, or runs that run's failed jobs again, or, while that CI run or its rerun is queued or in progress, it waits for it, with the `action` output `none`. A later run learns the result from the CI runs on the `bisect/` branches. With `watch: true`, that run starts within minutes of the trial's run ending; without it, the next scheduled run learns the result. Once one commit is left and tried, it reverts or reports, and deletes the batch's `bisect/` branches. The CI runs on those branches stay, and a job that passed in one still counts after the build cop stopped the run, so a later run that judges the same batch finds the same commit without trying any commit again. When GitHub has canceled 3 runs on a commit's `bisect/` branch, and no job that failed on the branch passed in them, the build cop reverts nothing and reports the run.

When GitHub fails to start your CI workflow on a `bisect/` branch, because it answers with a status of 5xx or doesn't answer, the build cop writes a warning and succeeds, and its next run starts CI there again. When GitHub answers with a status of 4xx, as it does for a workflow with no `workflow_dispatch` trigger, the run fails, as [A 4xx answer that every run gets](#a-4xx-answer-that-every-run-gets) says.

With `revert: false`, the build cop doesn't push a branch or start a run, and its summary gives the name of the branch it would push and the commit it would try.

### A per-push workflow

With the `per-push-workflow` input, the build cop follows a second workflow, one that gives each push to a guarded branch a separate run, as [What it needs from a per-push workflow](#what-it-needs-from-a-per-push-workflow) describes. A red run of it shows the commit that broke the branch, so the build cop judges that commit alone, and bisects only for a job that the parent's run skipped:

1. **A failed job could be flaky.** The build cop runs the failed jobs again, and waits for that rerun, by the same rules as for your CI workflow.
2. **The parent's run passed.** When a job failed twice, and the newest run of the per-push workflow on the branch before it, for another commit, is the run of the commit's parent and passed, the build cop reverts the commit once the parent has passed again and the commit has failed again since, tried with the per-push workflow: [Trying the commit before](#trying-the-commit-before). When the parent's run skipped the job that failed, the build cop bisects the commits since the job last passed, with the per-push workflow: [A job that didn't run in the last passing run](#a-job-that-didnt-run-in-the-last-passing-run).
3. **The parent's run failed.** The build cop judges the parent's run first, by these same steps, since the parent may be the commit that broke the branch. When that leaves the branch to a person, it judges the commit for each failed job that passed in the parent's run.
4. **The parent's run hasn't ended.** The build cop reverts nothing for the run, and its summary says which run it waits for.
5. **The parent's run neither passed nor failed, and isn't queued or in progress.** Such a run isn't a parent's run, as [What a run does](#what-a-run-does) says of a run that counts as neither. GitHub canceled it, for one, and it never runs again. The build cop doesn't wait for it, and treats the red run as one with no run before it.

When the per-push workflow has no run before the red run on the branch, or its parent's run is one that counts as neither, or the red run tested several commits pushed together, the build cop can't judge one commit alone. It reverts nothing for that run, and its summary says so. The CI workflow's runs, which hold the same commits, are judged as usual.

For each branch, the build cop judges the per-push workflow's runs first. When their step acts on GitHub, by running failed jobs again or reverting a commit, that is the branch's step, and the CI workflow's red run waits for a later run of the build cop. When their step doesn't act on GitHub, because the per-push workflow is green on the branch, a run waits, the red run is left to the CI workflow, or the build cop only reports the run, the build cop judges the CI workflow's runs as well. After a revert it pushes with the run's token, it starts both workflows on the branch, so that the next push's run has a run of its parent to compare with. GitHub starts them after a revert pushed with a [GitHub App](#github-app)'s token. After a commit that Cutter's release workflow pushes, such as the one that records a release, the release workflow starts both, when the name is in [the settings file](#the-settings-file). It can't read the build cop's input, so with the name only there, the first push after each release is left to the CI workflow: [The per-push workflow](release.md#the-per-push-workflow).

With `revert: true`, a report fails the run when it leaves its branch red, and a branch is left red only when none of its steps in the run acts on GitHub to put it right. Running failed jobs again, pushing a revert, and pushing a `bisect/` branch act. A report and a wait don't. So a report for the per-push workflow's red run, followed by a revert of the CI workflow's red run on the same branch, doesn't fail the run, and the summary's line for the report keeps its reason without saying that the branch stays red. A report for each workflow's red run fails it, and so does a report followed by a step that waits or does nothing.

List both workflows in your calling workflow's `workflow_run` trigger. GitHub runs the build cop when either of them completes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
on:
  workflow_run:
    workflows: [CI, Per-push]
    types: [completed]
```
<!-- SPDX-SnippetEnd -->

### Watching the runs it started

GitHub runs the build cop through `workflow_run` when a CI run for a push ends, and when a rerun of such a run's failed jobs ends, whoever ran them again. When a run that the run's token started with `workflow_dispatch` ends, GitHub doesn't send a `workflow_run` event, and doesn't send one when a rerun of such a run ends either. The build cop starts such runs after a revert it pushes with the run's token, on the tip of a branch that holds a revert and has no run, and on each `bisect/` branch, where it bisects or tries the commit before, and Cutter's release workflow starts such runs after each commit it pushes with the run's token.

With `revert: true` and `watch: true`, each run of the build cop has a second job, `watch`, which starts once the `build-cop` job has ended:

1. It lists the runs of your CI workflow, and of your per-push workflow when you follow one, that the run's token started with `workflow_dispatch` in the last 6 hours (and the last `days` days, when that is shorter), on a branch the build cop guards or a `bisect/` branch, and that are queued or in progress.
2. It asks GitHub about each of them once a minute.
3. When one has ended, it starts your build cop workflow again with `workflow_dispatch`, on the branch or tag that the build cop's run is for, not the ended run's. For a build cop run that `workflow_run` or `schedule` started, that is your default branch.

The run it starts takes the next step, and that run's `watch` waits for the run that step started. When no such run is queued or in progress, the watch doesn't start anything, and its summary says so.

When GitHub answers one of the watch's requests with a status of 5xx or 429, or doesn't answer, the watch makes the request again a minute later, within its 50 minutes. When it still can't read the runs or the settings file then, or can't start your build cop workflow, it warns, and the build cop's schedule runs it again, as [When a run fails](#when-a-run-fails) says.

A watch waits 50 minutes at most. When none of its runs has ended by then, it starts your build cop workflow anyway, and that run's watch waits on. No watch waits for a run that GitHub created more than 6 hours ago: a run that never ends, such as one queued for a runner that doesn't exist, would otherwise keep the chain of watches going, with a runner busy each hour, and a run queued that long ends the chain. The build cop learns the end of such a run, even one that ran that long on a self-hosted runner, at the schedule's pace. One watch waits at a time in a repository: a newer run's `watch` job cancels the one waiting, and lists the runs again.

Your build cop workflow needs `workflow_dispatch:` in its `on:` for the watch. Without it, GitHub refuses to start the workflow with a status of 4xx. The `watch` job then fails with GitHub's answer and says that a later run gets the same answer until you put your setup right, and does so in each run until you add the trigger, as [When a run fails](#when-a-run-fails) says.

### What Microsoft answers about WinGet

In a project whose [settings file](release.md#the-settings-file) has a `winget`, each run with `revert: true` also reads what Microsoft says of the versions that the [WinGet workflow](winget.md) proposed, once it has taken its steps. It files, updates, and closes the issues of those releases. Where Microsoft's check failed for a reason that may pass, it runs the `winget` job of the release's CI run again: [What Microsoft answers](winget.md#what-microsoft-answers).

That job turns up as another attempt of an old, green CI run. The build cop still counts that run as passed, and starts it only while no guarded branch is red and no run of your CI workflow goes on. A request that fails here gets a warning, and changes nothing about the run's status or its `action` output.

## What it never reverts

- A commit that is itself a revert: one whose subject starts with `Revert "`, or with `revert:` or `revert(SCOPE):`, with or without a `!` before the colon.
- A record commit from Cutter's release workflow, `chore: record vX.Y.Z in the changelog`, or, for a package of several, with the package's tag prefix before the `v`, as in `chore: record invoice/v0.4.0 in the changelog`.
- A version commit from Cutter's release workflow, `chore: write vX.Y.Z into the version files`, or, for packages, the tags of each, as in `chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files`. Reverting it brings it back: the next passing run finds that the declared files don't state the version it previews, and writes the commit again. The report says a person puts the cause right, in the `version-files` declarations or in what the version broke, such as a lockfile that a locked install refuses.
- A commit whose message has the line `This reverts commit SHA.`, for any commit, whatever its subject. It may be a revert with a subject that a person rewrote, and reverting it would bring back the change it reverted. The build cop goes by the line alone: it doesn't ask git or fetch anything, and it reports the commit as a possible revert, even when the line only mentions the commit.
- A merge commit.
- A commit whose revert conflicts with the branch as it stands, unless the build cop can make [a revert beside later lines](#a-revert-beside-later-lines). The report lists the files that conflict.
- Without a [GitHub App](#github-app), a commit that changes a file in `.github/workflows/`, when GitHub refuses the push of its revert. The build cop pushes the revert with the run's token, and in a public repository GitHub takes the push when each workflow file, as the revert leaves it, is at the tip of some branch, as a file that a release branch still has. Otherwise it refuses, and with an App the build cop then pushes with the App's token. GitHub lists at most 3,000 files of a commit, and its list doesn't say when it left files out. A commit with 3,000 files or more, none of them in `.github/workflows/`, may change a workflow file that the list lacks, so the build cop treats it as one that does.

For each of these, the run reports the commit and the reason, and fails, so the failed run shows in your Actions tab, or, with issues, files an issue and succeeds, as [Issues for a person](#issues-for-a-person) says. The branch stays red until a person fixes or reverts it, unless another step of the run puts it right, as [A per-push workflow](#a-per-push-workflow) says. With `revert: false`, the run reports the same, and succeeds.

The same limit applies to bisecting. When a commit in the batch, or one on the branch after it, changes a workflow file, or has 3,000 files or more and so may change one, a `bisect/` branch at a commit before it can hold a workflow file that no branch's tip has. The build cop asks GitHub for the branch with the run's token. When GitHub refuses it with a status of 403, the build cop makes it with the [GitHub App](#github-app)'s token, and without an App it reports the batch instead of bisecting it. For a run that tested one commit, it asks for the branch at the commit before in the same way, and where GitHub refuses it and you gave no App, it goes on without that try.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `ci-workflow` | string | `ci.yml` | The file name, in `.github/workflows/`, of the CI workflow the build cop follows. |
| `per-push-workflow` | string | empty | The file name, in `.github/workflows/`, of a workflow that gives each push a separate run, which the build cop judges first, as [A per-push workflow](#a-per-push-workflow) describes. Empty means none. Not read when [the settings file](#the-settings-file) has a `build-cop` key. The release workflow can't read this input, and starts the per-push workflow only when the settings file has its name: [The per-push workflow](release.md#the-per-push-workflow). |
| `branches` | string | empty | The branches it guards, separated by spaces, such as `main release/*`. `*` matches any characters but `/`. Empty means trunk, by [the name you give it](release.md#trunk-and-stable), and `release/*`. A list you give counts as you write it, so put that name in it. Not read when [the settings file](#the-settings-file) has a `build-cop` key. |
| `revert` | boolean | `false` | Whether it pushes reverts and `bisect/` branches. With `false`, every run reports what it would do and doesn't change anything. |
| `watch` | boolean | `false` | With `revert: true`, whether a second job waits for each CI run that the run's token started with `workflow_dispatch` to end, and then starts your build cop workflow again, as [Watching the runs it started](#watching-the-runs-it-started) describes. It needs `workflow_dispatch` in your build cop workflow's `on:`. |
| `days` | number | `3` | How far back it reads CI runs: a decimal number above 0 and at most 400, such as `3`, `0.5`, or `1e2`, with at most 20 digits on each side of the point and at most 2 in an exponent. Any other value stops the run before it reads anything, and its summary says so: a number outside that range, no finite number, or a form such as `0x10` or `1_0`. Not read when [the settings file](#the-settings-file) has a `build-cop` key. |
| `app-id` | string | empty | The ID, or client ID, of the GitHub App whose private key is the `app-private-key` secret, as [GitHub App](#github-app) describes. Empty means no App. |
| `app-environment` | string | empty | The name of the environment of your repository that holds the `app-private-key` secret, as [Keep the key in an environment](#keep-the-key-in-an-environment) describes. Empty means none. |

Start with `revert: false`, read a few runs' summaries, and then set it to `true`.

### The settings file

`.config/cutter.yml`, at your repository's root, holds three of the inputs under a `build-cop` key: `branches`, `per-push-workflow`, and `days`, which are the keys' names too. The same file holds the release and version workflows' settings, as [The settings file](release.md#the-settings-file) describes, and the release workflow reads `per-push-workflow` too, to start that workflow after each commit it pushes: [The per-push workflow](release.md#the-per-push-workflow). Each key takes what its input takes, except that `branches` is a list, one item for each pattern, where the input is text with a space between patterns, and `days` is a YAML number:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
build-cop:
  branches: [main, release/*]
  per-push-workflow: per-push.yml
  days: 3
```
<!-- SPDX-SnippetEnd -->

The `trunk` key, beside `build-cop`, holds the name of your trunk: [`trunk` and `stable`](release.md#trunk-and-stable). A list in `branches` counts as you write it, so a list has to hold that name too. Without `branches`, the build cop guards trunk by its name, and `release/*`.

When you leave out `branches`, both in the file and as an input, and GitHub has no branch of trunk's name, as when the name is mistyped or the branch was renamed, the build cop doesn't take a step on any branch. It stops as for a file it can't use, with this error: `GitHub has no branch trunk, which Cutter takes for your mainline branch, so the build cop reverts nothing: give that branch's name as trunk in .config/cutter.yml, such as trunk: main`. When the branch that GitHub doesn't have is `main`, the error ends at `.config/cutter.yml`, without the example. With a list, the build cop doesn't look for trunk, and guards the branches in the list.

The `build-cop` job and the `watch` job each read the file through GitHub's API, at the commit the run is for, before they ask GitHub anything else. GitHub runs a `schedule` or `workflow_run` workflow from the newest commit on your default branch, so such a run takes its settings from that commit's file. When the commit has the file:

- When the file has a `build-cop` key, the build cop takes `branches`, `per-push-workflow`, and `days` from it, and ignores those three inputs, whatever you give them. GitHub hands a called workflow an input's default when the caller gives none, so the build cop can't tell an input you gave from its default, and says nothing of one.
- A key the `build-cop` mapping lacks gets the default in [Inputs](#inputs), not the input's value.
- When the file has no `build-cop` key, such as a file that holds only the release settings, the build cop uses its inputs, as if there were no file.
- `ci-workflow`, `revert`, `watch`, `app-id`, `app-environment`, and the secret stay inputs.

Without the file, or with a file that has no `build-cop` key, the three inputs work as [Inputs](#inputs) says.

The build cop can't use a file that the release workflow couldn't use, as [The settings file](release.md#the-settings-file) lists, or one in which:

- `build-cop` isn't a mapping, or has a key other than `branches`, `per-push-workflow`, and `days`;
- `branches` isn't a list, or has an item that isn't a string, is empty, or has a space, a tab, or a line break in it;
- `per-push-workflow` isn't a string;
- `days` isn't a number above 0 and at most 400. A `days` of `"3"` in quotes is text, and the build cop refuses it.

The `build-cop` job stops such a file as it stops a `days` input it can't read: before it takes a step, with an error that gives the key's path, such as `Cutter can't use .config/cutter.yml at 4f2a9c1: build-cop.days is not a number above 0 and at most 400`. With `revert: true`, it files the `build-cop setup` issue and succeeds, and with `revert: false` it fails. The `watch` job writes the same error and doesn't file an issue: [When a run fails](#when-a-run-fails). Cutter publishes a JSON Schema of the file, `schema/cutter.schema.json`, which [The settings file](release.md#the-settings-file) describes.

## GitHub App

The build cop asks GitHub for every push and every `bisect/` branch with the run's token. In a public repository, GitHub takes one when each workflow file at its commit is at the tip of some branch, with the same path and content, and refuses it otherwise. In a private repository, the build cop asks in the same way. So GitHub can refuse the run's token two steps:

- **The revert of a commit that changes a workflow file,** when no branch's tip has the file as the revert leaves it. Without an App, the build cop leaves the commit to you.
- **A `bisect/` branch at a commit before one that changes a workflow file,** when no branch's tip has the older file. Without an App, the build cop leaves a batch to you, and reverts a run's one commit without trying the commit before.

To see whether a commit has such a file, run the command in [the release workflow's reference](release.md#a-github-app). For a revert, run it for the parent of the commit you would revert.

To have the build cop take these steps itself, give it a [GitHub App](https://docs.github.com/en/apps/creating-github-apps/about-creating-github-apps/about-creating-github-apps) installed on your repository alone, with the repository permissions Contents and Workflows, both read and write. Cutter mints a token from the App in its job, asks for those two permissions and no more, and uses it only for those two steps, once GitHub has refused the run's token.

| Name | Kind | What it is |
| - | - | - |
| `app-id` | input, string | The App's ID, or its client ID. Empty, the default, means no App. |
| `app-private-key` | secret | The App's private key: the whole PEM file GitHub gave you for it. |
| `app-environment` | input, string | The name of the environment that holds the key. Empty, the default, means none. |

The build cop takes a step with the App's token only once GitHub has refused the run's token that step: the push of a revert that changes or may change a workflow file, or a `bisect/` branch at a commit before one on the branch that changes or may change one. GitHub's refusal of any other push or branch comes from your setup, such as a rule or a missing permission, and the build cop reports it and leaves the App alone. For either step, it first mints a token of the App's installation on your repository, for that repository alone. It mints at most one token in a run, and a run that takes neither step mints none, so with `revert: false` it never mints one. As soon as it mints the token, it writes the workflow command `::add-mask::` and the token to standard output, so that GitHub's runner hides the token in the rest of the job's log. The token expires an hour after it is minted. Every other request and push uses the run's token, deleting a `bisect/` branch and starting your CI workflow on it among them.

GitHub starts the workflows that run on a push for a push made with the App's token, as for a person's push, and that includes a `bisect/` branch the App's token creates. Your CI workflow doesn't run there, since it runs on pushes to `bisect/**` branches only when started with `workflow_dispatch`, as [What it needs from your CI](#what-it-needs-from-your-ci) says, but a workflow of yours that runs on a push to any branch does.

A run stops before it reads anything, and its summary says why, when you give `app-id` without `app-private-key`, `app-private-key` without `app-id`, or a key that isn't an RSA private key in PEM form. With `revert: true`, it files the `build-cop setup` issue and succeeds, as [When a run fails](#when-a-run-fails) says, and with `revert: false` it fails. When GitHub answers a request for the token with a status of 4xx, as it does for an App that isn't installed on your repository, the run fails with GitHub's status and the request GitHub refused, and says that a later run gets the same answer until you put your setup right, as [When a run fails](#when-a-run-fails) says. Each run that needs the token fails again until you install the App. A run that needs it to try the commit before runs the failed jobs again, or reverts the commit, without that try first. When GitHub answers with a status of 5xx or doesn't answer, the run writes the same as a warning, doesn't push, and succeeds, and its next run asks again.

The release workflow takes the same three, for its tags, branches, and pushes that GitHub refuses the run's token: [A GitHub App](release.md#a-github-app). One App, installed on your repository, serves both.

Without the App, nothing about the build cop is stored: it uses only the token GitHub gives each run. With it, anyone who obtains the private key can push to your repository and change its workflows. Kept as a repository or organization secret, the key can be read by every workflow in your repository. Weigh that before you add one, and consider [keeping it in an environment](#keep-the-key-in-an-environment): [Tokens and permissions](../explanation/security.md).

### Keep the key in an environment

A secret of an environment is available only to the jobs that reference that environment. The build cop's job references the environment that `app-environment` holds, and no other job of Cutter's does, so with the key in that environment alone, none of your other workflows' jobs can read it. A job of yours that references the same environment can read it too, unless GitHub refuses to run that job under the environment's rules, such as a deployment branch rule.

1. Open **Settings**, **Environments** in your repository, create an environment such as `build-cop`, and add the key as one of its secrets, such as `BUILD_COP_APP_PRIVATE_KEY`. Delete any repository or organization secret that holds the key. GitHub also creates an environment that doesn't exist yet, with no secrets, the first time a job references it.
2. Pass `app-environment`, and pass the secret by name. Your calling job can't reference an environment itself, and passing a secret by name works even when the secret exists only in an environment:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      revert: true
      app-id: ${{ vars.BUILD_COP_APP_ID }}
      app-environment: build-cop
    secrets:
      app-private-key: ${{ secrets.BUILD_COP_APP_PRIVATE_KEY }}
```
<!-- SPDX-SnippetEnd -->

The build cop's job references the environment in every run, with the option `deployment: false`, so GitHub doesn't create a deployment for it and your repository's Deployments list stays as it was. With an empty `app-environment`, the job doesn't reference an environment.

Limits to know before you use it:

- **Protection rules apply to every run.** A wait timer or a required reviewer on the environment still applies to the build cop's job, with `deployment: false` too. Each run, including each run with `revert: false`, would then wait for the timer or an approval, and the build cop's runs queue behind it, so leave both off. A deployment branch or tag rule is matched against the ref of the run that calls the build cop, which is your default branch for a `schedule` or `workflow_run` run.
- **A custom deployment protection rule fails the job.** GitHub fails a job with `deployment: false` at once when its environment has such a rule, which a GitHub App provides, since the rule works only on a deployment: [Control deployments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/control-deployments). Leave such rules off the environment.
- **A secret of the environment takes precedence.** When a repository or organization secret has the same name, the build cop's job receives the environment's value.
- **Your plan limits environments.** On GitHub Free, environment secrets are available only in public repositories, and on Free, Pro, and Team, required reviewers and wait timers are available only for public repositories, as GitHub's [Deployments and environments](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments) says.

## Outputs

A run takes a step for each branch it guards, and two for a branch whose per-push workflow's step doesn't act on GitHub, as [A per-push workflow](#a-per-push-workflow) describes. A step acts on GitHub when it runs failed jobs again, pushes a revert or a `bisect/` branch, or deletes `bisect/` branches once it has judged a commit. Stopping the tries that a green branch no longer needs doesn't count. With `revert: false`, a step that would act counts as acting. The outputs come from the first step that acts on GitHub, and when no step does, from the first step whose `action` isn't `none`. When every step is `none`, `action` is `none`, and `commit` and `run` are empty. So a per-push report and a revert of the CI workflow's red run in one run give `action` `revert`.

| Output | Holds |
| - | - |
| `action` | What that step did: `none`, `rerun`, `bisect`, `revert`, or `report`. A step that runs failed jobs again and tries the commit before is a `rerun`. |
| `commit` | The commit that step reverted or reported, or empty. |
| `run` | The ID of the failed run that step acted on, or empty. |

## When a run fails

A run fails when a person has to put something right, and otherwise succeeds. When a later run decides the same step again from GitHub's answers, the run writes a warning, says in its summary what the next run does, and succeeds. A warning shows on the run's page as an annotation, and nobody has to open the run for the build cop to carry on.

With `revert: true`, a run files an issue in your repository instead of failing, for each row whose cell begins "Files an issue", and succeeds, as [Issues for a person](#issues-for-a-person) describes. It fails when it can't file the issue.

| What stopped the step | What the run does |
| - | - |
| A report that leaves a branch red for a person, such as a commit the build cop [never reverts](#what-it-never-reverts), a batch it can't bisect, a run that stays red after its reruns, a failure that no trial shows, a commit whose reruns, or those of [the commit before](#trying-the-commit-before), GitHub keeps canceling, a job that [passed in no earlier run](#a-job-that-didnt-run-in-the-last-passing-run), or [a failure from outside the repository](#a-failure-from-outside-the-repository), with `revert: true` | Files an issue, or fails, with an error annotation for each report. With `revert: false`, it succeeds. |
| GitHub refused a push of a revert, or answered its request with a status of 401, 403, or 404 | Files an issue, or fails. The next run would push the same revert and be refused again. |
| Another push reached the branch before a revert | Warns, and succeeds. The next run decides again on the branch's tip as it stands. With `revert: true`, it files an issue too, since the revert didn't happen. |
| git failed to push a revert and GitHub gave no refusal | Warns, and succeeds. The next run decides again on the branch's tip as it stands. |
| GitHub failed to start CI after a revert, on the tip of a branch that holds one, or on a `bisect/` branch, with a status of 5xx or no answer | Warns, and succeeds. The revert is on its branch, and the next CI run there tests it. The next run of the build cop starts CI again on a `bisect/` branch, and on a tip that still has no run while the failed run is the branch's newest finished one. |
| GitHub answered a request that every run makes with a status of 4xx, or answered git's fetch of your repository with 401, 403, or 404, as [A 4xx answer that every run gets](#a-4xx-answer-that-every-run-gets) lists, in the `build-cop` job or the `watch` job | Files an issue, or fails, with an error annotation that holds GitHub's status and the request and says that a later run gets the same answer until you put your setup right. The summary says the same. When it is a start of CI after a revert, the revert stays on its branch and the `action` output says `revert`. Otherwise `action` is `none`. |
| GitHub refused the `bisect/` branch at the commit before a run's one commit, or the start of the workflow there | Runs the failed jobs again, or reverts the commit without that try, as [Trying the commit before](#trying-the-commit-before) says, and succeeds. When GitHub refused the [GitHub App](#github-app) for the branch, the run also files an issue, or fails, since every run that needs the App gets the same answer. |
| GitHub failed to start that try, with a status of 5xx or no answer, or to stop a try the build cop no longer needs | Warns, and succeeds. A later run asks again. |
| Any other request to GitHub failed or GitHub refused it, as a status of 5xx, no answer, or a 4xx to a request outside that list does, or a git command failed for another cause, as a `git fetch` does that GitHub answered with a status of 5xx, a timeout, or a network failure | Warns with GitHub's or git's message, says in its summary that the next run decides again from GitHub's answers, writes `none` as `action`, and succeeds. |
| The `watch` job's request to GitHub failed, in the same ways. It makes the request again within its 50 minutes where the failure may pass, as [Watching the runs it started](#watching-the-runs-it-started) says | Warns with GitHub's message, says in its summary that the build cop's schedule runs it again, and succeeds. A missing token fails it. A `days` input that isn't a number above 0 and at most 400, a [settings file](#the-settings-file) Cutter can't use, or [a trunk that GitHub has no branch of](#the-settings-file), writes the same error annotation as the `build-cop` job and doesn't file an issue, since that job files the one issue for it, as the next row says: with `revert: true` the `watch` job succeeds. |
| A `days` input that isn't a number above 0 and at most 400, a [settings file](#the-settings-file) Cutter can't use, [a trunk that GitHub has no branch of](#the-settings-file), an `app-id` without its key or a key without its ID, or a key that isn't an RSA private key, in the `build-cop` job, or a runner whose git is older than 2.40, as [Git on the runner](#git-on-the-runner) says | Files an issue, or fails, before it takes a step, with an error annotation that says what is wrong. No later run changes it until you put your setup right. |
| No token | Fails before it asks GitHub for anything, and doesn't file an issue, since it has no token to file one with. Your calling job passes the token, so this means the workflow's setup is wrong. |

### Issues for a person

With `revert: true`, a run that leaves work for a person files an issue in your repository, so that you hear of it without opening the run, and succeeds:

| What the run left | The issue | Cutter closes it when |
| - | - | - |
| A branch it leaves red for a person, as a report in [When a run fails](#when-a-run-fails) does, a revert GitHub refused, or a revert another push beat | One for each branch, titled ``The build cop can't put `trunk` right`` for `trunk`, with the branch's name as code so that it doesn't mention anyone or link anything. | The branch is green or holds a revert of the commit that broke it. The issue stays open while the build cop runs failed jobs again, bisects, or waits for a run, so while one failure lasts you hear of it once, not for each push. |
| A refusal of a request that every run makes, or of git's fetch, as [A 4xx answer that every run gets](#a-4xx-answer-that-every-run-gets) lists, or a stop in your setup before the run takes a step, as [When a run fails](#when-a-run-fails) lists, in the `build-cop` job | One, titled `The build cop's setup stops every run`, which says what to change. | A run gets past the stop and those requests. |
| A refusal in the `watch` job | One, titled `The build cop's watch stops every run`. | A watch starts your build cop workflow. A watch that finds no run to watch doesn't start anything, so it leaves the issue open. |

Each issue says what happened, as the run's messages say it, what the build cop tried, and what to do, and links the run that last updated it. A later run updates the open issue for the same problem rather than filing another. Each has the label `cutter`, which GitHub creates with the first issue, and its body starts with a hidden line that holds its problem's key: a later run finds the issue by both, and by its author, `github-actions[bot]`, so keep the label and that line. A closed issue stays closed, and the same problem later gets a new issue.

Cutter closes an issue only when a later run finds its problem gone. With `revert: false` the build cop doesn't file or close an issue, and with `watch: false` the `watch` job doesn't run, so after you turn either off, an issue of Cutter's that is open stays open until you close it.

The run's messages don't hold a token or a key, and the issue shows them as code, so a name in them, such as a file's path with an `@` in it, mentions nobody.

When GitHub refuses to list or file the issues, as it does without `issues: write` or with issues turned off in your repository's settings, a run with something to file fails, and one with nothing to file warns. When GitHub answers that the token may not use the repository's issues, or that they are turned off, as a 401, 403, 404, or 410 does, the message says to grant `issues: write` and to turn issues on. For any other failure, such as a 5xx or no answer, the message holds GitHub's alone. With `revert: false`, the build cop doesn't file or close an issue.

In a project that publishes to WinGet, a run also files the issue of a release that waits for a person there: [What Microsoft answers](winget.md#what-microsoft-answers).

### A 4xx answer that every run gets

A run fails when GitHub answers one of these requests with a status of 4xx, other than 408 and 429, which mean the request may succeed on another try, and a 403 that GitHub marks as a rate limit with an `x-ratelimit-remaining` of 0 or a `retry-after` header, which clears with time. GitHub can also answer a secondary rate limit with a 403 that has neither header, which the build cop can't tell from a refusal, so the run fails for it, or files the `build-cop setup` issue and succeeds, and its next run asks again, which closes the issue once the request passes. Your next run would make the same request and get the same answer until you change your setup, and a warning that nobody opens would leave the branch red or the feature off:

| Request | Why every run gets the same answer |
| - | - |
| Finding the GitHub App's installation on your repository, and asking for its token | The App isn't installed on your repository, or GitHub refuses its key or its permissions. |
| Listing the runs of your CI workflow or your per-push workflow | An input holds a file name that isn't a workflow of your repository, or the run's token may not read runs. |
| Starting a workflow after a revert, on a `bisect/` branch of a batch, or for the watch | The workflow has no `workflow_dispatch` trigger, its file is missing, or the run's token lacks `actions: write`. |
| Running a run's failed jobs, or one of its jobs, again, for a status of 401 or 403 | The run's token lacks `actions: write`. |
| Creating a `bisect/` branch to bisect a batch | The run's token lacks `contents: write`, or a rule stops the branch. A refusal of a branch at a commit before one that changes a workflow file isn't in this list: [GitHub App](#github-app) says what the build cop does then. |
| Fetching your repository with git, to make a revert or to check whether a commit is one, for a status of 401, 403, or 404 | The run's token may not read your repository, as when the permissions of the job that calls the build cop lack `contents`. |

Git tells the build cop the status of a fetch and nothing else of GitHub's answer, so a fetch that GitHub answers with 403 fails the run even when the 403 is a rate limit, and the next run asks again. A fetch that GitHub answers with a status of 5xx, 408, or 429, that times out, or that fails to reach GitHub only warns.

A 4xx answer to any other request, such as reading a run's attempts or jobs, comparing commits, or deleting a `bisect/` branch, only warns, and so does a 4xx other than 401 and 403 to running jobs again. Those answers can come from a run or a branch that changed after the build cop listed it, so a later run decides again from GitHub's answers. A timeout, a network failure, and a status of 5xx warn for every request.

## Permissions

| Permission | Why |
| - | - |
| `contents: write` | To push a revert, and to push and delete `bisect/` branches. With `revert: false`, `contents: read` is enough: the build cop then only reads commits and branches, and clones the repository. |
| `actions: write` | To run jobs again, start your CI workflow, and stop a try it no longer needs. With `watch: true`, it also lets the build cop start your build cop workflow. With `revert: false`, `actions: read` is enough: the build cop then only reads your CI runs and their jobs. |
| `issues: write` | To file, update, and close the issues in which Cutter says what a run left for you: [Issues for a person](#issues-for-a-person). With `revert: false`, leave it out: the build cop doesn't file an issue. |

With `revert: false`, the build cop doesn't push, create, start, or file anything, so grant `contents: read` and `actions: read`. When you set `revert: true`, raise both to `write`, and grant `issues: write`, in the same change. With `read`, GitHub refuses the push of a revert, and the run fails: [When a run fails](#when-a-run-fails). A branch rule or ruleset on a branch it guards has to let `github-actions[bot]` push as well: [Let Cutter push to trunk](README.md#let-cutter-push-to-trunk). What your repository's or organization's default workflow permissions mean for these two: [Default workflow permissions](README.md#default-workflow-permissions).

## Git on the runner

The build cop needs git 2.40 or later on its runner. It runs `git merge-tree` with the `--merge-base` option to tell whether a commit undoes another, as [How the build cop tells a revert](#how-the-build-cop-tells-a-revert) describes, and to revert a commit when `git revert` conflicts, as [A revert beside later lines](#a-revert-beside-later-lines) describes. The `ubuntu-24.04` runners that `build-cop.yml` runs on have it.

When a run has to judge whether a commit reverts a commit the run tested, because the commit's message has the line `This reverts commit SHA.` with that commit's SHA, or `git revert` of a commit conflicts, and the runner's git is older, git refuses the option and the run stops. It files the `build-cop setup` issue and succeeds, or, with `revert: false`, fails, and its `action` output is `none`, and its summary and error say that the build cop needs git 2.40 or later. It doesn't guess whether the commit is a revert, and it doesn't say that running it again helps: another run stops the same way until the runner's git is newer. A run that meets neither doesn't use the option.

## What it needs from your CI

- The workflow runs on every push to the branches the build cop guards, and can be started with `workflow_dispatch`. Its runs for tags are releases, and the build cop leaves them alone.
- It has no `cancel-in-progress: true` for runs on those branches, so GitHub never cancels a run in progress there. When pushes come faster than runs, one run waits, and when a newer push queues another, GitHub cancels the waiting run and the newer one takes its place, which is how GitHub treats a `concurrency` group without `cancel-in-progress` on those branches. Each run then tests a batch of commits, and the build cop bisects a failed batch.
- A rerun of a run's failed jobs, and a run started with `workflow_dispatch`, each have a separate concurrency group. See [A concurrency group for reruns and started runs](#a-concurrency-group-for-reruns-and-started-runs).
- It runs on pushes to `bisect/**` branches only when started with `workflow_dispatch`, so a `bisect/` branch doesn't start a second run.
- Its job names stay the same from run to run. The build cop judges a commit by the names of the jobs that failed.
- Its jobs run on `bisect/` branches as they do on the branches the build cop guards. When a job that your workflow leaves out there fails, such as one whose environment takes only trunk, the build cop can't find the commit of a batch that broke it, and reports the run. [Bisecting a batch](#bisecting-a-batch) says so. Let a job that runs only when certain files change run in every run that `workflow_dispatch` started, by adding `github.event_name == 'workflow_dispatch' ||` in front of the condition in its `if:`.

[Getting started](../getting-started.md) shows a CI workflow that does all six.

Two settings let the build cop find more commits by itself:

- **`fail-fast: false`** under a matrix's `strategy:`. Every job of the matrix then passes or fails, where by default GitHub cancels the others once one fails.
- **`timeout-minutes` on the step that may hang,** lower than the job's. A step that runs past its limit fails its job, so the build cop can revert the commit that made it hang. GitHub cancels a job that runs past the job's limit, and the build cop doesn't blame a commit for it.

### What it needs from a per-push workflow

- The workflow runs on every push to the branches the build cop guards, and can be started with `workflow_dispatch`.
- Every push gets a run that no other push cancels or replaces: a `concurrency` group named for the commit does that. A rerun of a run's failed jobs and a run started with `workflow_dispatch` each have a separate group, as for your CI workflow.
- It holds what can give a verdict in minutes, such as lint and unit tests, and leaves the rest to your CI workflow. GitHub ends a run, and the build cop judges it, only when its slowest job ends.

[Follow a per-push workflow](../how-to/build-cop.md#follow-a-per-push-workflow) shows one.

### A concurrency group for reruns and started runs

Without a separate group, a rerun of a run's failed jobs and a run started with `workflow_dispatch` share their branch's group with its pushes. They wait behind the run in progress, and a newer push replaces them while they wait. A replaced rerun ends `cancelled` and doesn't run again, and its run's conclusion then no longer shows the failure it reran. A replaced started run ends `cancelled` too, so a run the build cop starts after a revert may never finish.

Give both a separate group:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
concurrency:
  group: ci-${{ github.ref }}${{ (github.event_name == 'workflow_dispatch' || github.run_attempt != '1') && format('-{0}-{1}', github.run_id, github.run_attempt) || '' }}
  cancel-in-progress: false
```
<!-- SPDX-SnippetEnd -->

| Event | Group | What happens |
| - | - | - |
| A push to a branch | `ci-refs/heads/trunk` | It waits behind the run in progress, and a newer push may replace it while it waits. |
| A rerun of a run's failed jobs | `ci-refs/heads/trunk-RUN_ID-2`, with the run's ID and its attempt | It doesn't wait for the branch's pushes, and no push replaces it. |
| A run started with `workflow_dispatch` | `ci-refs/heads/trunk-RUN_ID-1`, with the run's ID | The same. |

A rerun has `github.run_attempt` 2 or more, so its group differs from its push's, and a started run's group holds that run's ID. Without the group the build cop still judges a run by its latest attempt that ended, as [What a run does](#what-a-run-does) says, but a rerun that a push replaced never runs again, so the build cop runs the failed jobs again, within the limits that [What a run does](#what-a-run-does) gives.

The group doesn't protect a waiting push run. By default, GitHub cancels a run that waits in a group when a newer run queues in it, as GitHub's [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax) says of `concurrency`. GitHub's workflow status badge shows whether a workflow is failing or passing, for your default branch unless its URL has `?branch=`. It reads the newest finished run, and a canceled run reads as failing. So with this group, a badge can say "failing" while no run failed. The build cop passes over a canceled run, as [What a run does](#what-a-run-does) says, so only the badge misleads, not the build cop.

### Testing every push with `queue: max`

The group's `queue` property is `single` by default. GitHub's [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax) says that then "any existing pending job or workflow run in the same group is canceled and replaced". Set `queue: max` in the group to give every push a separate run:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
concurrency:
  group: ci-${{ github.ref }}${{ (github.event_name == 'workflow_dispatch' || github.run_attempt != '1') && format('-{0}-{1}', github.run_id, github.run_attempt) || '' }}
  cancel-in-progress: false
  queue: max
```
<!-- SPDX-SnippetEnd -->

Each choice costs something different:

| | `queue: single` (the default) | `queue: max` |
| - | - | - |
| A push that waits behind a run | A newer push replaces it, so one run tests several commits. | It gets a separate run, up to the limit below. |
| When a run fails | The build cop may bisect the commits the run tested, and a status badge can read failing while no run failed. | It saves the bisection. |
| Cost | One run for a batch. | One CI run for every push. |
| Limit | One run waits. | "Up to 100 jobs or workflow runs can be pending in the concurrency group. When the queue is full, any additional jobs or workflow runs are canceled." |

GitHub says waiting runs go "in first-in-first-out (FIFO) order according to the time each one started waiting on the concurrency group", and that "ordering is not guaranteed". GitHub's [Control the concurrency of workflows and jobs](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency) says "the combination of queue: max and cancel-in-progress: true is not allowed and will result in a workflow validation error", so keep `cancel-in-progress: false`.

## Cost

Each run on a `bisect/` branch takes runners that your other work waits for, so the build cop starts one only for a job that failed twice:

- **A flaky job** that passes when it runs again costs that rerun and nothing more.
- **A job that failed twice** in a run that tested one commit costs one run of your workflow at the commit before, on every kind of runner the workflow uses, and one more run of the commit's failed jobs. The run at the commit before tells a commit that broke the branch from a failure that began outside your repository. The build cop stops it once every failed job has ended there, passed or failed.
- **An order that shows nothing** costs one more run of the commit's failed jobs. That happens when a failed job starts at the commit before only after it started at the commit, as behind a long build.
- **In a bisection**, those are runs on `bisect/` branches, which the build cop stops once every failed job has passed there, and the failed jobs on the branch run again with them. A job that the commit before passed too early runs there again, with the jobs that need it.

While a failure from outside the repository lasts, each look costs one run of the failed jobs at one commit, five or six looks in 24 hours, so that nobody has to watch for the failure's end: [A failure from outside the repository](#a-failure-from-outside-the-repository).

Each run makes a few dozen GitHub API requests. While a branch is red for a job that its last passing run skipped, it makes up to 50 more, one for each earlier run it looks at, or one for each 30 jobs of a run that has more. Bisecting a batch of N commits starts about log₂ N runs of your CI workflow, one for each commit it tries, with one more when the commit it finds is the first or the last of the batch, and runs the failed jobs of each that fails again. GitHub allows a run's token 1,000 API requests per hour in a repository, shared with your other workflows' runs.

When a commit's line `This reverts commit SHA.` holds the SHA of a commit the failed run tested, the build cop fetches both commits and their parents with git, into a clone of the branch that it keeps apart from the clone that makes a revert, to tell whether it is a revert, once for each such pair in a run. It doesn't fetch anything for another SHA, however many lines a message holds. That fetch doesn't make an API request.

One build cop run happens at a time in each repository; another waits, and neither cancels the other.

With `watch: true`, the `watch` job holds a GitHub-hosted runner while a run it watches is queued or in progress, for up to 50 minutes in each run of the build cop, and asks GitHub about each run it watches once a minute. When no such run is going, the job ends once it has checked Cutter out, installed Ruby, and listed the runs.

## Examples

### Report only, at first

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    permissions:
      contents: read
      actions: read
    with:
      revert: false
```
<!-- SPDX-SnippetEnd -->

### Guard trunk only

For a project that doesn't fix older versions, as with empty lists in its [backport policy](release.md#the-backport-policy), `branches` holds the name of your trunk, here `main`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      revert: true
      branches: main
```
<!-- SPDX-SnippetEnd -->

### Follow a per-push workflow too

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      revert: true
      per-push-workflow: per-push.yml
```
<!-- SPDX-SnippetEnd -->

### Revert workflow changes too, with a GitHub App

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
jobs:
  build-cop:
    uses: setdef/Cutter/.github/workflows/build-cop.yml@v2.11.0
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      revert: true
      app-id: ${{ vars.BUILD_COP_APP_ID }}
    secrets:
      app-private-key: ${{ secrets.BUILD_COP_APP_PRIVATE_KEY }}
```
<!-- SPDX-SnippetEnd -->

### Keep the App's key in an environment

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
jobs:
  build-cop:
    uses: setdef/Cutter/.github/workflows/build-cop.yml@v2.11.0
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      revert: true
      app-id: ${{ vars.BUILD_COP_APP_ID }}
      app-environment: build-cop
    secrets:
      app-private-key: ${{ secrets.BUILD_COP_APP_PRIVATE_KEY }}
```
<!-- SPDX-SnippetEnd -->
