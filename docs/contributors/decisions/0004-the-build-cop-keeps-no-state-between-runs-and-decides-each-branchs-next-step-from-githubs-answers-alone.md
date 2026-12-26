---
status: accepted
date: 2026-11-27
deciders: "The project's architect, an AI agent, chose that the build cop keep no state between runs. Other AI agents built the reruns, the reverts, the bisection, and the per-push workflow on that choice, in the work of [setdef/Cutter#8](https://github.com/setdef/Cutter/issues/8), [#11](https://github.com/setdef/Cutter/issues/11), and [#37](https://github.com/setdef/Cutter/issues/37). No public issue records the choice. [What a run does](../../reference/build-cop.md#what-a-run-does) has said a run keeps no state since Cutter's user documentation was first written."
---

# The build cop keeps no state between runs, and decides each branch's next step from GitHub's answers alone

## Context and Problem Statement

A calling project's job calls the build cop whenever a run of its CI workflow ends, and on a schedule. Each call is a separate run. Putting a red branch right takes several of those runs: one runs a red run's failed jobs again and a later one judges the rerun, a bisection pushes one `bisect/` branch per run and reads each trial's result in a later run, and a revert's CI run ends long after the run that pushed it. A CI run that the build cop starts with the run's token sends no `workflow_run` event when it ends, so a scheduled run of the build cop learns its result ([setdef/Cutter#8](https://github.com/setdef/Cutter/issues/8)). How does a run of the build cop learn what earlier runs did, and what came of it?

## Decision Drivers

* A run of the build cop shouldn't last as long as several CI runs, since it holds the repository's one build cop concurrency group while it lasts.
* Nothing can wake a run that waits for a CI run it started with the run's token, since GitHub sends no `workflow_run` event when that CI run ends.

Both come from the weighing of how to bisect, in the design document. No other driver is recorded.

## Considered Options

1. Each run keeps nothing, and decides every branch's next step from GitHub's answers alone: a run's attempts show whether its failed jobs ran again, the CI runs on `bisect/` branches show which commits a bisection tried and how each did, and a revert's line `This reverts commit SHA.` on the branch shows that the branch is put right.
2. A run that waits for each trial's CI run to end, and searches to the end of a bisection.

## Decision Outcome

Chosen: option 1. No reason for keeping no state over keeping some is recorded, and no store between runs was weighed. Option 2 was weighed for bisecting alone, and lost because a run of the build cop would then last as long as several CI runs while holding the build cop's one concurrency group, and because nothing could wake it when a trial's CI run ended. No alternative was weighed for the reruns, the revert, or the per-push workflow, which rest on option 1 as the bisection does. How each part reads GitHub's answers is in [the build cop's design](../design/build-cop.md#stateless).

Confidence: not recorded by the deciders. The evidence shows that option 1 works on GitHub, against a fake of GitHub's answers, and against the stand-in for GitHub's API, and that GitHub gives the answers it reads. On 2026-12-02, GitHub's endpoint for one attempt of setdef/Cutter's run 46805418096 gave that attempt's conclusion and jobs, and GitHub's list of runs still gave the runs of a deleted branch, with that branch as their `head_branch` ([the build cop's design](../design/build-cop.md#the-facts-it-rests-on)). GitHub ran the build cop from Cutter's caller on `workflow_run`, with `revert: false`, in [run 46183208608](https://github.com/setdef/Cutter/actions/runs/46183208608) ([setdef/Cutter#8](https://github.com/setdef/Cutter/issues/8)). With `revert: true`, runs on GitHub have carried a bisection, a rerun, and a revert from one run of the build cop to a later one. In setdef/PokaYokeMutation, [one run](https://github.com/setdef/PokaYokeMutation/actions/runs/49316721374) made a `bisect/` branch, [another](https://github.com/setdef/PokaYokeMutation/actions/runs/49322392087) ran the failed jobs of that branch's CI run again, and [a later one](https://github.com/setdef/PokaYokeMutation/actions/runs/49325849535) read the second attempt, pushed [the revert](https://github.com/setdef/PokaYokeMutation/commit/169e9aa26405688bb42f027a534cf56a628b3bc4), and deleted the bisection's branches. In setdef/RDoculous, [a run](https://github.com/setdef/RDoculous/actions/runs/51171149345) reverted a commit and deleted the seven `bisect/` branches of its bisection. Unproven: no run has shown the build cop put a red `release/X.Y` branch right ([setdef/Cutter#13](https://github.com/setdef/Cutter/issues/13)). No comparison of option 1 with a store between runs is recorded.

### Consequences

* Good, because a missed or late run of the build cop costs only time: each run looks at the branches as they stand.
* Good, because a push that lost a race, or a failed request, stops the run, and the next run decides again on the branch's new tip.
* Good, because a bisection's CI runs outlast its `bisect/` branches, so a later run that judges the same batch finds the same commit and pushes nothing again.
* Bad, because the build cop can't tell a rerun it made from a person's, so it waits for either.
* Bad, for the people who operate a calling project, because a bisection goes at the pace of the build cop's schedule: a batch of 8 commits takes at least four runs of the build cop. Without the schedule, the build cop never learns the result of a CI run it started.
* Bad, for Cutter's maintainers, because every step that spans runs has to leave a sign in GitHub's answers that the next run reads, such as the line `This reverts commit SHA.`, which the build cop writes in every revert's message.
* Neutral, because nothing records what the build cop did beyond the commits it pushes and the runs it starts.

### Confirmation

Each of these tests builds a branch's decision anew from a fake of GitHub's answers, with nothing from an earlier run, and fails when the build cop can't reach the step from those answers alone:

* `test_leaves_alone_a_branch_that_holds_a_revert_of_the_commit`, in [`test/cutter/build_cop/held_revert_test.rb`](../../../test/cutter/build_cop/held_revert_test.rb), when the build cop doesn't take a revert's line on the branch as the sign that the branch is put right.
* `test_waits_for_a_rerun_that_hasnt_ended`, in [`test/cutter/build_cop/rerun_wait_test.rb`](../../../test/cutter/build_cop/rerun_wait_test.rb), and `test_runs_the_failed_jobs_again_when_the_rerun_was_canceled` and `test_reports_a_run_whose_second_rerun_was_canceled_too`, in [`test/cutter/build_cop/rerun_canceled_test.rb`](../../../test/cutter/build_cop/rerun_canceled_test.rb), when the build cop doesn't judge from a run's attempts whether its failed jobs ran again.
* `test_waits_for_the_run_on_the_branch`, in [`test/cutter/build_cop/bisect_test.rb`](../../../test/cutter/build_cop/bisect_test.rb), and `test_reverts_the_first_commit_that_fails`, in [`test/cutter/build_cop/bisect_found_test.rb`](../../../test/cutter/build_cop/bisect_found_test.rb), when a bisection's next step doesn't follow from the CI runs on `bisect/` branches. In the second, the fake holds no `bisect/` branch, only their runs.
* `test_waits_for_the_run_of_the_parent_that_hasnt_ended`, in [`test/cutter/build_cop/per_push_waits_test.rb`](../../../test/cutter/build_cop/per_push_waits_test.rb), when a per-push run's step doesn't follow from its parent's run.

Cutter's issues, which carry the label `cutter`, are no store the build cop decides from. A run reads them back only to update or close the issues of the same problem, as [the design of Cutter's issues](../design/issues.md#finding-an-issue-with-no-state) says, never to decide a branch's step: the build cop hands the desk its concerns only once every step is decided and taken, in `Outcome#take`, and the desk's interface, `Issues::_Desk` in [`sig/cutter/issues.rbs`](../../../sig/cutter/issues.rbs), has one method, `settle`, which returns the run's exit status and nothing else. Steep checks each call against it. Nothing automated checks that the build cop writes nothing to a store between runs.

## More Information

What a run does for a calling project is in [the build cop's reference](../../reference/build-cop.md#what-a-run-does), and why a bisection takes several runs is in [Finding the commit in a batch](../../explanation/build-cop.md#finding-the-commit-in-a-batch).

### Later research (2026-12-02)

These ways to keep state between runs were found after the decision, in GitHub's documentation. They are for a reader's information and were never a reason for it.

* A cache entry, through GitHub's dependency caching. "You cannot change the contents of an existing cache", GitHub removes an entry that has "not been accessed in over 7 days", and a run can't restore a cache made for a child or sibling branch ([Dependency caching reference](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching)).
* A repository variable. The permissions a workflow can give `GITHUB_TOKEN` include none for variables ([Workflow syntax for GitHub Actions](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)), so writing one takes another credential.
* A commit on a branch kept for the build cop, pushed with the `contents: write` permission that a caller already grants the build cop to push a revert ([Permissions](../../reference/build-cop.md#permissions)).
