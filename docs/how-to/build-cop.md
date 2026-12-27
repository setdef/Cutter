# Put a red trunk right

In this guide, you add Cutter's build cop to your repository. When a CI run on trunk fails, the build cop runs the failed jobs again, finds the commit that broke trunk, and reverts it. You start it in a mode that only reports what it would do, and then let it revert. The examples' trunk is `main`: where a file has that name, use your trunk's.

You need a CI workflow that runs on every push to trunk, can be started with `workflow_dispatch`, and never cancels a run in progress on trunk (a newer push may replace a run still waiting): [What it needs from your CI](../reference/build-cop.md#what-it-needs-from-your-ci).

## Add the workflow

Create `.github/workflows/build-cop.yml`:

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
    uses: setdef/Cutter/.github/workflows/build-cop.yml@v2.7.0
    permissions:
      contents: read
      actions: read
    with:
      revert: false
```
<!-- SPDX-SnippetEnd -->

With `revert: false`, the build cop only reads your CI runs, your jobs, and your commits, so `read` is enough for both permissions: [Permissions](../reference/build-cop.md#permissions). Put your CI workflow's `name:` in `workflows: [CI]`. GitHub runs the build cop when a CI run ends. GitHub also runs it on the schedule, but may start a scheduled run late, or drop it when GitHub Actions is busy, so expect fewer runs than the schedule has. Keep `workflow_dispatch:`: the watch in [Let it revert](#let-it-revert) starts the build cop through it.

Push the file to trunk. GitHub runs `workflow_run` and `schedule` workflows only once the file is on your default branch.

## Watch it report

With `revert: false`, each run writes what it would do in its summary, and changes nothing. After your next red CI run on trunk, open the **Actions** tab, choose **Build cop**, and read the newest run's summary. In it, the build cop names the failed run, and either the jobs it would run again, the commit it would try on a `bisect/` branch, the commit it would revert, or the reason it would leave the branch to you. It reverts a commit only once the commit before it passes, and it tries that one only with `revert: true`, so expect most reports to stop at the try: [Trying the commit before](../reference/build-cop.md#trying-the-commit-before).

When the commit that broke trunk changes a file in `.github/workflows/`, GitHub can refuse the revert. Without a GitHub App, the build cop then leaves the red trunk to you and says so. [GitHub App](../reference/build-cop.md#github-app) says when that happens, and [What it never reverts](../reference/build-cop.md#what-it-never-reverts) lists every case it leaves to you.

## Let it revert

When its reports match what you would have done, change `revert: false` to `revert: true`, raise both permissions to `write`, grant `issues: write`, and push the change to trunk. The build cop then pushes reverts and `bisect/` branches, which needs `contents: write`, and runs failed jobs again and starts your CI workflow, which needs `actions: write`. With `read`, GitHub refuses those requests and the run fails. When a run leaves a branch red for a person, it files an issue in your repository, which needs `issues: write`, and succeeds: [Issues for a person](../reference/build-cop.md#issues-for-a-person). The change to the calling job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      revert: true
```
<!-- SPDX-SnippetEnd -->

If your repository's trunk has a branch rule or a ruleset, it has to let `github-actions[bot]` push, or GitHub refuses each revert: [Let Cutter push to trunk](../reference/README.md#let-cutter-push-to-trunk).

From then on, the build cop pushes reverts, and `bisect/` branches to find the commit that broke a batch and to try the commit before one it may revert. Each revert is a commit whose subject starts with `revert:` and whose body links the failed run.

To have the build cop take its next step within minutes of a CI run it started, add `watch: true` too:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
    with:
      revert: true
      watch: true
```
<!-- SPDX-SnippetEnd -->

The build cop starts CI itself after a revert it pushes with the run's token and on each `bisect/` branch, and GitHub sends no `workflow_run` event when such a run ends. With `watch: true`, a second job of each build cop run waits for such a run to end, and then starts the build cop again, so a bisection takes its next step within minutes. That job holds a runner while it waits: [Watching the runs it started](../reference/build-cop.md#watching-the-runs-it-started). Without `watch: true`, each step waits for a scheduled run.

When the build cop reverts your commit, fix it on your clone and push it again. The revert stays in trunk's history.

## Guard release branches

From 1.0.0 on, the build cop guards `release/X.Y` branches as well as trunk, with the default `branches` input. Your CI workflow has to run on pushes to them too, with `release/**` in its `branches:`.

On a release branch, a fix that the release workflow carried there from trunk is a commit like any other: when CI fails with it, the build cop reverts it, and the release workflow doesn't carry that fix there again. A package's release branches, such as `invoice/release/1.0`, need a pattern in `branches` too, such as `invoice/release/*`, since `*` matches no slash: [Release a fix for an older version](patch-release.md).

## Follow a per-push workflow

Your CI workflow tests, in one run, every commit pushed while its last run went on, so the build cop has to bisect a red run to find the commit that broke trunk. A second workflow that runs once for each push shows that commit at once. Give it the checks that finish in minutes, and leave the slow ones to your CI workflow, since GitHub ends a run only when its slowest job ends.

Create `.github/workflows/per-push.yml`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Per-push

on:
  push:
    branches: [main, "release/**"]
  workflow_dispatch:

permissions:
  contents: read

# Each push gets a run of its own, in a group named for its commit, so no
# push waits behind another's run or replaces it. A rerun of a run's failed
# jobs and a run started by workflow_dispatch each get a group of their own
# as well.
concurrency:
  group: per-push-${{ github.sha }}${{ (github.event_name == 'workflow_dispatch' || github.run_attempt != '1') && format('-{0}-{1}', github.run_id, github.run_attempt) || '' }}
  cancel-in-progress: false

jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
          bundler-cache: true
      - run: bundle exec rake test
```
<!-- SPDX-SnippetEnd -->

Each push gets a group named for its commit, so no push waits behind another's run or replaces it. A rerun and a run started with `workflow_dispatch` each get a separate group, as in your CI workflow, so that a second run of the same commit doesn't wait behind the first.

Then, in your build cop's workflow, list it beside your CI workflow by its `name:`, so that either one's run starts the build cop:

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

Give the workflow's file name in `.config/cutter.yml`, at your repository's root:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
build-cop:
  per-push-workflow: per-push.yml
```
<!-- SPDX-SnippetEnd -->

The build cop has an input of the same name, but Cutter's release workflow can't read it. The release workflow starts the per-push workflow on each commit it pushes, such as the one that records a release, so that the build cop can judge the next push by its one commit: [The per-push workflow](../reference/release.md#the-per-push-workflow). Once the file has a `build-cop` key, the build cop ignores its `branches` and `days` inputs, so if you give either, move it into the file as [Keep the settings in a file](#keep-the-settings-in-a-file) shows.

Push all three files to trunk. From then on, the build cop judges a red run of `per-push.yml` before a red run of your CI workflow, and reverts the one commit it ran once that commit's parent passes, in its run on the branch and in a try on a `bisect/` branch: [A per-push workflow](../reference/build-cop.md#a-per-push-workflow).

## Keep the settings in a file

Your repository may already have `.config/cutter.yml` for the release workflow or the per-push workflow's name. When the file holds only a `build-cop` key, with `trunk` or without it, the release and version workflows keep reading their inputs. The build cop reads its `branches`, `per-push-workflow`, and `days` settings from the same file, under a `build-cop` key, so that you give none of them in the workflow that calls it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
build-cop:
  branches: [main, "release/*"]
  per-push-workflow: per-push.yml
```
<!-- SPDX-SnippetEnd -->

The build cop guards the branches in `branches` and no others, so the list has to hold your trunk's name. Without `branches`, it guards trunk, by the name you give in `trunk`, and `release/*`: [`trunk` and `stable`](../reference/release.md#trunk-and-stable).

Take those three inputs out of the calling workflow's `with:`, since the build cop ignores them once the file has a `build-cop` key. For a key the file doesn't have, the build cop uses the input's default, so with this file, `days` is 3. GitHub runs the build cop from the newest commit on your default branch, so push the file there. [The settings file](../reference/build-cop.md#the-settings-file) lists what the build cop refuses.

## Related

- Every input, the GitHub App option, and what a run costs: [The build cop](../reference/build-cop.md).
- Why a red trunk gets reverted at once instead of fixed by a later commit: [trunkbaseddevelopment.com](https://trunkbaseddevelopment.com/).
