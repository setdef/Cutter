# Publish your packages to npm

In this guide, you set npm and your repository up so that Cutter publishes your packages to npm with every release. You run one command and confirm once. After that, nobody publishes, approves, or stores a token for any version. It works for one package, and for an app that has a package for each platform, such as the ones [Fledge](https://github.com/setdef/Fledge) builds.

You need:

- a project that Cutter releases, as in [Getting started](../getting-started.md);
- packages that anyone may install. Cutter doesn't publish [restricted packages](../reference/npm.md#restricted-packages);
- an account on npm with two-factor authentication, and for a name with a scope, such as `@acme/invoice`, the right to publish under that scope;
- `cutter` ([Get the command line](get-cutter.md)), and npm 11.15.0 or later, on your computer.

## Upload the packages from your build

Cutter publishes the `.tgz` files that your CI run built, as `npm pack` or `fledge build` writes them. Build them from the commit that the cut workflow gives, as [Build the commit that Cutter cuts](publish-ci-artifacts.md#build-the-commit-that-cutter-cuts) shows, and upload them in an artifact of their own:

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

> [!WARNING]
> Don't put these files in the artifact that you give the `release` job. Cutter attaches every file of that one to the GitHub release, where mise takes an npm package for your app and then can't find a command in it.

When a job for each platform builds one package, merge their artifacts into `npm-packages`, as [Build for several platforms](publish-ci-artifacts.md#build-for-several-platforms) shows for `release`.

Each package.json has to have your repository in its `repository` field, with the letters' case as GitHub shows it, such as `github:acme/invoice`. npm refuses a package from a workflow of another repository.

## Add the job

Add a job to the CI workflow that calls Cutter's release workflow, and pin it at the same release of Cutter as your `release` job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  npm:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/npm.yml@v2.12.0
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      artifact: npm-packages
```
<!-- SPDX-SnippetEnd -->

Put the job that uploads `npm-packages` in the `release` job's `needs:`, so that no release goes out without its packages.

## Connect the project to npm

npm lets a workflow publish a package without a token once the package has a [trusted publisher](https://docs.npmjs.com/trusted-publishers): a repository and a workflow that npm takes versions from. In your clone, see what the command would do, and then have it done:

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

It takes the packages from your `package.json`, or, in a project without one, from the `.tgz` files that `fledge build` left in `dist/`. You can also give it their names: `cutter connect npm @acme/invoice`.

```text
cutter connect npm will, for acme/invoice and its workflow ci.yml:
  @acme/invoice  put a placeholder on npm, and have npm trust ci.yml to publish it
The packages are those of package.json.
You aren't logged in to npm. This logs you in, and out again at the end.
npm asks for your second factor before it changes anything.
```

In a repository of several packages that release apart, give the names, since the command looks for one project: `cutter connect npm @acme/invoice @acme/receipt`.

When npm asks for your second factor, open the link that the command shows, and choose there to skip it for the next 5 minutes. Without that, npm asks again for each request.

npm trusts a workflow only for a package that it has. So a package that isn't there yet gets a **placeholder**, version `0.0.0-setup`, which says on its page that nothing is out yet. No package manager installs it: they stop with an error, until your first release takes its place.

## Release within 2 days

> [!WARNING]
> npm forgets a trusted publisher that publishes nothing within 2 days. The command ends with the date and time.

Before then, do one of these:

- **Release a version,** as you always do. The `npm` job publishes it.
- **When your newest release came before the setup,** open its CI run on GitHub, and run the `npm` job there again. GitHub lets you do that for 30 days after the run.

For an app with a package for each platform, the job publishes the platforms' packages, waits until npm shows them, and then publishes the main package. npm can take some minutes to show a package, and the job runs for that long: [Waiting for npm](../reference/npm.md#waiting-for-npm).

From the first version on, npm keeps the trust, and each release publishes itself. The job's summary has a line for each package, such as `Published @acme/invoice 0.4.0 to npm.`

## When something is missing

When Cutter can't publish a release, it files one issue in your repository, titled ``Cutter can't publish `v0.4.0` to npm``, which has the reason and what to do. For a setup that is missing or that npm has forgotten, it has the whole command to run. [What a run says](../reference/npm.md#what-a-run-says) lists every reason.

Run `cutter connect npm` again whenever you add a platform or a package, or rename the file of your CI workflow. It leaves alone every package that a version has come from.

## See what Cutter would publish

To see which packages a build would put on npm before you release it, let yourself ask for it when you start the workflow by hand:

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

2. In the `npm` job, start it for that input too: `if: needs.release.outputs.published == 'true' || inputs.preview`.
3. When the job is in a GitHub environment, as [Let only some runs publish](#let-only-some-runs-publish) sets up, open your repository's **Settings**, **Environments**, `npm`, and allow the branch that you want to try, such as `try-my-package`. GitHub fails the job on a branch that the environment's rules leave out.
4. Push your work to that branch, and start the workflow there: `gh workflow run ci.yml --ref try-my-package -f preview=true`.

The job's summary then has a line for each package, such as `Cutter would publish @acme/invoice 0.4.0 to npm, with the tag latest.`, or `npm has @acme/invoice 0.4.0 already.` for a version that npm has. Cutter releases nothing from such a branch. On trunk, a run that passes releases what your changelog calls for, and the job publishes that. In a run where nobody asked for a preview, and that didn't release anything, GitHub skips the job. If you allowed the branch in an environment, take it out of the rules afterward: while it is there, a workflow on it can publish your packages.

## Let only some runs publish

npm compares your repository and the file name of your CI workflow. So any job of that workflow that has `id-token: write` can publish, in a run for any branch or tag. To limit that to the runs you choose, keep the job in a GitHub environment:

1. In your repository's **Settings**, open **Environments**, and create one named `npm`. Under **Deployment branches and tags**, allow trunk, your `release/*` branches, and your `v*` tags. Don't add a required reviewer or a wait timer, since each run of the job would wait for it.
2. Give the job the input `environment: npm`, under `with:`.
3. Run `cutter connect npm`. It reads the environment from the job, and has npm trust that one.
4. When you had connected the project before, npm still trusts the workflow without the environment, and `cutter` never takes that away. For each package, find that trusted publisher's ID, and delete it:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   npm trust list @acme/invoice
   npm trust revoke @acme/invoice --id ID
   ```
   <!-- SPDX-SnippetEnd -->

## What this guide doesn't cover

- **Attaching the packages to the GitHub release.** Cutter leaves them out on purpose.
- **Publishing to another registry than npm's,** such as GitHub Packages. For RubyGems.org and PyPI: [Push your gem to RubyGems.org](push-gems.md), [Publish your wheels to PyPI](publish-to-pypi.md).
- **The artifact of a repository whose packages release apart.** One job publishes each package's release, from the folder of the artifact that is named by its tag prefix: [`artifact`](../reference/npm.md#artifact).
- **Why it works this way,** with a placeholder, and with a job that stays green when npm refuses a package: [Packages go out after the release](../explanation/releases.md#packages-go-out-after-the-release).
