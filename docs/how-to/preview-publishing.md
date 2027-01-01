# How to see what Cutter would publish

This guide shows you how to try a publishing job, such as `rubygems` or `homebrew`, on a branch, before you release anything. The job builds your packages, checks them, and says what it would publish.

It works for every channel: RubyGems.org, npm, PyPI, Homebrew, Scoop, and WinGet.

1. Give your workflow an input that a person sets:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
   on:
     workflow_dispatch:
       inputs:
         preview:
           description: Say what Cutter would publish
           type: boolean
           default: false
   ```
   <!-- SPDX-SnippetEnd -->

2. Have the job run for it too:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
       if: needs.release.outputs.published == 'true' || inputs.preview
   ```
   <!-- SPDX-SnippetEnd -->

3. If the job has an environment, allow your branch in it: **Settings**, **Environments**, then the environment's name.
4. Push a branch, and start the workflow there:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   gh workflow run release.yml --ref try-my-package -f preview=true
   ```
   <!-- SPDX-SnippetEnd -->

The job's summary has a line for each package:

```text
Cutter would publish invoice-0.2.0.gem to RubyGems.org.
```

If it says `Cutter can't tell what it would publish` instead, the reason comes after it. When the artifact could not be downloaded, look for it under **Artifacts** on the run's page. If it's there, run the job again. If it isn't, no job of the run uploaded it under the name that you gave as `artifact`.

Cutter releases nothing from such a branch.

> [!WARNING]
> **Take the branch out of the environment when you're done.** While it's allowed there, a workflow on it can publish.
