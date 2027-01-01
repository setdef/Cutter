# How to publish an app to WinGet

This guide shows you how to have people install each version you release with `winget install`. **WinGet** comes with Windows, and installs only what Microsoft has in [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs). So Cutter proposes each version there, and Microsoft reviews it. The first version of an app can take days, and Microsoft may refuse it.

You need:

- a public project that Cutter releases, with a description and a license that GitHub shows on its page: [Set up a project](cutter-init.md);
- an app for Windows on your releases, in a `.zip`, or as a setup program made with [NSIS](https://nsis.sourceforge.io) or [Inno Setup](https://jrsoftware.org/isinfo.php): [Files that Cutter takes](../reference/winget.md#files-that-cutter-takes);
- a second GitHub account, such as `acme-bot`, that can't write to your project. One does for all your projects;
- `cutter` ([Get the command line](get-cutter.md)) and [`gh`](https://cli.github.com), logged in as an admin of the repository.

The second account is there because GitHub has no narrow way to open a pull request in somebody else's repository. The token that Cutter stores can write to everything that its account can, so it had better not be yours: [Tokens and permissions](../explanation/security.md#winget).

## Name the package and the account

In `.config/cutter.yml`:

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

`package` is what people type after `winget install`. If WinGet has your app already, use the identifier that it has there. `winget search invoice` finds it.

## Add the job

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  winget:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/winget.yml@v3.3.2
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

## Connect the project

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect winget
```
<!-- SPDX-SnippetEnd -->

It asks for a token of the second account, and shows the page that makes one:

1. Open a private window of your browser, and sign in to GitHub there as `acme-bot`.
2. Open the address that the command shows. The form is filled in.
3. Choose **No expiration**, then **Generate token**, and paste the token into the terminal.

Commit the settings and the job, and push them to trunk.

## Agree to Microsoft's terms, once

Your next release opens the first request. The job's summary links it. Microsoft asks each account once to agree to its Contributor License Agreement, in a comment there. Read it, and answer as the comment says, signed in as `acme-bot`. Only a person can do that.

Once Microsoft has merged the request, this works:

```text
winget install Acme.Invoice
```

After that, you do nothing for a version, unless Microsoft asks for something. Then Cutter files an issue that says what.

## Change what people read about your app

Cutter writes the first description from your repository's page. To change it, edit the files in an open request, signed in as `acme-bot`. Cutter keeps your words in every version after that.

## Propose a version by hand

For an MSI, an MSIX, or a bare `.exe`, WinGet needs to know more than Cutter can find out. Propose each version yourself, on Windows, with Microsoft's [WinGet Create](https://github.com/microsoft/winget-create), and leave the job out:

```text
winget install wingetcreate
wingetcreate new https://github.com/acme/invoice/releases/download/v0.4.0/invoice-x64.msi
wingetcreate update Acme.Invoice --version 0.5.0 --urls https://github.com/acme/invoice/releases/download/v0.5.0/invoice-x64.msi --submit
```

## Related

- To see what Cutter would propose: [See what Cutter would publish](preview-publishing.md).
- What Cutter does with each answer of Microsoft's: [What Microsoft answers](../reference/winget.md#what-microsoft-answers).
- What Microsoft accepts: [its policies](https://learn.microsoft.com/en-us/windows/package-manager/package/windows-package-manager-policies).
