# Set up a project with `cutter init`

In this guide, you run `cutter init` in your repository. It writes `.config/cutter.yml`, the settings file Cutter's workflows read, so that you give no setting twice, and tells you which inputs to delete from your workflows, or, for a project new to Cutter, which jobs to add. It changes no workflow itself: you make each change it lists, check the result, and push.

The `changelog`, `packages`, `record-command`, `title`, and `release-without-tag` inputs are deprecated, and a later major version of Cutter will remove them, so a run that gives one says so in a notice: [Deprecated settings](../reference/release.md#deprecated-settings). `record-command` is deprecated wherever you give it, in the file too: `version-files` keeps your version files in step before the tag, so list them in the file and delete the command: [Keep the version files of a project installed from its tag in step](check-version-file.md).

You need `cutter` on your `PATH`, from the release of Cutter your workflows pin, or that you mean to pin: [Get the command line](get-cutter.md). Run each command in a clone of your repository. The examples use the gem `invoice`. Its `.github/workflows/ci.yml` is like the one [Getting started](../getting-started.md#3-add-the-ci-workflow) shows, except that its `release` job has `title` and `record-command` in `with:`, the `record-command` writing the version into `lib/invoice/version.rb`. The `ci.yml` of Getting started has neither input, so `cutter init` has nothing to move there.

## 1. See what it would write

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init --dry-run
```
<!-- SPDX-SnippetEnd -->

```text
Would write .config/cutter.yml:

  # yaml-language-server: $schema=https://raw.githubusercontent.com/setdef/Cutter/v2.12.3/schema/cutter.schema.json
  trunk: "main"
  title: "Invoice"
  record-command: "sed -i \"s/VERSION = \\\".*\\\"/VERSION = \\\"$CUTTER_VERSION\\\"/\" lib/invoice/version.rb\n"

Delete these inputs from your workflows, which .config/cutter.yml would hold:
  .github/workflows/ci.yml, job release: title, record-command

Next, run cutter init without --dry-run to write .config/cutter.yml.
```

The file holds only the settings in which `invoice` differs from the defaults: its trunk is `main`, not `trunk`, so the file has the name, and `changelog` is `CHANGELOG.md` already, so it stays out. Its first line points editors at Cutter's JSON Schema, at the release or commit the workflows pin, so that an editor completes and checks the file. Every string is in double quotes, so YAML reads each as the string it is, a title such as `no` or `1e3` included.

When an input can't move into the file, such as a `title` whose value is an expression, `${{ ... }}`, which GitHub works out only in a run, `cutter init` lists it, and the others of its group, under `Keep these inputs`. Cutter reads the release settings all from the file or all from the inputs, and the build cop's the same way, so a group with one input that can't move stays on the workflows whole: [What `cutter init` writes](../reference/cli.md#what-cutter-init-writes).

> [!WARNING]
> **Check the name of your trunk.** `cutter init` goes by the branches your clone knows. When your trunk isn't called `trunk`, and the file has another name or no `trunk` key, as when the clone leaves more than one answer, put the name in after step 3, such as `trunk: main`. Without it, Cutter releases from the branch called `trunk`, or, when there is none, releases nothing and files an issue: [`trunk` and `stable`](../reference/release.md#trunk-and-stable).

## 2. Answer its question, if it asks one

When no workflow calls Cutter's release or version workflow, and the repository has several `CHANGELOG.md` files, or tags with a prefix, such as `invoice/v0.1.0`, `cutter init` asks whether the repository releases one project or packages apart, and offers a choice for each:

```text
Does it release
  1  one project, with CHANGELOG.md
  2  packages apart: invoice/ with gems/invoice/CHANGELOG.md, receipt- with gems/receipt/CHANGELOG.md
Answer 1 or 2:
```

Type the number of your answer. Where no terminal can answer, as in CI, give the answer with flags: `--changelog PATH` for one project, or `--package PREFIX=CHANGELOG` once for each package.

## 3. Write the file

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter init
```
<!-- SPDX-SnippetEnd -->

```text
Wrote .config/cutter.yml.

Delete these inputs from your workflows, which .config/cutter.yml holds now:
  .github/workflows/ci.yml, job release: title, record-command

Next, delete those inputs, run cutter lint to check .config/cutter.yml, then commit your changes and push them.
```

When `.config/cutter.yml` exists, `cutter init` writes nothing, and exits with 1: run `cutter lint` to check the file you have.

> [!WARNING]
> **`--force` writes over the file, and keeps only the settings `cutter init` doesn't write.** `cutter init` builds the release settings and the build cop's from your workflows' inputs and your repository, so one you put in the file by hand, and deleted from your workflows, is gone from the file it writes. It keeps `trunk`, `stable`, `backports`, `version-files`, `tags-without-v`, `tag-tested-commits-only`, and `breaking`, which have no workflow input, and, for each package it writes, the `version-files` of the old entry with the same `prefix`. A file Cutter can't use stops it, with exit status 2: fix the file, or delete it. Compare with `cutter init --dry-run` before you give `--force`.

## 4. Change your workflows

Delete each input that `cutter init` listed to delete, and keep each one it listed to keep.

> [!WARNING]
> **Pin Cutter v0.6.2 or later first.** Before v0.6.2, Cutter's workflows read the file in ways that can drop the settings you delete from `with:`, or ignore the inputs you keep, with no warning. `cutter init` doesn't check which release you pin, so it doesn't warn you: [Pinning Cutter](../reference/README.md#pinning-cutter).

For a project whose workflows call none of Cutter's, `cutter init` shows the cut job and the release job instead, pinned at the tag of the release your `cutter` came from, with `if: ${{ !cancelled() }}` on the release job. Add them under `jobs:` in your CI workflow, have the cut job need every job that tests, and put every job that builds or tests in the release job's `needs:`. [Getting started](../getting-started.md#3-add-the-ci-workflow) shows a whole CI workflow around them: the triggers, the concurrency group, and the jobs that test and build. For a build of the commit that the cut job gives, see [Publish your CI's build artifacts](publish-ci-artifacts.md).

## 5. Check, commit, and push

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint
```
<!-- SPDX-SnippetEnd -->

```text
No problems in .config/cutter.yml, CHANGELOG.md.
```

Commit `.config/cutter.yml` with the changed workflows, in one commit, so that no commit has a setting in neither place, and push it to trunk. The next run reads the settings from the file.

## Next

[The command line](../reference/cli.md) lists every option of `cutter init` and `cutter lint`, their exit statuses, and the JSON each writes. [The settings file](../reference/release.md#the-settings-file) lists every setting the file can hold, the backport policy among them, which has no workflow input and which `cutter init` doesn't write.
