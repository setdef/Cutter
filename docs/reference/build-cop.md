# The build cop

`setdef/Cutter/.github/workflows/build-cop.yml` is a reusable workflow that keeps trunk and your release branches green. When a run fails, it runs the failed jobs again. If they fail again, it finds the commit that broke the branch, and reverts it.

What a person does afterward is in [What to do when trunk is red](../how-to/build-cop.md), and the reasons are in [Why the build cop reverts](../explanation/build-cop.md).

## Calling it

[`cutter init`](cli.md#cutter-init) writes `.github/workflows/build-cop.yml`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Build cop

on:
  workflow_run:
    workflows: [Test and release]
    types: [completed]
  schedule:
    - cron: "11,41 * * * *"
  workflow_dispatch:

permissions: {}

jobs:
  build-cop:
    uses: setdef/Cutter/.github/workflows/build-cop.yml@v3.6.1
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      workflow: release.yml
```
<!-- SPDX-SnippetEnd -->

`workflows:` has your workflow's `name:`, and `workflow` its file name.

GitHub runs it from your default branch, when a run of your workflow ends and on the schedule. It reads [the settings](settings.md) on that branch too. With [`stable` as the default](../how-to/release-1.0.md#choose-your-default-branch), a change to this file or to the settings reaches it with your next release. GitHub may start a scheduled run late, or leave it out, which costs only time.

> [!NOTE]
> GitHub turns scheduled workflows off in a public repository after 60 days without activity. Turn it on again in the **Actions** tab.

## What a run does

A run looks at trunk and at each release branch, those of your [packages](settings.md#packages) such as `invoice/release/1.0` among them, and takes one next step for each. It keeps nothing between runs: everything it decides comes from your runs and your branches. It does nothing about a release branch that you deleted.

Of your runs, it reads those for `push` and `workflow_dispatch` alone ([Events](prepare.md#what-your-workflows-triggers-need)). A failure that only a scheduled run finds is yours to act on.

For a branch whose newest run failed:

1. **It runs the failed jobs again.** If they pass, it's done.
2. **It takes Cutter's commit back,** if the run was to release a version, or if a version that isn't tagged yet has the commit at fault in it. It then starts your workflow on the branch. If that run is green, the version number broke the tests: the build cop files an issue, and Cutter releases nothing until somebody pushes again.
3. **It tries the commit before,** on a branch named `bisect/` and its SHA. If the same jobs fail there too, the cause is outside your repository, or older, and the build cop reverts nothing.
4. **It finds the commit,** if several were pushed since the branch was last green, by trying the one in the middle, then the middle of the half that is left, and so on.
5. **It reverts that commit,** pushes the revert, and starts your workflow on the branch.

On a green branch too, it takes back a commit of Cutter's whose run has ended without a release: [When a version doesn't come out](release.md#when-a-version-doesnt-come-out).

A second job of each run waits for a run that the build cop started, and takes the next step as soon as it ends. It waits 50 minutes at most, and then leaves the rest to another run.

The revert's title is `revert: ` and the commit's. Its message has the line `This reverts commit SHA.`, the jobs that failed, and a link to the run.

### When it blames a commit

The build cop reverts a commit only when it has seen a job, in this order:

1. fail at the commit, twice;
2. pass at the commit before;
3. fail at the commit once more.

So neither a test that fails now and then, nor an outage that began or ended in between, costs you a commit. Two kinds of commit are reverted without the try: one that leaves GitHub unable to start your workflow, and one where GitHub refuses the `bisect/` branch.

A job that the run before didn't have counts as passed there, so a commit that adds a failing job is to blame. For a job that the last green run skipped, the build cop goes back to the run in which the job last passed.

### When a job says nothing

| The job | What the build cop does |
| - | - |
| Never got a runner | Runs it again, for up to 24 hours |
| Was canceled, such as by a failing job of the same matrix, or by its `timeout-minutes` | Runs it again, twice at most |
| Fails at the commit before too | Looks again for 24 hours, less and less often. Once it passes there, the build cop judges the commit again. |
| Is Cutter's `release` job, stopped by a failure of GitHub's | Runs it again, for up to 24 hours |

Then it files an issue. If the run was to release a version, the build cop takes Cutter's commit back, too.

## What it never reverts

It files an issue for these, and leaves them to you:

- a revert, or any commit with the line `This reverts commit SHA.` in its message;
- a merge commit;
- a commit of Cutter's that is tagged;
- a commit whose lines later commits changed. Lines that were only added beside it, as in a changelog, are no problem: the build cop takes the commit's lines out, and keeps the others.
- a commit that changes a workflow, when GitHub refuses the push: [A GitHub App](github-app.md).

## What counts as a revert

When somebody has already reverted the commit that broke the branch, the build cop leaves the branch alone while your tests run. It goes by two things: the line `This reverts commit SHA.`, as `git revert` writes it, and that the commit undoes the whole change. You can edit the rest of the message.

## What your workflow needs

- **It runs on every push** to the branches, and has `workflow_dispatch`.
- **Its runs aren't canceled while they go on.** Don't set `cancel-in-progress: true` for those branches.
- **It doesn't run on pushes to `bisect/**`.** The build cop starts it there by itself.
- **Its jobs keep their names,** and run on every branch.
- **Each job does all its work for `workflow_dispatch`.** The build cop tries a commit with such a run, and takes a job that passed for one that did its work. If the job [skipped its steps](../how-to/leave-out-work.md#plan-the-work-in-one-job) there, a broken commit looks good, and the build cop can revert another one in its place.
- **A matrix has `fail-fast: false`.** Otherwise GitHub cancels the rest when one job fails, and the build cop learns less.
- **A step that may hang has its own `timeout-minutes`,** below the job's. The step then fails, and the build cop can act on it.

### Testing several pushes in one run

Without a setting, each push gets its own run, and a red run shows which push broke trunk. If your pushes come faster than your runs, you can have a push wait for the run before it, and let one run test all that came meanwhile:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}${{ (github.event_name != 'push' || github.run_attempt != '1') && format('-{0}-{1}', github.run_id, github.run_attempt) || '' }}
  cancel-in-progress: false
```
<!-- SPDX-SnippetEnd -->

You save runners, and the build cop has more commits to search when one is red. The end of the group's name keeps a newer push from replacing a run that Cutter started, or one that runs again, and keeps a run of another event, such as a scheduled one, from replacing the run of a push.

## The per-push workflow

If your tests are slow, a second workflow with your fastest checks can tell the build cop sooner which commit broke trunk:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Per push

on:
  push:
    branches: [main, "release/**"]
  workflow_dispatch:

permissions:
  contents: read

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - run: bin/fast-test
```
<!-- SPDX-SnippetEnd -->

1. Give its file name in [the settings](settings.md#per-push-workflow), as `per-push-workflow: per-push.yml`.
2. Add its name in `build-cop.yml`: `workflows: [Test and release, Per push]`.

Leave Cutter's jobs and a `concurrency` group out of it, since each push needs its own run. The build cop judges a red run of it by the run of the commit before, and reverts a commit for it as for your other workflow. If a version with that commit in it is still being tested, Cutter's commit goes first.

## Inputs

| Input | Default | What it is |
| - | - | - |
| `workflow` | `release.yml` | The file name of the workflow that has Cutter's jobs |
| `app-id`, `app-environment` | none | For [a GitHub App](github-app.md) |

The secret `app-private-key` is for the App too.

## Outputs

| Output | What it holds |
| - | - |
| `action` | What the first step that did something did: `rerun`, `bisect`, `revert`, `report`, or `none` |
| `commit` | The commit that it reverted or reported, or empty |
| `run` | The ID of the failed run, or empty |

## When it can't go on

- **A request to GitHub fails, or somebody pushes first.** The run warns and succeeds, and the next run decides again.
- **A branch is left to a person.** The run files an [issue](issues.md) and succeeds. The issue closes once the branch is green.
- **Something in your setup stops every run,** such as a workflow name that GitHub doesn't know, or a rule that refuses the push. The run files an issue.

## WinGet

In a project that publishes to [WinGet](winget.md), the build cop also reads what Microsoft says of each version, since it runs on a schedule and nothing else does: [What Microsoft answers](winget.md#what-microsoft-answers).

## RubyGems.org

When [RubyGems.org's limit on pushes](rubygems.md#rubygemsorgs-limit-on-pushes) holds gems of a release back, the build cop runs the `rubygems` job of that release again. It looks for the job in the workflow that you give as its [`workflow`](#inputs) input. It runs one job at a time, for the oldest release that waits, and none while trunk or a release branch is red, or while a run of that workflow goes on.

## Permissions

| Permission | Why |
| - | - |
| `contents: write` | To push reverts, and `bisect/` branches |
| `actions: write` | To run jobs again, and to start and stop runs |
| `issues: write` | To file and close [issues](issues.md) |

## Cost

- **A test that fails once** costs the failed jobs again.
- **A commit that broke trunk** costs one run at the commit before, and the failed jobs twice more.
- **A batch of N commits** costs about log₂ N runs more: 3 for 8 commits, and 5 for 30.
- **Waiting** holds a runner while a run that the build cop started goes on.

One run of the build cop goes at a time.
