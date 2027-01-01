# How to publish packages to npm

This guide shows you how to have Cutter publish your packages to npm with every release. You set it up once, and store no token. It works for one package, and for an app with a package for each platform, such as [Fledge](https://github.com/setdef/Fledge) builds.

You need:

- a project that Cutter releases: [Set up a project](cutter-init.md);
- packages that anyone may install, since Cutter doesn't publish [restricted ones](../reference/npm.md#restricted-packages);
- an account on npm that may publish them, with two-factor authentication;
- `cutter` ([Get the command line](get-cutter.md)), [`gh`](https://cli.github.com), logged in as an admin of the repository, and npm 11.15.0 or later.

## Build the packages

In a job that builds [Cutter's commit](publish-files.md), pack your packages, and upload them in an artifact of their own:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
      - run: npm pack
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: npm-packages
          path: "*.tgz"
          if-no-files-found: error
```
<!-- SPDX-SnippetEnd -->

Each `package.json` needs your repository in its `repository` field, with the letters' case that GitHub shows, such as `github:acme/invoice`.

> [!WARNING]
> **Keep these files out of the `release` artifact.** Cutter puts every file of that one on the GitHub release, where some tools would take an npm package for your app.

## Add the job

Add the job that builds to the `needs:` of `release`. Then add this one:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  npm:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/npm.yml@v3.1.2
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      artifact: npm-packages
      environment: npm
```
<!-- SPDX-SnippetEnd -->

## Release, and then connect

Push both jobs, with a changelog entry, so that you have a release whose run built the packages. The `npm` job can't publish yet, and files an issue. Then run:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect npm --dry-run
cutter connect npm
```
<!-- SPDX-SnippetEnd -->

npm trusts a workflow only for a package that it has. So the command publishes the release that you just made, from your computer, and has npm trust your workflow for the next ones. When npm asks for your second factor, open the link it shows, and choose to skip it for the next 5 minutes.

> [!WARNING]
> **Release again within 2 days.** npm forgets a workflow that publishes nothing for that long. If it does, run `cutter connect npm` again.

From then on, each release is on npm by itself.

## If it can't publish

Cutter files an issue that says why. Put it right, and run the `npm` job of that run again. [What a run says](../reference/npm.md#what-a-run-says) lists every reason.

Run `cutter connect npm` again whenever you add a package or a platform, or rename your workflow's file.

## Related

- To try the job before a release: [See what Cutter would publish](preview-publishing.md).
- How an app's platforms go out before the app: [Packages that need each other](../reference/npm.md#packages-that-need-each-other).
