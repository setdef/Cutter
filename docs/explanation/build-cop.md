# Why the build cop reverts

When a commit turns trunk red, Cutter's build cop reverts it, without waiting for its author to fix it. This page explains why, how it finds the commit, and what it leaves to you. The inputs and steps are in [the build cop's reference](../reference/build-cop.md).

## A red trunk stops everyone

In [trunk-based development](https://trunkbaseddevelopment.com/), everyone commits to trunk, and trunk is meant to be releasable at every commit. While trunk is red, nobody can tell whether their next commit breaks anything, nothing new can be released, and every push lands on a broken base. The longer it stays red, the more commits pile onto it, and the harder it is to tell which one broke it.

A fix in a later commit takes as long as its author takes to find the cause, write the fix, and wait for CI. A revert takes one commit, and trunk is green again on its next run. The author lands the change again once it works, from their clone, where the revert stays out of everyone else's way.

## Telling a broken commit from a flaky test

A test that fails now and then, for reasons outside the commit, would otherwise get good commits reverted. So the build cop runs a red run's failed jobs once more before it acts. If they pass, it does nothing. If they fail again, either the commit broke them, or something outside your code did, which [the commit before](#telling-a-broken-commit-from-an-outage) tells. It waits for a rerun that is still going, and when a newer push replaced the rerun before it ran, it runs the failed jobs again, up to two times. Each job needs two failures for itself: one that first ran in a rerun, because a job it needs had failed before, has failed only once.

The build cop judges a run it starts on a `bisect/` branch the same way, so a flaky job doesn't point it at the wrong commit of a batch: a commit fails only when its failed jobs fail again.

A job that never got a runner, because GitHub's hosted runners ran out, didn't run any of the commit's code, so the build cop never reverts a commit for it. It runs the failed jobs again until GitHub has a runner for them or a newer run of the branch takes the run's place. After 24 hours, or GitHub's 50 reruns of a run, it reports the run and leaves it to a person. The limit is an age more than a count, because GitHub may take many minutes to give up on a job, so a few attempts can all fall within one shortage of runners.

A job that was canceled doesn't show whether it would have failed. GitHub cancels the rest of a matrix once one of its jobs fails, so a commit that breaks only the Windows job can leave the Linux job canceled beside it. The build cop never blames a commit for the canceled job: it runs the failed jobs again, up to two times, and reports the run when the job is canceled each time. At the commit before, a job of the same matrix that fails is reason enough to spare the commit, so there the build cop looks again for up to 24 hours.

A run that never started, because GitHub couldn't start the workflow, has no jobs, so a rerun has nothing to run again and flakiness can't explain it. A commit that leaves CI unable to start, most often by breaking a workflow file, is as red as one that fails a test, so the build cop reverts it at once, and says in its summary that the run never started.

A flaky test that fails twice in a row still gets a commit reverted. Fix such a test, or set it aside with the reason written down, as soon as you know about it.

## Telling a broken commit from an outage

A test can also fail twice in a row for a reason that no commit made. A dependency gets a security advisory, and the audit job fails from then on. A service your tests reach goes down for an hour. The commit that happened to be tested next looks broken, and reverting it wouldn't make trunk green.

Such a failure turns the commit before red too, although it passed when it was pushed. So the build cop doesn't go by that old pass. Once the commit has failed twice, it runs the commit before again, on a `bisect/` branch, and the commit's failed jobs right after. When a job passes at the commit before and then fails at the commit once more, the commit made the difference, and the build cop reverts it. When the job fails at both, no revert would help, and the build cop reverts nothing.

The order matters. Suppose the commit failed at noon, and the commit before passed at one. An outage that ended at half past twelve would look like a broken commit. If the commit before passed at noon and the commit failed at one, an outage that began at half past twelve would too. A failure on each side of the pass rules both out. The commit's first failure is the one that turned trunk red, so the build cop needs a pass after that, and one more failure from a job that started no earlier than the passing one. When the last two came the other way around, it runs the commit's failed jobs again, and nothing else.

An outage that ends in the few minutes when the last two jobs both run can still mislead the build cop. Waiting for the passing job to end before the commit runs again would close that gap, at the price of leaving trunk red longer for every commit that did break it.

The run at the commit before takes runners that your other work waits for. Starting it beside the first rerun would settle a broken commit sooner, and would spend that run on every flaky test. So the build cop waits for the second failure, and stops the run once the failed jobs have ended there. When one of them failed, it runs that job alone again.

When GitHub has no runner for one of the jobs, or keeps canceling it, the build cop stops after the limits in [the reference](../reference/build-cop.md#trying-the-commit-before), and leaves the commit to a person rather than guess.

An outage can fail one job at every commit while somebody breaks another. The commits then share a failure, and none of them is to blame for it, but one is to blame for the other job. So when the build cop finds nobody to blame for the failed jobs together, it looks at each job alone.

When the failure is outside your code, somebody would have to watch for its end and run CI again. The build cop does that by itself for 24 hours, less and less often, so that a failure that lasts all day costs a handful of runs. Each look runs the failed jobs at one commit. After that a person decides, for example to update the dependency that has the advisory.

## Finding the commit in a batch

When pushes come faster than CI runs, a run tests several commits at once: every commit pushed since the last run, with the newest one checked out. When such a run fails, any of its commits could have broken it.

The build cop finds the first one that fails. It pushes a branch, `bisect/SHA`, at a commit in the middle of the batch, starts your CI there, and judges the commit by the jobs that failed on trunk, after running its failed jobs again. Then it halves the part of the batch that holds the break, and repeats, until one commit is left. A batch of 8 commits takes 3 such runs, and a batch of 30 takes 5. When the commit left is the first or the last of the batch, it takes one run more.

The build cop keeps nothing between its runs, and a run of it doesn't wait for a CI run to end. Each of its runs takes one step: it starts CI on a `bisect/` branch, or finds that run still going and leaves it, or reads its result and starts the next. A bisection of 8 commits takes at least four of its runs: three that start CI, and one that reads the last result and reverts, and two more for each CI run that fails, one to run its failed jobs again and one to read the result. When the commit it finds last ran before its parent passed, it takes one more, to run the commit again.

GitHub doesn't start a workflow when a run that the build cop started ends, so something else has to start the build cop's next run. GitHub starts it on the build cop's schedule, so a bisection takes one step for each scheduled run, and GitHub may start a scheduled run late or skip it.

With `watch: true`, a second job of each build cop run waits for the CI run that its step started, and starts the build cop again once that run ends, so the bisection goes at the pace of your CI. That job waits apart from the build cop's step, so another build cop run doesn't queue behind it.

It reverts that one commit, and leaves the rest of the batch on trunk.

If the commit's parent fails the same jobs too, the break came from before the batch, or from outside your code, such as a service your tests reach. The build cop reverts nothing then, and reports it, as for [an outage](#telling-a-broken-commit-from-an-outage). When the one commit left is the first of the batch, its parent last passed on trunk perhaps long ago, so the build cop tries the parent again.

When the one commit left is the last of the batch, no trial has failed: every commit before it passed, and only the run on trunk says that it broke anything. So the build cop tries it too. If it passes, the failure has ended, or it comes only on trunk, as from a job that releases there. The build cop runs the failed jobs on trunk again to tell the two apart, and reports a failure that comes only there.

A trial says something of a commit only when the jobs that failed on trunk run there. When GitHub skips one, for its `if:` or because a job it needs failed, the build cop can't tell a commit that breaks the job from one that doesn't. Counting the skip as a pass would get a later, innocent commit reverted, so the build cop reports the run instead. When another job failed there, it looks again by itself first, as for [an outage](#telling-a-broken-commit-from-an-outage), since the job may run once that one passes.

## Blaming a commit for a job that rarely runs

Some jobs run only when certain files change, and GitHub counts a run that skipped such a job as passed. Suppose a commit breaks the job without touching those files. The next runs pass, because the job doesn't run in them. Then somebody changes one of the files, and the job fails. The newest commit looks guilty, since the run before it passed, but the job didn't run there either.

So the build cop doesn't go by the run's result alone. It looks for the last run in which the job itself passed, and searches every commit since. A run that skipped the job says nothing about it, for or against. When the build cop finds no run in which the job passed, any commit may have broken it, or it may never have worked, so a person decides.

A job that wasn't there before is another matter. The commit that adds a job, renames it, or adds a version to a matrix is the one that turned trunk red when the job fails, whether the job tests something new or something that was broken all along. So the build cop reverts that commit, and its author lands it again once the job passes.

A commit that breaks a job which rarely runs may be old by the time the build cop finds it, and later commits may have changed the same lines. The build cop then leaves it to you, as it does for any commit whose revert conflicts.

## A workflow that judges each push alone

Bisecting takes a CI run for each half, and a run of the build cop for each step. A second workflow that runs once for every push, with the checks that finish in minutes, shows the commit that broke trunk in its first red run. The build cop judges such a run before a red run of your CI workflow, by the run of the commit's parent: when the parent's run passed, and the commit's fails again after the parent has passed once more, the commit broke trunk, and the build cop reverts it without bisecting. Only for a job that the parent's run skipped does it bisect, as for [a job that rarely runs](#blaming-a-commit-for-a-job-that-rarely-runs).

When the parent's run failed too, the parent may be the commit that broke trunk, so the build cop judges the parent's run first. When the parent's run hasn't finished, the build cop waits for it. A commit pushed together with others has no run of its parent, and neither does the first commit after a revert that the build cop pushed, unless a run of the workflow starts there, which one does after each revert: the build cop starts it, or, for a revert pushed with a GitHub App's token, GitHub does. Cutter's release workflow starts one the same way after each commit it pushes, so the first push after a release has a run of its parent too, when the workflow's name is in [the settings file](../reference/release.md#the-per-push-workflow). The CI workflow's runs judge what the per-push workflow can't.

## What it leaves to you

The build cop reverts only what it can revert safely and push with the token it has:

- **A commit that changes a workflow file, where GitHub refuses the revert.** GitHub refuses the run's token a push that leaves a workflow file as no branch's tip has it, and reverting such a commit changes that file back. The build cop tries the push, and when GitHub refuses it, reverts the commit with a GitHub App's token, or without an App reports the commit.
- **A merge commit,** whose revert needs a choice of parent.
- **A commit whose lines later commits changed,** because its revert would have to choose what to keep of them. A later commit that only added lines beside the commit's, as the next entry in a changelog does, doesn't stop the build cop: it takes the commit's lines out and keeps the later ones, as [A revert beside later lines](../reference/build-cop.md#a-revert-beside-later-lines) describes.
- **A commit whose message has the line `This reverts commit SHA.`,** which may be a revert whose subject a person rewrote. Reverting it would bring back the change it reverted.
- **A revert,** and Cutter's record commits, which nobody should need to undo.
- **Cutter's version commit.** Such a commit writes a release's version into your version files, and only a project without [the cut workflow](../reference/cut.md) needs one on its branch before a release. A revert of it comes back: the next passing run finds that the files don't state the version it previews, and writes the commit again. A person fixes the cause, in the `version-files` declarations or in what the version broke, such as a lockfile that a locked install refuses.

Each of these leaves trunk red. The build cop files an issue in your repository with the reason, or, when GitHub refuses it the issue, its run fails, so you hear of it either way.

## What it costs

- A revert can surprise the commit's author, who finds their change gone from trunk. The revert's message links the failed run, which says why.
- Bisecting a batch starts extra CI runs, on top of trunk's.
- A job that fails twice costs one more CI run, at the commit before, to tell whether the failure began outside your code.
- The build cop runs on a schedule as well as after each CI run, which adds to your Actions usage.
- With `watch: true`, a job holds a runner while each CI run that the build cop started is queued or in progress.
