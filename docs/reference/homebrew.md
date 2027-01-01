# The Homebrew job

`setdef/Cutter/.github/workflows/homebrew.yml` is a reusable workflow, which a job after `release` calls. It puts each release in your project's formula, in a tap of yours, or writes the first formula. [Publish a program through Homebrew](../how-to/publish-to-homebrew.md) shows how to set it up.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  homebrew:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/homebrew.yml@v3.1.3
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

GitHub lets a run push to its own repository alone, so Cutter pushes to the tap with your [GitHub App](github-app.md), which has to be installed there.

## What a run does

For each release that the run published:

1. It finds your project's formulas in the tap, by the addresses of your releases in them.
2. It changes the version number, the addresses, and the checksums in each one that has a lower version. It takes out a `revision` line, and leaves every other byte alone.
3. It has Homebrew check each formula, with `brew audit`. A fault that the formula had before doesn't stop it.
4. It pushes one commit to the tap, such as `invoice 0.5.0`.

The first three steps are in the job `check`, which has no key, since Homebrew runs a formula's code to read it. The job `push` works out each formula again without running it, and pushes only what the check passed. When you run the job again, run `check`, and `push` follows.

A beta stays out, since a formula has one version for everyone. A formula with a version in its name, such as `invoice@1.1`, gets the releases of 1.1 alone, and `invoice` never goes back to an older one.

### The first formula

When the tap has none for your project, Cutter writes `Formula/invoice.rb`, for archives with these names in the release:

| Archive | For |
| - | - |
| `invoice-arm64-darwin.tar.gz` | macOS on Apple silicon |
| `invoice-x86_64-darwin.tar.gz` | macOS on Intel |
| `invoice-x86_64-linux.tar.gz` | Linux on x86-64 |
| `invoice-aarch64-linux.tar.gz` | Linux on ARM64 |

Each has one folder at its top, with the program `invoice` in it. A name with the version number in it doesn't count. The description and the license are your repository's on GitHub.

## Inputs

| Input | Default | What it is |
| - | - | - |
| `releases` | required | The `releases` output of your `release` job |
| `tap` | `homebrew-tap` of your repository's owner | The tap, such as `acme/homebrew-tools`. It has to be public. |
| `artifact` | none | The artifact with your archives. A run reads it only [to say what it would publish](../how-to/preview-publishing.md). |
| `app-id`, `app-environment` | required | [Your GitHub App](github-app.md) |

## What a run says

When it can't publish a release, it files the issue ``Cutter can't publish `v0.5.0` to Homebrew`` with one of these reasons, and the job stays green. The tap stays as it was. Put it right, and run the job again.

| Reason | What to do |
| - | - |
| The App can't push to the tap | Install it there, with **Contents** read and write |
| GitHub shows no such tap | Run `cutter connect homebrew`, which makes it. It has to be public. |
| The release has no file for a formula | Name the archives as [the first formula](#the-first-formula) needs, or write the formula yourself |
| The release lacks a file that the formula has | Attach the file, or take its address out |
| The formula has no address that Cutter can read | Write each address whole, without `#{version}` |
| An address has no `sha256` after it | Add one. Cutter keeps it right from then on. |
| The formula has a `bottle` block | Take it out. Cutter updates only a formula that installs your release's files. |
| Homebrew's check found a fault | The message has it |
| The check didn't run on what is in the tap now | Run the `check` job again |
| A rule on the tap refused the push, or a request failed | Let the App past the rule, or run the job again |

## What it doesn't do

It doesn't install or run your program, build bottles, update a cask, or delete a formula.
