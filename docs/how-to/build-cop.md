# Put a red trunk right

In this guide, you add Cutter's build cop to your repository. When a CI run on trunk fails, the build cop runs the failed jobs again, finds the commit that broke trunk, and reverts it. You start it in a mode that only reports what it would do, and then let it revert.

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
    uses: setdef/Cutter/.github/workflows/build-cop.yml@v0.1.0
    permissions:
      contents: write
      actions: write
    with:
      revert: false
```
<!-- SPDX-SnippetEnd -->

Put your CI workflow's `name:` in `workflows: [CI]`. The schedule runs the build cop twice an hour, which is how it learns the results of the CI runs it starts itself: GitHub sends no `workflow_run` event for a run started with the run's token.

Push the file to trunk. GitHub runs `workflow_run` and `schedule` workflows only once the file is on your default branch.

## Watch it report

With `revert: false`, each run writes what it would do in its summary, and changes nothing. After your next red CI run on trunk, open the **Actions** tab, choose **Build cop**, and read the newest run's summary. It gives the failed run, and either the jobs it would run again, the commit it would revert, or why it would leave the branch to you.

Expect a report that leaves a red trunk to you when the commit that broke it changes a file in `.github/workflows/`: the build cop can't revert that commit without a GitHub App, and reports it instead. [What it never reverts](../reference/build-cop.md#what-it-never-reverts) lists every such case.

## Let it revert

When its reports match what you would have done, change `revert: false` to `revert: true`, and push the change to trunk. From then on, the build cop pushes reverts, and `bisect/` branches to find the commit that broke a batch. Each revert is a commit whose subject starts with `revert:` and whose body links the failed run.

When the build cop reverts your commit, fix it on your clone and push it again. The revert stays in trunk's history.

## Guard release branches

From 1.0.0 on, the build cop guards `release/X.Y` branches as well as trunk, with the default `branches` input. Your CI workflow has to run on pushes to them too, with `release/**` in its `branches:`.

## Related

- Every input, the GitHub App option, and what a run costs: [The build cop](../reference/build-cop.md).
- Why a red trunk gets reverted at once instead of fixed by a later commit: [trunkbaseddevelopment.com](https://trunkbaseddevelopment.com/).
