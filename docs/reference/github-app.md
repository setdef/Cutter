# A GitHub App

Cutter does its work with the token that GitHub gives each run. That token has two limits: it can push to your project's repository alone, and it can't push some changes to workflow files. A GitHub App of yours has neither. You need one to publish through Homebrew or Scoop. For everything else, it's optional.

## Setting it up

One App does for all projects of an account or an organization. Register another for each other organization. A shared one is possible, but its key would then open all of them.

1. [Register a GitHub App](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/registering-a-github-app) with the repository permissions **Contents** and **Workflows**, both read and write. Turn its webhook off.
2. Install it on your project, and on your Homebrew tap and Scoop bucket, if you have them.
3. In your project, create an environment named `cutter`, under **Settings**, **Environments**. Allow your trunk, `release/*`, and `v*` in it, and add no reviewer and no wait timer.
4. Add the App's private key to that environment, as the secret `CUTTER_APP_PRIVATE_KEY`. Add the App's ID to the repository, as the variable `CUTTER_APP_ID`.
5. Give these to Cutter's `release` job, to its build cop, and to the `homebrew` and `scoop` jobs:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
       with:
         app-id: ${{ vars.CUTTER_APP_ID }}
         app-environment: cutter
       secrets:
         app-private-key: ${{ secrets.CUTTER_APP_PRIVATE_KEY }}
   ```
   <!-- SPDX-SnippetEnd -->

> [!WARNING]
> **The key opens every repository that the App is installed on.** Whoever has it can push there, and change workflows. Install the App only where Cutter needs it: [Tokens and permissions](../explanation/security.md#a-github-app).

## What it's for

| Step | When GitHub refuses the run's token | Without an App |
| - | - | - |
| Updating a Homebrew tap or a Scoop bucket | Always | You can't publish there |
| Reverting a commit that changed a workflow | Usually | You revert it |
| Trying an older commit, to find the one that broke trunk | When a workflow changed since that commit | The build cop leaves the search to you |
| Making a release branch | When a workflow changed since the version's newest tag | You make the branch, and Cutter goes on from there |
| Cherry-picking a fix that changes a workflow | Usually | You cherry-pick it |
| Tagging a release, or moving `stable` | When somebody changed a workflow while the release was being tested | Cutter waits for your next push, or files an issue |

In your own repository, Cutter asks GitHub with the run's token first, and uses the App only for a step that GitHub refused because of a workflow file. The App's token ends after an hour, and Cutter gets another for a job that still needs one.

To make a release branch yourself:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git push origin 'v1.0.3^{commit}:refs/heads/release/1.0'
```
<!-- SPDX-SnippetEnd -->
