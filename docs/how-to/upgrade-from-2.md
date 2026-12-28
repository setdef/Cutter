# How to upgrade from version 2

This guide shows you how to move a project from Cutter 2 to Cutter 3 without losing a commit or a release.

You need admin access to the repository.

## Make trunk your default branch

Do this before you push the upgrade. If your trunk is your default branch already, go on to [the upgrade](#upgrade).

> [!WARNING]
> **Don't push the upgrade while `stable` is your default branch.** GitHub runs the build cop from the default branch, and `stable` has Cutter 2's build cop until a release made with Cutter 3 moves it. Cutter 2's build cop doesn't know the commit that Cutter 3 makes before your tests run. If that run fails, it can revert your upgrade and leave Cutter's commit on trunk.

1. In **Settings**, under **Default branch**, choose the switch icon, select your trunk, and choose **Update**.
2. In your clone, tell git about the change. `cutter init` goes by it when no branch is called `trunk`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git remote set-head origin -a
   ```
   <!-- SPDX-SnippetEnd -->

## Upgrade

Follow the steps for 3.0.0 in [the changelog](https://github.com/setdef/Cutter/blob/trunk/CHANGELOG.md), and push.

## Choose your default branch again

Keep trunk as the default until your first release with Cutter 3 is out. A [beta](release-major-version.md), or a fix for an older version, doesn't move `stable`, so wait for a release that does.

After that, `stable` has Cutter 3's build cop, and either branch may be the default: [Choose your default branch](release-1.0.md#choose-your-default-branch) says what each one means for the build cop.
