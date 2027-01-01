# How to publish a program through Homebrew

This guide shows you how to have `brew upgrade` give people each version you release. A **formula** is the file by which Homebrew installs a program, and a **tap** is a repository on GitHub with formulas. Cutter keeps yours up to date.

You need:

- a public project that Cutter releases: [Set up a project](cutter-init.md);
- your program in an archive for each kind of computer, such as [Fledge](https://github.com/setdef/Fledge) builds;
- a GitHub App of yours: [A GitHub App](../reference/github-app.md);
- `cutter` ([Get the command line](get-cutter.md)) and [`gh`](https://cli.github.com), logged in as someone who may create a repository.

## Put the archives on your releases

Name them for your program and the platform, such as `invoice-arm64-darwin.tar.gz`, and put them in the artifact that `release` publishes: [Build for several platforms](publish-files.md#build-for-several-platforms). [The first formula](../reference/homebrew.md#the-first-formula) lists the names.

## Add the job

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  homebrew:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/homebrew.yml@v3.2.5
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

Your formulas go in the repository `homebrew-tap` of your project's owner. For another one, add `tap: acme/homebrew-tools` under `with:`. Several projects can share one tap.

## Make the tap

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect homebrew
```
<!-- SPDX-SnippetEnd -->

It makes the tap, and the formula too, if your newest release has the archives. Install your App on the tap, on the page that it shows. Then commit the job, and push it to trunk.

## Tell people how to install it

With the formula `invoice` in `acme/homebrew-tap`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
brew install acme/tap/invoice
```
<!-- SPDX-SnippetEnd -->

Your next release changes the formula, and `brew upgrade` installs it.

## Make the formula yours

Edit it in the tap whenever you like, such as to add a dependency or a better test. Cutter changes the version number, the addresses, and the checksums, and leaves the rest as you wrote it.

Write each address whole. Cutter finds your formulas by them:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
# Wrong: Cutter doesn't find this address, and files an issue.
url "https://github.com/acme/invoice/releases/download/v#{version}/invoice-arm64-darwin.tar.gz"

# Right:
url "https://github.com/acme/invoice/releases/download/v0.4.0/invoice-arm64-darwin.tar.gz"
```
<!-- SPDX-SnippetEnd -->

To keep an older version installable, copy the formula to one with the version in its name, such as `Formula/invoice@1.1.rb`, with the class `InvoiceAT11`. Cutter puts only the releases of 1.1 in it.

## If it can't publish

Cutter files an issue that says why. The tap still has the version before. Put it right, and run the `homebrew` job of that run again. [What a run says](../reference/homebrew.md#what-a-run-says) lists every reason.

## Related

- To try the job before a release: [See what Cutter would publish](preview-publishing.md).
- How Cutter keeps the key from code in your tap: [Homebrew and Scoop](../explanation/security.md#homebrew-and-scoop), in Tokens and permissions.
- For Windows: [Scoop](publish-to-scoop.md) or [WinGet](publish-to-winget.md).
