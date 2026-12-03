# Reference

Cutter has three reusable workflows. A job in your repository calls each one with `uses:`, pinned at a commit of Cutter. Each page gives a workflow's inputs, secrets, outputs, and permissions, what a run does, and every reason a run stops.

- [The release workflow](release.md): `release.yml`, called by the job of your CI workflow that runs after every job that builds or tests, which releases what a tag's CI run built, and shows on trunk the version each passing commit would release as.
- [The version workflow](version.md): `version.yml`, a job early in your CI workflow that tells your build which version to build with. Not in v0.1.7 or earlier: [setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54).
- [The build cop](build-cop.md): `build-cop.yml`, which runs failed CI jobs again, finds the commit that turned a branch red, and reverts it.

## What both need

- **A branch named `trunk`,** and from 1.0.0 on, a `release/X.Y` branch for each version you still fix.
- **A CI workflow** that runs on every push to those branches and of a `v*` tag, or of each package's tags in a repository of several packages, can be started with `workflow_dispatch`, and never cancels a run in progress on them. A newer push may replace a run still waiting, so one run can test several commits. The release workflow runs in the `release` job, which needs every other job that builds or tests, and the build cop reads its runs on the branches to find a red one. [Getting started](../getting-started.md) shows one.
- **A changelog** in [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) form, for the release workflow: [How Cutter picks a version](../explanation/versions.md).

## Let Cutter push to trunk

Cutter pushes as `github-actions[bot]`, with the token GitHub gives each run. The release workflow pushes the record commit to the branch a tag is on and, for a tag on a `release/X.Y` branch, to trunk too. From 1.0.0 on, it also moves `stable`. The build cop pushes each revert to the branch it puts right.

**A branch rule or ruleset that stops that push stops Cutter.** A rule that requires a pull request, passing status checks, or signed commits on trunk or a `release/X.Y` branch makes GitHub refuse a direct push by an actor that may not bypass it, and the record commit and a revert are new commits with no check and no signature. The release stays published without its record commit, and each later run of the release job warns that GitHub refused the push (`GitHub refused the push to trunk: ...`: [Why a run stops](release.md#why-a-run-stops)). The build cop's run fails: [When a run fails](build-cop.md#when-a-run-fails). To let the push through:

- **In a ruleset,** open the ruleset's **Bypass list**, choose **Add bypass**, and add the GitHub Actions app. GitHub lists roles, teams, and GitHub Apps there, and the run's token is the token of the GitHub App that GitHub installs on your repository when you enable Actions. Leave the mode at **Always allow**: with **For pull requests only**, the actor has to open a pull request, and a direct push is still refused. Add it to the ruleset of each branch Cutter pushes to. [Creating rulesets for a repository](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository) and [GITHUB_TOKEN](https://docs.github.com/en/actions/concepts/security/github_token) say how.
- **In a branch protection rule** that restricts who can push, add the same app to the list of those who may push. That list lifts only the push restriction. GitHub says an app that may push still needs a pull request where the rule requires one, is still stopped by required status checks that fail, and, under a rule that requires signed commits, can push only signed commits, which the record commit and a revert aren't. For a rule with any of those, use a ruleset with the app on its bypass list. [About protected branches](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches) describes the settings.

### Default workflow permissions

Your repository, and the organization or enterprise it belongs to, set a default for the permissions of `GITHUB_TOKEN`: the restricted default gives read access to `contents` and `packages`, and the permissive default gives read and write access to everything. A restricted default chosen by an organization or enterprise is selected in your repository's settings too, and the permissive option is disabled there. [Managing GitHub Actions settings for a repository](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository#setting-the-permissions-of-the-github_token-for-your-repository) and [Managing GitHub Actions settings for your organization](https://docs.github.com/en/organizations/managing-organization-settings/disabling-or-limiting-github-actions-for-your-organization#setting-the-permissions-of-the-github_token-for-your-organization) give the settings.

The default bears on a job only until a `permissions:` key changes it. GitHub starts from the default, adjusts it by the workflow's `permissions:`, and then by the job's. When a `permissions:` key lists any permission, every permission it doesn't list is `none`, so a job that lists `contents: write` and `actions: write` gets exactly those two, under either default. A job that calls Cutter, with the `permissions:` the examples give, therefore needs no change to the repository's or organization's setting. A job with no `permissions:` key at all, and no workflow-level one, gets the default, and under the restricted default a call to Cutter's release workflow stops at its first step that needs `write`. [`permissions`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#permissions) and [How permissions are calculated for a workflow job](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#how-permissions-are-calculated-for-a-workflow-job) give the rules. A called workflow can only keep or reduce its caller's permissions, and a calling job with no `permissions:` key gives it the default: [Supported keywords for jobs that call a reusable workflow](https://docs.github.com/en/actions/reference/workflows-and-actions/reusing-workflow-configurations#supported-keywords-for-jobs-that-call-a-reusable-workflow).

## Pinning Cutter

Pin each `uses:` line that calls Cutter to the full 40-character SHA of a release's commit, and write the release's tag after it in a comment, as `build-cop.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7` does. Anyone with push access to Cutter can move a tag, and nobody can move a commit. Every example pins Cutter's newest release this way.

To find the commit of a release, run `git rev-parse 'v0.1.7^{commit}'` in a clone of Cutter, or open the release's page on GitHub, which links the commit its tag is on. Cutter's tags are annotated, so `git rev-parse v0.1.7` prints the SHA of the tag itself, which isn't the commit's.

At a release's tag, the examples pin the release before it. A release is a tag on a commit that already exists, and a commit can't hold its SHA, so the pages at the tag can't pin the release they describe; CHANGELOG.md at the tag has no section for it either. The commit that raises the pins comes after the tag. To pin the release whose tag you are reading, find its commit as above, and use that SHA.

To upgrade, change the SHA to a newer release's, and read [CHANGELOG.md](../../CHANGELOG.md) for what changed. Before 1.0.0, any release may change an input, an output, or a permission. From 1.0.0 on, only a major release does.

A run of a Cutter workflow checks out Cutter at the same commit you pinned, so the workflow and the code it runs always come from one commit.
