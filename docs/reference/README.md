# Reference

Cutter has three reusable workflows. A job in your repository calls each one with `uses:`, pinned at a commit of Cutter. Each page gives a workflow's inputs, secrets, outputs, and permissions, what a run does, and every reason a run stops.

- [The release workflow](release.md): `release.yml`, the last job of your CI workflow, which releases what a tag's CI run built, and shows on trunk the version each passing commit would release as.
- [The version workflow](version.md): `version.yml`, a job early in your CI workflow that tells your build which version to build with. Not in v0.1.6 or earlier: [setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54).
- [The build cop](build-cop.md): `build-cop.yml`, which runs failed CI jobs again, finds the commit that turned a branch red, and reverts it.

## What both need

- **A branch named `trunk`,** and from 1.0.0 on, a `release/X.Y` branch for each version you still fix.
- **A CI workflow** that runs on every push to those branches and of a `v*` tag, or of each package's tags in a repository of several packages, can be started with `workflow_dispatch`, and never cancels a run in progress on them. A newer push may replace a run still waiting, so one run can test several commits. The release workflow runs as its last job, and the build cop reads its runs on the branches to find a red one. [Getting started](../getting-started.md) shows one.
- **A changelog** in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form, for the release workflow: [How Cutter picks a version](../explanation/versions.md).

## Pinning Cutter

Pin each `uses:` line that calls Cutter to the full 40-character SHA of a release's commit, and write the release's tag after it in a comment, as `build-cop.yml@4ee21ff26310071a228e38c87f423fdcaffb929d # v0.1.6` does. Anyone with push access to Cutter can move a tag, and nobody can move a commit. Every example pins Cutter's newest release this way.

To find the commit of a release, run `git rev-parse 'v0.1.6^{commit}'` in a clone of Cutter. Cutter's tags are annotated, so `git rev-parse v0.1.6` prints the SHA of the tag itself, which isn't the commit's.

To upgrade, change the SHA to a newer release's, and read [CHANGELOG.md](../../CHANGELOG.md) for what changed. Before 1.0.0, any release may change an input, an output, or a permission. From 1.0.0 on, only a major release does.

A run of a Cutter workflow checks out Cutter at the same commit you pinned, so the workflow and the code it runs always come from one commit.
