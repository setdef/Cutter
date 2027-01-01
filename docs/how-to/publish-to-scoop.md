# How to publish a program through Scoop

This guide shows you how to have `scoop update` give people on Windows each version you release. A **manifest** is the file by which [Scoop](https://scoop.sh) installs a program, and a **bucket** is a repository on GitHub with manifests. Cutter keeps yours up to date.

You need:

- a public project that Cutter releases: [Set up a project](cutter-init.md);
- your program in a zip for each kind of Windows computer, such as [Fledge](https://github.com/setdef/Fledge) builds;
- a GitHub App of yours: [A GitHub App](../reference/github-app.md);
- `cutter` ([Get the command line](get-cutter.md)) and [`gh`](https://cli.github.com), logged in as someone who may create a repository.

## Put the zips on your releases

Name them for your program and the platform, such as `invoice-x64-mingw-ucrt.zip`, and put them in the artifact that `release` publishes: [Build for several platforms](publish-files.md#build-for-several-platforms). [The first manifest](../reference/scoop.md#the-first-manifest) lists the names, and what is in each zip.

## Add the job

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  scoop:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/scoop.yml@v3.1.4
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

Your manifests go in the repository `scoop-bucket` of your project's owner. For another one, add `bucket: acme/scoop-tools` under `with:`. Several projects can share one bucket.

## Make the bucket

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect scoop
```
<!-- SPDX-SnippetEnd -->

It makes the bucket, and the manifest too, if your newest release has the zips. Install your App on the bucket, on the page that it shows. Then commit the job, and push it to trunk.

## Tell people how to install it

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```powershell
scoop bucket add acme https://github.com/acme/scoop-bucket
scoop install acme/invoice
```
<!-- SPDX-SnippetEnd -->

Your next release changes the manifest, and `scoop update invoice` installs it.

## Make the manifest yours

Edit it in the bucket whenever you like, such as to add a shortcut or a better description. Cutter changes the version number, the addresses, and the hashes, and leaves the rest as you wrote it.

Write each address whole. Cutter finds your manifests by them:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```jsonc
// Wrong: Cutter doesn't find an address with $version.
"url": "https://github.com/acme/invoice/releases/download/v$version/invoice-x64-mingw-ucrt.zip"

// Right:
"url": "https://github.com/acme/invoice/releases/download/v0.4.0/invoice-x64-mingw-ucrt.zip"
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> **Keep comments and trailing commas out of the manifest.** Scoop may read it with them, and Cutter can't.

## If it can't publish

Cutter files an issue that says why. The bucket still has the version before. Put it right, and run the `scoop` job of that run again. [What a run says](../reference/scoop.md#what-a-run-says) lists every reason.

## Related

- To try the job before a release: [See what Cutter would publish](preview-publishing.md).
- For the package manager that comes with Windows: [WinGet](publish-to-winget.md).
- For macOS and Linux: [Homebrew](publish-to-homebrew.md).
