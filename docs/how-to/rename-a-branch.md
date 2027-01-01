# How to rename trunk or `stable`

This guide shows you how to rename the branch that everyone commits to, or the branch that Cutter keeps at your highest release, without losing or repeating a release. The example renames `trunk` to `main`.

You need admin access to the repository.

## Rename trunk

1. In the **Actions** tab, wait until no run for trunk is queued or in progress.
2. Find the old name in your settings and workflows:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git grep -nw trunk .github/workflows .config
   ```
   <!-- SPDX-SnippetEnd -->

   In one commit, change it under `on:` in each workflow, and in `.config/cutter.yml`. If you have no such file, create it with this line:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   trunk: main
   ```
   <!-- SPDX-SnippetEnd -->

   Push the commit to the old branch. That doesn't start a run, since `on:` has the name `main` now.
3. Rename the branch on GitHub, as [Renaming a branch](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-branches-in-your-repository/renaming-a-branch) shows. If a ruleset or an environment has the old name, change it there.
4. Rename the branch in each clone:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git branch -m trunk main
   git fetch origin
   git branch -u origin/main main
   git remote set-head origin -a
   ```
   <!-- SPDX-SnippetEnd -->

5. In the **Actions** tab, open the run that the rename started. If there is none after a minute, start your workflow on `main` by hand. The run releases whatever is waiting.

> [!WARNING]
> **If `stable` is your default branch, make `main` the default after step 3.** Release branches and the build cop read trunk's name from the default branch, and `stable` has the old one until your next release. Make `stable` the default again after that.

## Rename `stable`

1. Set the name in `.config/cutter.yml`, and push it to trunk:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   stable: production
   ```
   <!-- SPDX-SnippetEnd -->

   Choose a name that no branch has. Cutter moves the branch you name, whatever is on it.
2. Let the run of that push end. From 1.0.0 on, Cutter creates `production` at your highest release, and leaves `stable` where it was.
3. If `stable` is the default branch, make `production` the default, and then delete `stable`.
