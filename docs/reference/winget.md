# The WinGet job

`setdef/Cutter/.github/workflows/winget.yml` is a reusable workflow, which a job after `release` calls. WinGet installs from a repository of Microsoft's, [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs), so the job proposes each version there, in a pull request that Microsoft reviews. [Publish an app to WinGet](../how-to/publish-to-winget.md) shows how to set it up.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  winget:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/winget.yml@v3.0.1
    permissions:
      contents: read
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      environment: winget
    secrets:
      account-token: ${{ secrets.WINGET_TOKEN }}
```
<!-- SPDX-SnippetEnd -->

## Settings

In [`.config/cutter.yml`](settings.md):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
winget:
  package: Acme.Invoice
  account: acme-bot
```
<!-- SPDX-SnippetEnd -->

| Key | What it is |
| - | - |
| `package` | The app's identifier on WinGet: the publisher, a period, and the app |
| `account` | The GitHub account that proposes the versions |

In a repository of [several packages](settings.md#packages), `account` stays here, and each package that goes to WinGet has its own `winget` with a `package`.

## What a run does

For each release that the run published:

1. It writes the files that tell WinGet about the version. When WinGet has your app already, it takes the ones there and changes the version number, the addresses, and the hashes. Everything else stays, whoever wrote it.
2. It has WinGet check them.
3. It opens a pull request from the account's fork. When one for an earlier version is still open, the new version goes into that.

A beta stays out, since WinGet would give it to everyone. A fix for an older version gets a request of its own.

For an app that WinGet doesn't have, the first files come from your repository's description and license on GitHub, and from the identifier.

### Files that Cutter takes

| File | How Cutter knows it |
| - | - |
| A `.zip` with your program | The name has `win`, `windows`, `mingw`, or `msvc` |
| A setup program made with NSIS or Inno Setup | The name has `setup` or `install`, and ends in `.exe` |

Each name also has the processor: `x64`, `x86_64`, or `amd64`, or `arm64` or `aarch64`. A release has one such file for each. When it has setup programs, Cutter leaves the zips out.

For an MSI, an MSIX, or a bare `.exe`: [Propose a version by hand](../how-to/publish-to-winget.md#propose-a-version-by-hand).

## What Microsoft answers

Microsoft answers hours or days later. The [build cop](build-cop.md) reads the answer, for 30 days after a release:

| Microsoft | Cutter |
| - | - |
| Merged the request | Closes the release's issue, if there is one |
| Hit a problem that may pass, such as a download that failed | Runs the job again, twice at most, and then files an issue |
| Closed the request because nobody answered | Opens another, once, and then files an issue |
| Needs a person, as for the license agreement, a virus scan's finding, or a reviewer's question | Files an issue that says what to do |

## Inputs and secret

| Name | What it is |
| - | - |
| `releases` | Required. The `releases` output of your `release` job. |
| `environment` | The environment that `cutter connect winget` made |
| `account-token` | The secret with the account's token |

## What a run says

When it can't propose a release, it files the issue ``Cutter can't publish `v0.4.0` to WinGet`` with one of these reasons, and the job stays green. Put it right, and run the job again.

| Reason | What to do |
| - | - |
| The settings have no `winget` | Add [the settings](#settings) |
| There is no token, GitHub refuses it, or it's another account's | Run `cutter connect winget` |
| The account's fork is gone | The same |
| The release has no file that Cutter takes, or two for one processor | [Files that Cutter takes](#files-that-cutter-takes) |
| Cutter can't tell which program in a zip is the app | Name it as the zip starts |
| The release lacks a file that WinGet installs for the version before | Attach it |
| WinGet installs your app from another place, or as an MSI or MSIX | Propose one version by hand that installs a file from [the list](#files-that-cutter-takes) |
| GitHub finds no license or description in your repository | Add them |
| WinGet's check found a fault | The message has it |
| A request failed | Run the job again |

## What it doesn't do

It doesn't agree to Microsoft's terms for you, run your app, or take a version off WinGet.
