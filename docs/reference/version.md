# The version workflow

`setdef/Cutter/.github/workflows/version.yml` is a reusable workflow. A job early in your CI workflow calls it with `uses:`, and the jobs that build your project read its `version` output, so that each run builds with the version it would release as. In a run for a version tag, the version is the tag's. In a run for trunk or a `release/X.Y` branch, it is the version the commit would release as, or the version of a tag on the commit that GitHub has published a release of, which [the release workflow](release.md) shows in that run's summary, and which that run releases, with no tag pushed, as [Releasing a commit with no tag pushed](release.md#releasing-a-commit-with-no-tag-pushed) describes. A run with no job that calls this workflow, or [the cut workflow](cut.md), releases nothing that way.

A project that builds files to publish does better with the cut workflow, which gives the build a commit whose files state the version already, so that the same run releases it. Call this workflow instead when no file of your tree states the version, because your build stamps it in, or when you build and publish nothing but your git tag, with [`tag-tested-commits-only: false`](release.md#tag-tested-commits-only): the release job then writes the version itself, in the commit that it tags. Without that setting, a version that your files don't state goes in a commit on your branch first, and the run of that commit releases it. Don't call both in one CI workflow.

## Calling it

Call it from a job that your build jobs and your `release` job need, pinned at the same release of Cutter as the release workflow:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  version:
    uses: setdef/Cutter/.github/workflows/version.yml@v2.12.0
    permissions:
      contents: read
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says.

Keep `changelog` and `packages` in [the settings file](release.md#the-settings-file), `.config/cutter.yml`, which this job and the release job both read, and give this job no inputs. When the file holds at least one of the release workflow's five settings, the job reads `changelog` and `packages` from it, as the release workflow does, and none of its inputs. When the file holds none of the five, such as a file that holds only a `build-cop` key, the job reads its inputs: give it the same `changelog` and `packages` inputs as the release workflow, or leave both out of both.

The `changelog` and `packages` inputs are deprecated, and a later major version of Cutter will remove them: [Deprecated settings](release.md#deprecated-settings). This workflow doesn't write a notice about the deprecation. The release workflow's release step does, once for the run, when the settings come from inputs.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `changelog` | string | `CHANGELOG.md` | The path of your changelog, from the repository's root, in the form the release workflow's [`changelog`](release.md#inputs) input takes. Not read when [the settings file](release.md#the-settings-file) holds any of the release workflow's five settings. Deprecated: give `changelog` in the settings file instead. |
| `packages` | string | empty | The packages of a repository that holds several, one line each, in the form the release workflow's [`packages`](release.md#packages) input takes. Not read when [the settings file](release.md#the-settings-file) holds any of the release workflow's five settings. Deprecated: give `packages` in the settings file instead. |

## Outputs

| Output | Holds |
| - | - |
| `version` | The version to build with, such as `0.4.0`, or empty. For a pre-release of [`breaking: pre-release`](release.md#breaking), it is Semantic Versioning's form, such as `2.0.0-beta.1`, whatever spelling your version files take for it ([Declarations](release.md#declarations)). |
| `tag` | The tag of that version, such as `v0.4.0` or `invoice/v0.4.0`, or empty. |
| `commit` | The full SHA of the commit the run is for, or empty when `version` is. |
| `versions` | A JSON object that maps the tag prefix of each package the run has a version for to that version, such as `{"invoice/":"0.4.0","receipt/":"1.3.0"}`, or `{}`: [Versions of several packages](#versions-of-several-packages). |

| The run is for | `version` |
| - | - |
| A push of a tag named `v` plus a version, or a package's tag prefix, `v`, and a version, or the same without the `v` with [`tags-without-v`](release.md#tags-without-v) | The tag's version. The run asks GitHub for [the settings file](release.md#the-settings-file), whose packages say which package the tag is of, and, for a tag of a patch, whether the commit is on trunk, and if it isn't, for the settings file on your default branch. |
| A push to, or `workflow_dispatch` on, trunk or a `release/X.Y` branch, or a package's release branch | The version the commit would release as, when the changelog lists something new and a tag of that version could be released from the commit. For a commit that the tag `v1.0.0` is on, that is 1.0.0, before the run for that tag has published it and after. Otherwise empty, as the release workflow's [summary of a run on a branch](release.md#the-summary-of-a-run-on-a-branch) says why. With two or more packages, empty, and `versions` holds each package's. |
| Any other branch, or a tag whose name isn't a version's | Empty. |

In a `pull_request` run, the job succeeds with the notice `Cutter does nothing in a run for a pull request.`, outputs `{}` for `versions` and empty for every other output, and doesn't upload a `cutter-version` artifact.

This workflow doesn't check that GitHub has a branch of [the name you gave trunk](release.md#trunk-and-stable). When it has none, the job may output a version, and the release job of the run releases nothing.

When `version` is empty, build with the version your project has. When GitHub answers a request with an error, the run writes a warning, outputs `{}` for `versions` and empty for every other output, and succeeds.

The run writes one line to its summary, such as `Build 4f2a9c1 with the version 0.4.0: it would release as v0.4.0.`

### Versions of several packages

With two or more [packages](release.md#packages), a run for trunk has a version for each package whose changelog lists something new, and `version`, `tag`, and `commit` are empty, since each holds one version. The `versions` output holds them all, keyed by tag prefix. A build job reads its package's version with `fromJSON`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - name: Build the invoice gem
        env:
          VERSION: ${{ fromJSON(needs.version.outputs.versions)['invoice/'] }}
        run: bin/build-gem invoice "$VERSION"
```
<!-- SPDX-SnippetEnd -->

GitHub evaluates a key the object doesn't hold to an empty string, so `VERSION` is empty for a package without a key, such as one whose changelog lists nothing new: build that package with the version it has, as for an empty `version`. The summary has one line for each package, such as `4f2a9c1 would release as invoice/v0.4.0.`

In a run for a package's tag, or for its release branch, `versions` holds that package alone, and `version`, `tag`, and `commit` hold its version too. In a repository of one project, the one key is the empty string, as in `{"":"0.4.0"}`, and `version` holds the same version.

A run for an event other than `push`, `workflow_dispatch`, and `pull_request`, a tag by any event but `push`, a `packages` input that Cutter can't read, or a [settings file](release.md#the-settings-file) it can't use, stops with the error that [the release workflow](release.md#why-a-run-stops) gives for it, and doesn't upload a `cutter-version` artifact.

## The `cutter-version` artifact

The job uploads an artifact named `cutter-version` to the run, which holds the tag of each version the job output, the commit of Cutter it ran, and the changelog and packages it read, from its inputs or from the settings file. The release job of the same run reads it, and releases its commit only when the artifact holds the version that job would release, the same commit of Cutter, and the same changelog and packages, since only then do your files carry that version. Give none of your artifacts that name. If you merge artifacts into the one your release publishes, with [`actions/upload-artifact/merge`](https://github.com/actions/upload-artifact/tree/main/merge), give the merge a `pattern` that matches only your artifacts, so that `cutter-version` stays out of the release.

## Permissions

Grant the calling job `contents: read`, to read your tags, your changelog, and the history of the commit.
