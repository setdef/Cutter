# The Scoop job

`setdef/Cutter/.github/workflows/scoop.yml` is a reusable workflow, which a job after `release` calls. It puts each release in your project's manifest, in a bucket of yours, or writes the first manifest. [Publish a program through Scoop](../how-to/publish-to-scoop.md) shows how to set it up.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  scoop:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/scoop.yml@v3.0.0
    permissions:
      contents: read
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      artifact: release
      app-id: ${{ vars.CUTTER_APP_ID }}
      app-environment: cutter
    secrets:
      app-private-key: ${{ secrets.CUTTER_APP_PRIVATE_KEY }}
```
<!-- SPDX-SnippetEnd -->

GitHub lets a run push to its own repository alone, so Cutter pushes to the bucket with your [GitHub App](github-app.md), which has to be installed there.

## What a run does

For each release that the run published:

1. It finds your project's manifests in the bucket, by the addresses of your releases in them.
2. It changes the version number, the addresses, the hashes, and a version number in `extract_dir`. Every other byte stays, `checkver` and `autoupdate` included.
3. It has Scoop's own check read each manifest. A fault that the manifest had before doesn't stop it.
4. It pushes one commit to the bucket, such as `invoice 0.5.0`.

A beta stays out, since `scoop update` gives everyone the manifest's version. When the bucket has several manifests of your project, only those at the highest version move, so a copy that you keep at an older version stays there.

### The first manifest

When the bucket has none for your project, Cutter writes `bucket/invoice.json`, for zips with these names in the release:

| Zip | For |
| - | - |
| `invoice-x64-mingw-ucrt.zip` | Windows on x64 |
| `invoice-aarch64-mingw-ucrt.zip` | Windows on ARM64 |

Each has one folder at its top, named as the zip without `.zip`, with `invoice.exe` in it. A name with the version number in it doesn't count. The description and the license are your repository's on GitHub.

## Inputs

| Input | Default | What it is |
| - | - | - |
| `releases` | required | The `releases` output of your `release` job |
| `bucket` | `scoop-bucket` of your repository's owner | The bucket, such as `acme/scoop-tools`. It has to be public. |
| `artifact` | none | The artifact with your zips. A run reads it only [to say what it would publish](../how-to/preview-publishing.md). |
| `app-id`, `app-environment` | required | [Your GitHub App](github-app.md) |

## What a run says

When it can't publish a release, it files the issue ``Cutter can't publish `v0.5.0` to Scoop`` with one of these reasons, and the job stays green. The bucket stays as it was. Put it right, and run the job again.

| Reason | What to do |
| - | - |
| The App can't push to the bucket | Install it there, with **Contents** read and write |
| GitHub shows no such bucket | Run `cutter connect scoop`, which makes it. It has to be public. |
| The release has no file for a manifest | Name the zips as [the first manifest](#the-first-manifest) needs, or write the manifest yourself |
| The release lacks a file that the manifest has | Attach the file, or take its address out |
| The manifest has no address that Cutter can read | Write each address whole, outside `autoupdate`. Take out comments and trailing commas. |
| An address has no hash | Add one. Cutter keeps it right from then on. |
| Scoop's check found a fault | The message has it, with the line |
| A rule on the bucket refused the push, or a request failed | Let the App past the rule, or run the job again |

## What it doesn't do

It doesn't install or run your program, or delete a manifest.
