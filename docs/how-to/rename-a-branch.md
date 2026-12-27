# Rename trunk or `stable`

In this guide, you rename trunk, the branch that everyone commits to, or `stable`, the branch that Cutter keeps at your highest release, in a project that already releases with Cutter. The example renames a trunk called `trunk` to `main`. No release is lost, and none is made twice.

A project new to Cutter doesn't need this guide: Cutter works with whatever name your trunk has, as [Getting started](../getting-started.md) shows.

You need:

- Admin access to the repository, since GitHub lets only an admin rename or change the default branch.
- Workflows that pin the release of Cutter these pages describe, or a later one, on trunk and on each release branch that still takes fixes. An earlier release stops at a settings file that has a `trunk` or `stable` key, and on a release branch it goes on with branches called `trunk` and `stable`, whatever yours are called. Change the pins first, in a separate commit: [Pinning Cutter](../reference/README.md#pinning-cutter).

## Rename trunk

> [!WARNING]
> **From 1.0.0 on, release branches and the build cop wait for your next stable release.** They take trunk's name from your default branch, which is `stable` once you follow [Release 1.0.0](release-1.0.md#make-stable-the-default-branch), and the settings file there has the old name until a release moves `stable`. Until then, runs of release branches release nothing, and the build cop reverts nothing, or, when you list its `branches`, doesn't guard trunk. Issues say so: `Cutter can't find your mainline branch`, and `The build cop's setup stops every run`. Rename trunk when its changelog lists something that isn't released yet: the run in step 5 then releases it, moves `stable`, and ends the wait. Cutter closes both issues by itself.
>
> **To end the wait at once,** make `main` the default branch after step 3: in **Settings**, under **Default branch**, choose the switch icon to the right of the branch's name, select `main`, choose **Update**, and confirm. The next run of a release branch releases as it did before, and the build cop's next run closes its issue. The release's issue stays open until your next release, and you may close it before. While `main` is the default, visitors see it instead of your newest release, and GitHub runs your scheduled workflows, such as the build cop, from it. Once a release has moved `stable`, make `stable` the default again, as [Release 1.0.0](release-1.0.md#make-stable-the-default-branch) shows.

1. In the **Actions** tab, wait until no run of your CI workflow for trunk is queued or in progress.
2. In one commit on trunk, write the new name wherever a workflow or the settings file has the old one. This lists the lines:

   ```sh
   git grep -nw trunk .github/workflows .config
   ```

   In `.config/cutter.yml`, set the `trunk` key, or add it, and change the name in the build cop's `branches` if you list them:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   trunk: main
   ```
   <!-- SPDX-SnippetEnd -->

   In each workflow that runs on pushes to trunk, change the name in `on:`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   on:
     push:
       branches: [main, "release/**"]
   ```
   <!-- SPDX-SnippetEnd -->

   Push the commit to the old branch. CI doesn't run for it, since `on:` no longer has that branch's name. A build cop run that starts before you finish step 3 may file its issue too, and closes it on a later run.
3. Rename the branch on GitHub, as [Renaming a branch](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-branches-in-your-repository/renaming-a-branch) shows. GitHub changes the base of your open pull requests and your branch protection rules to the new name. In **Settings**, change the old name yourself where a ruleset, or a branch rule of an environment, still has it.
4. Rename the branch in each clone:

   ```sh
   git branch -m trunk main
   git fetch origin
   git branch -u origin/main main
   git remote set-head origin -a
   ```

   A push from a clone that still has the old name makes a second branch called `trunk` on GitHub. Cutter does nothing there, so delete it once its commits are on `main`.

   A feature branch from before the rename has the old name in its settings file, so if your CI runs there, Cutter warns that GitHub has no branch `trunk`, and files the issue. Rebase the branch on `main`, or merge `main` into it.
5. In the **Actions** tab, open the run of your CI workflow for `main`, which the rename starts. If there is none after a minute, choose the workflow, choose **Run workflow**, and run it on `main`. The run tests the commit, and releases whatever the changelog lists that isn't released yet.

The run's summary shows the version its commit would release as, or says that there is nothing to release. When it says that Cutter previews nothing for the branch `main`, or that GitHub has no branch of some name, the `trunk` key at that commit has another name.

### Release branches that Cutter cuts later

Cutter cuts a release branch from the newest tag of its version, with the workflows of that tag. When the tag is from before you changed the pins, change the pin on the branch as soon as Cutter has cut it, as on the others. Until you do, the Cutter pinned there looks for a branch called `trunk`, and can't record the branch's releases on your trunk.

## Rename `stable`

1. In `.config/cutter.yml`, set the `stable` key, and push the file to trunk:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   stable: production
   ```
   <!-- SPDX-SnippetEnd -->

   Choose a name that no other branch has. When a branch of that name is at a commit that no tag of your project is on, Cutter leaves it there and files an issue: [Moving `stable`](../reference/release.md#moving-stable).

2. Land your next change with its changelog entry. Once Cutter has released it, the run's summary says `Created production at 4f2a9c1, the commit of v1.3.0.` Cutter leaves the branch `stable` where it was, and doesn't move it again.
3. If `stable` is your default branch, make `production` the default, as [Release 1.0.0](release-1.0.md#make-stable-the-default-branch) shows for `stable`. Cutter doesn't change the default branch. Until you do, visitors see an older release, and GitHub runs your scheduled workflows, such as the build cop, from it.
4. Delete the branch `stable` once nobody installs from it.

## Related

- Every rule of the two keys: [`trunk` and `stable`](../reference/release.md#trunk-and-stable).
- Which release `stable` points at: [Moving `stable`](../reference/release.md#moving-stable).
