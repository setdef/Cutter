# Publish your app to WinGet

In this guide, you set your repository up so that people can install each version you release with `winget install`. **WinGet** is the package manager that comes with Windows. It installs only what Microsoft has in [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs), so Cutter proposes each version there, in a pull request, and Microsoft reviews it. You run one command and paste a token once.

> [!IMPORTANT]
> **Microsoft decides.** Its checks and its reviewers look at each version, and may refuse your app. The first version of an app can take days, and later ones often take hours.

You need:

- a public project that Cutter releases, as in [Getting started](../getting-started.md), with a description and a license that GitHub shows on your repository's page;
- the release of Cutter that these pages describe, or a later one, in every job that calls Cutter, on trunk and on each release branch, your build cop's included. An earlier release refuses a settings file that has the key `winget`: the release job stops, and the build cop does nothing. Change the pins first, in a separate commit: [Pinning Cutter](../reference/README.md#pinning-cutter);
- an app for Windows in your releases, as the next section describes;
- **a second GitHub account,** such as `acme-bot`, that can't write to your project. [Sign up](https://github.com/signup) for it before you start. One account serves all your projects;
- `cutter` ([Get the command line](get-cutter.md)), and `gh`, [GitHub's command line](https://cli.github.com), logged in as someone who may change your project's settings.

## Attach your app to your releases

Cutter proposes the files of your GitHub releases. Put them in the artifact that you give the `release` job, as [Build for several platforms](publish-ci-artifacts.md#build-for-several-platforms) shows. For each processor, attach one of these:

| File | How Cutter knows it |
| - | - |
| A `.zip` with your program in it, such as `invoice-x64-mingw-ucrt.zip` | The name has `win`, `windows`, `mingw`, or `msvc` |
| A setup program that [NSIS](https://nsis.sourceforge.io) or [Inno Setup](https://jrsoftware.org/isinfo.php) made, such as `invoice-x64-setup.exe` | The name has `setup` or `install`, and ends in `.exe` |

Each name also has the processor: `x64`, `x86_64`, or `amd64` for x64, and `arm64` or `aarch64` for ARM64. The files that [Fledge](https://github.com/setdef/Fledge) builds have such names. When a release has setup programs, Cutter leaves its `.zip` files out, since a setup program also puts the app in the Start menu.

Cutter doesn't take an MSI, an MSIX, or a bare `.exe`: [Propose a version by hand](#propose-a-version-by-hand).

## Name the package and the account

Add this to `.config/cutter.yml`:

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

`package` is what people type after `winget install`: the publisher, a period, and the app. When WinGet has your app already, give the identifier that it has there. To find it, run `winget search invoice` on Windows.

In a repository of several packages, `winget` has the account alone, and each package that goes to WinGet has an identifier: [`winget`](../reference/winget.md#settings).

## Add the job

Add a job to the CI workflow that calls Cutter's release workflow, and pin it at the same release of Cutter as your `release` job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  winget:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/winget.yml@v2.12.0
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

## Connect the project to WinGet

In your clone, see what the command would do, and then have it done:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect winget --dry-run
cutter connect winget
```
<!-- SPDX-SnippetEnd -->

```text
cutter connect winget will, for acme/invoice and its workflow ci.yml:
  environment winget    make or limit it for runs of trunk, release/*, v* alone, unless it has branch rules
  acme-bot/winget-pkgs  fork microsoft/winget-pkgs there, as the account
  WINGET_TOKEN          keep the token of acme-bot as this secret of the environment winget
```

It then asks for a token of the second account, and shows the page that makes one:

1. Open a private window of your browser, so that you stay signed in as yourself in the others, and sign in to GitHub there as `acme-bot`.
2. Open the address that the command shows. The form is filled in.
3. Choose **No expiration**, leave the rest as it is, and click **Generate token**.
4. Copy the token, and paste it into the terminal. It doesn't show there.

The command checks the token, and refuses one that reaches more than Cutter needs, or an account that can write to your project. When it is done, commit `.config/cutter.yml` and the job, and push them to trunk.

## Release, and agree to Microsoft's terms once

Your next release opens the first request. The summary of the `winget` job links it:

```text
Microsoft reviews Acme.Invoice 0.4.0: https://github.com/microsoft/winget-pkgs/pull/NUMBER
```

**Microsoft asks each account once to agree to its Contributor License Agreement.** A bot asks for it in a comment on the first request. Read the agreement, and answer the comment as it says, signed in as `acme-bot`. Only a person can agree, so Cutter never does. Until you do, Microsoft merges nothing.

Once Microsoft has merged the request, people can install the version:

```text
winget install Acme.Invoice
```

After that, nobody does anything for a version. When you release again before Microsoft has merged a request, Cutter puts the newer version into it.

## When Microsoft asks for something

If your build cop runs with `revert: true`, Cutter reads there what Microsoft answers, for 30 days after a release. It tries again by itself when one of Microsoft's checks failed for a reason that may pass. For the rest, such as the agreement, a finding of a virus scan, or a reviewer's question, it files one issue, titled ``Cutter can't publish `v0.4.0` to WinGet``, with the request's address and what to do. [What Microsoft answers](../reference/winget.md#what-microsoft-answers) lists what Cutter does by itself.

Without such a [build cop](build-cop.md), Cutter can't tell you. Look at the request that the job's summary links.

## Change what people read about your app

Cutter writes the first description from your repository's page on GitHub: its description, license, and address. To add to it, edit the files in the open request on GitHub, signed in as `acme-bot`, or propose a change to the version that WinGet has. Cutter keeps your words, and those of Microsoft's reviewers, in each version after that. It changes the version, the addresses, and the hashes, and takes out the release notes and the date of the version before.

## Propose a version by hand

WinGet needs to know more about some files than Cutter can find out: the product code of an MSI, the signature of an MSIX, and how to install a bare `.exe` without a question. For a project that ships only such files, a person proposes each version, on Windows, with Microsoft's [WinGet Create](https://github.com/microsoft/winget-create):

1. Install it: `winget install wingetcreate`.
2. For the first version, answer its questions: `wingetcreate new https://github.com/acme/invoice/releases/download/v0.4.0/invoice-x64.msi`.
3. For each later version, give the version and the address: `wingetcreate update Acme.Invoice --version 0.5.0 --urls https://github.com/acme/invoice/releases/download/v0.5.0/invoice-x64.msi --submit`.

Then leave the `winget` job out of your CI workflow. With the job, each release files an issue, which closes when you run the job again once WinGet has the version. To have Cutter propose your versions instead, attach a `.zip` or a setup program too, and run `cutter connect winget`. When WinGet has the app as an MSI or an MSIX, first propose a version by hand that installs the file Cutter takes.

## See what Cutter would propose

To see the files that Cutter would propose for your newest release, let yourself ask for them when you start the workflow by hand:

1. Give your CI workflow an input that a person sets, under its `on:`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
     workflow_dispatch:
       inputs:
         preview:
           description: Say what Cutter would publish
           type: boolean
           default: false
   ```
   <!-- SPDX-SnippetEnd -->

2. In the `winget` job, start it for that input too: `if: needs.release.outputs.published == 'true' || inputs.preview`.
3. Start the workflow on trunk: `gh workflow run ci.yml -f preview=true`. To start it on another branch, allow that branch first in your repository's **Settings**, **Environments**, `winget`: GitHub fails the job on a branch that the environment's rules leave out.

The job's summary then shows each file, once WinGet's check has passed them, or says what keeps the release out. It proposes nothing, and works without the token.

## Take the token back

1. Sign in to GitHub as `acme-bot`, open [its tokens](https://github.com/settings/tokens), and delete the one called `Cutter, for WinGet`. From then on, nobody can use it, whoever has a copy.
2. Remove the `winget` job from your CI workflow, and `winget` from `.config/cutter.yml`. Delete the environment `winget` in your repository's settings.

To replace the token instead, run `cutter connect winget` again, and paste another one. GitHub deletes a token that nobody used for a year. When that has happened, the next release files an issue that says so.

## What this guide doesn't cover

- **What the token reaches, and who could misuse it:** [WinGet](../explanation/security.md#winget), in Tokens and permissions.
- **Why it takes a second account and a pull request:** [Packages go out after the release](../explanation/releases.md#packages-go-out-after-the-release).
- **What Microsoft accepts:** [its policies](https://learn.microsoft.com/en-us/windows/package-manager/package/windows-package-manager-policies).
- **A private project.** WinGet downloads a release's files with no login, so it can't install them.
- **Other places for a Windows app or a command line:** [Publish your packages to npm](publish-to-npm.md), [Publish your wheels to PyPI](publish-to-pypi.md), [Push your gem to RubyGems.org](push-gems.md).
