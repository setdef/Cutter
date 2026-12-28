# What to do when trunk is red

This guide shows you what to do when a push breaks your tests on trunk. Most of the time, that is nothing: Cutter's build cop finds the commit and reverts it. The guide covers what you do afterward, and the cases that the build cop leaves to you.

The build cop is part of Cutter, and [`cutter init`](cutter-init.md) sets it up.

## If the build cop reverted your commit

Its commit on trunk is titled `revert:` and your commit's title. Its message has a link to the run that failed.

1. Open that run, and find out what failed.
2. Pull, and bring your change back in your clone:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   git pull
   git revert --no-commit SHA   # the commit that reverted yours
   ```
   <!-- SPDX-SnippetEnd -->

3. Fix the change, commit it, and push.

If Cutter had begun to release your change, trunk also has a revert of Cutter's commit. Leave it. Your changelog entry comes back with your change, and is released with it.

## If a build cop's issue asks for you

The build cop files an issue when it can't put trunk right by itself. The issue says what it tried and what to do. These are the usual ones:

- **The commit before fails too.** Something outside your code broke, such as a service your tests reach, or a dependency with a new security advisory. The build cop looks again for 24 hours. If it doesn't clear up, fix or update what failed.
- **The revert conflicts.** Later commits changed the same lines. Revert the commit yourself, or push a fix.
- **The commit changes a workflow file.** GitHub may not let Cutter push such a change. Revert it yourself, or [give Cutter a GitHub App](../reference/github-app.md).
- **The version number broke the tests.** Your tests pass without Cutter's commit, and fail with it. Look for a test or a lockfile that states the old number. [Version files](../reference/version-files.md) shows how to have Cutter write it there.

Push the fix to trunk. The build cop closes the issue once trunk is green.

## If a test fails now and then

The build cop runs a failed job again before it blames anyone, so a test that fails once in a while doesn't cost you a commit. One that fails twice in a row can. Fix such a test as soon as you know of it, or take it out of the run and write down why.

## If it takes too long to find the commit

When several commits are pushed at once, the build cop tries them one after another. You can help it in two ways:

- Push each commit by itself.
- Add a second workflow with only your fastest checks, which runs for each push: [The per-push workflow](../reference/build-cop.md#the-per-push-workflow).

## Related

- Every step the build cop takes: [The build cop](../reference/build-cop.md).
- Why it reverts first and asks later: [Why the build cop reverts](../explanation/build-cop.md).
