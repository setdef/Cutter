# The npm workflow

`setdef/Cutter/.github/workflows/npm.yml` is a reusable workflow. A job of your CI workflow that runs after the `release` job calls it with `uses:`. For each release that the run published, whatever its version, it publishes the npm packages that the run built, with [trusted publishing](https://docs.npmjs.com/trusted-publishers): npm gives the job a token for its GitHub Actions token, and you don't store an npm token anywhere. [Publish your packages to npm](../how-to/publish-to-npm.md) has the steps to set it up.

## Calling it

Call it from a job that needs your `release` job, and only when that job published a release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  npm:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/npm.yml@v2.12.2
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      artifact: npm-packages
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says, the same one as in the `release` job.

The job starts after `release` has ended, so the `release` job's check of the run's other jobs doesn't count it. Keep the `if:` line: without it, the job takes a runner in every run of your CI workflow. To see what a build would publish before you release it, [add to the line](../how-to/publish-to-npm.md#see-what-cutter-would-publish), so that the job also runs when you ask for it.

## Set up npm

npm gives a token only for a package that has a trusted publisher with the job's repository, workflow, and environment. [`cutter connect npm`](cli.md#cutter-connect) sets that up for each package. By hand, it is in each package's settings on npmjs.com, once npm has the package:

| Field | Value |
| - | - |
| Organization or user | The owner of your repository, such as `acme`. |
| Repository | Your repository's name, such as `invoice`. |
| Workflow filename | Your CI workflow's file, such as `ci.yml`, and not Cutter's `npm.yml`. |
| Environment name | Empty, or the value of your [`environment`](#inputs) input. |
| Allowed actions | `npm publish` has to be allowed. npm's default, `npm stage publish` alone, holds each version until a person approves it. |

npm compares the workflow that calls, where RubyGems.org compares the one that is called. When you rename the file of your CI workflow, run `cutter connect npm` again. npm compares each field exactly, the letters' case included.

npm forgets a trusted publisher through which nothing is published within 2 days. After the first version, it stays. [Packages go out after the release](../explanation/releases.md#packages-go-out-after-the-release) says why setting npm up works this way.

## What a run does

For each release in the `releases` input, in its order, before the first package of any release goes out:

1. It takes the release's packages: the `.tgz` files of the [artifact](#artifact).
2. It checks each package's `package.json`. The version is the release's, the package isn't [restricted](#restricted-packages), and `repository` is your repository on GitHub. Another package that it requires at exactly its own version, as an app's main package requires those of its platforms, is in the artifact too, or on npm.
3. It asks npm for each package at that version. One that npm has from the same file counts as published. For one that npm has from another file, the run stops, since npm takes a version only once.
4. It asks GitHub for the job's token for the audience `npm:registry.npmjs.org`, and npm for a token in exchange, for every package that is left. When npm refuses one, the run publishes nothing of the release. As soon as Cutter has a token, it writes the workflow command `::add-mask::` with it to standard output, so that GitHub's runner hides it in the job's log.
Then it publishes the packages of all the releases together, each with `npm publish`, one after another:

1. First, the packages that require no other package it has yet to publish, such as those of an app's platforms.
2. Then it [waits](#waiting-for-npm) until npm shows those of them that another package requires, all at once.
3. Then the packages that required them, and so on, with a wait before each such layer.

When a package can't be published, or npm doesn't show it in time, the run holds back the packages that require it, and publishes the others.

So nobody installs an app whose platform's package isn't on npm yet: npm says nothing of a missing one, and the app's command then fails.

A release with a package that isn't on npm at the end gets a warning for each problem, and one issue titled ``Cutter can't publish `v0.4.0` to npm``, and the job succeeds. A red job after the release would send the [build cop](build-cop.md) after the commit that the run released. Put right what the issue says, then run the `npm` job of that run again: it publishes what npm lacks, and closes the issue once npm has every package of the release. GitHub lets you run a job again for 30 days after the run, as long as the run still has its artifact. No later run publishes that release by itself.

**npm publishes, and signs where a package was built.** The job downloads Node.js 26.15.1 with its npm 11.21.3 from nodejs.org, and checks the archive's SHA-256 before it runs anything of it. For a public package from a public repository, npm adds a [provenance statement](https://docs.npmjs.com/generating-provenance-statements) that says which commit and run it came from. npm runs none of the package's scripts, and reads no `.npmrc`.

### Waiting for npm

npm takes a package some time before it shows it, and has taken 25 minutes to show one. So the run waits for 60 minutes at most, asks npm every 10 seconds for each package that it hasn't shown, and goes on as soon as npm shows the last. It says once which packages it waits for.

A wait costs a runner minute for each minute that it lasts: an app whose platforms' packages npm shows after 12 minutes has a job of 12 minutes and the time to publish. The packages of all the releases of a run share one wait, and packages that require one another in more layers have a wait for each layer that another requires. GitHub ends the job after 360 minutes, the most that it allows a job on its runners, which is room for five waits of the full 60 minutes.

### Dist-tags

A dist-tag is a name for a version on npm. `npm install invoice` takes the one named `latest`.

| The version | Its tag |
| - | - |
| Higher than the version that is `latest` | `latest` |
| A pre-release, such as `2.0.0-beta.1` | `beta` |
| Lower than the version that is `latest`, as a patch from `release/1.0` after 1.1.0 | `release-1.0` |

So a person who asks for no version gets the highest release, and never a pre-release.

### Restricted packages

Cutter publishes packages that anyone may install, and `cutter connect npm` creates them so, those with a scope included. When `publishConfig.access` in a `package.json` is `restricted`, the run publishes nothing of the release. npm shows such a package to nobody without a login, and [the job's token can't read one](https://docs.npmjs.com/trusted-publishers), so Cutter can't tell which versions npm has, or which is `latest`.

> [!WARNING]
> **A package that is restricted on npm alone.** When its `package.json` doesn't say so, Cutter takes it for a package that npm doesn't have, and can give a patch of an older version the tag `latest`. Don't publish such a package with this workflow.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `releases` | string, required | | The [`releases`](release.md#outputs) output of your `release` job, passed as `needs.release.outputs.releases`. With `{}`, the run publishes nothing, and shows what it would publish. |
| `artifact` | string, required | | The name of the artifact that the calling run uploaded with its `.tgz` files: [`artifact`](#artifact). |
| `environment` | string | empty | The name of an environment of your repository that the job references, with the option `deployment: false`, so GitHub doesn't create a deployment. A trusted publisher with the environment's name matches the job's token only then, and the environment's rules for branches and tags decide which runs may publish. GitHub creates an environment that doesn't exist yet. Empty means none. |

The environment's rules apply to every run of the job. With a required reviewer or a wait timer, each run waits, and a deployment branch or tag rule has to allow trunk, your `release/X.Y` branches, and your version tags, as for the release workflow's [`app-environment`](release.md#a-github-app).

### `artifact`

Upload the packages in another artifact than the one you give the `release` job, whose every file is attached to the GitHub release.

The run takes each file whose name ends in `.tgz`, at any depth, and leaves out the others. When several builds wrote one package, as `fledge build` writes the main package on each platform, the files have to be the same.

In a repository of several [packages](release.md#packages) that release apart, put each one's `.tgz` files in a folder of the artifact named by its tag prefix, such as `invoice/`. A release with no such file gets a notice, since not every project of a repository has to be on npm. A run for one package's tag may upload its files with no folder.

## Permissions

Grant the calling job these three, and no others:

| Permission | Why |
| - | - |
| `contents: read` | To check out Cutter. |
| `id-token: write` | To ask GitHub for the job's token, which npm takes in exchange for one that publishes. |
| `issues: write` | To file, update, and close the issue of a release that isn't on npm. |

The workflow's job asks for all three, and GitHub doesn't start a run of your CI workflow whose calling job grants less: the whole run fails before any job starts.

## See what a run would publish

A run that didn't publish a release says in its summary what it would publish, in which order and with which dist-tag, and publishes nothing:

```text
Cutter would publish @acme/invoice-linux-x64 0.4.0 to npm, with the tag latest.
Cutter would publish @acme/invoice 0.4.0 to npm, with the tag latest.
npm doesn't have @acme/invoice-linux-x64 yet. Within the 2 days before the release, run `cutter connect npm @acme/invoice-linux-x64`.
```

Such a run doesn't file an issue. It needs the artifact. [See what Cutter would publish](../how-to/publish-to-npm.md#see-what-cutter-would-publish) shows how to run the job only when you ask for it.

## What a run says

Each warning starts with `Cutter can't publish v0.4.0 to npm: `, and Cutter files the release's issue for it.

| Message | Kind | Cause |
| - | - | - |
| `npm has @acme/invoice 0.4.0 already, so Cutter published nothing of it` | notice | An earlier run of the job published the package. |
| `the artifact npm-packages holds no .tgz file of invoice/v0.4.0, or this run didn't upload it, so Cutter published nothing of it to npm` | notice | In a repository of several packages, this one has nothing for npm. |
| `npm doesn't let ci.yml of acme/invoice publish @acme/invoice, so Cutter published nothing` | warning | npm didn't give a token for any package that the message lists. The package isn't on npm, or its trusted publisher is missing, is for another workflow or environment, or was forgotten after 2 days. |
| `@acme/invoice 0.4.0 needs @acme/invoice-linux-x64 0.4.0, which neither the artifact nor npm has: build it in the same run` | warning | A platform's package is missing. |
| `@acme/invoice 0.3.0 is no package of 0.4.0` | warning | The build didn't check out the commit that the cut workflow gave, or ignored the version workflow's `version` output. |
| `@acme/invoice has the access restricted in its publishConfig, so npm shows its versions to nobody without a login; Cutter publishes public packages alone` | warning | [Restricted packages](#restricted-packages) says why. |
| `@acme/invoice 0.4.0 doesn't state acme/invoice as its repository, and npm takes a package from a workflow only when it does: put https://github.com/acme/invoice in the repository of its package.json` | warning | `repository` is missing, or is another repository, or has other letters' case. |
| `npm has another file as @acme/invoice 0.4.0, and takes a version only once` | warning | Someone published the version from another build. Release the next version. |
| `the artifact npm-packages holds no .tgz file of v0.4.0, or this run didn't upload it` | warning | The run has no such artifact, or it holds no package. |
| `the artifact npm-packages holds @acme/invoice more than once, with different files` | warning | Two builds wrote the package, and not the same one. |
| `invoice.tgz is no gzipped tar` | warning | A file isn't a package. The message may also say that it holds no `package.json`, or one without a name or a version that npm takes. |
| `npm publish failed: 403 Forbidden - PUT https://registry.npmjs.org/invoice - ...` | warning | npm refused the package. The message has the first line of what npm says, up to 300 characters. |
| `Cutter held back @acme/invoice 0.4.0, since npm doesn't have @acme/invoice-linux-x64, which it needs` | warning | Another package of the release couldn't be published. |
| `npm took @acme/invoice-linux-x64 0.4.0, and hasn't shown it after 60 minutes` | warning | npm took the package, and still answered that it doesn't have the version, or didn't answer. Once npm shows it, run the job again, which finishes the release. |
| `npm answered 503 to GET /@acme%2finvoice/0.4.0` | warning | A request to npm failed. The message has npm's status, and nothing of its answer. |
| `GitHub gave this job no ID token: grant id-token: write to the job that calls Cutter's workflow` | warning | The job's environment has no URL or token to ask GitHub for its token with. |
| `Node.js, which npm runs on, could not be downloaded` | warning | The download from nodejs.org failed, or its SHA-256 differs. |
| `the releases input is no object of releases with tags, as the release workflow's releases output is` | warning | The `releases` input isn't the release workflow's output. Cutter files an issue titled `Cutter can't tell which releases to publish to npm`. |
| `Cutter or its Ruby could not be downloaded, so nothing went to npm; run the npm job of this run again` | warning | A download at the start of the job failed. Cutter can't file an issue without them, so only the run's page says so. |

In a run for a branch, neither a failed download nor an issue that GitHub refuses to file fails the job. In a run for a tag, such as `v1.0.0`, both do, as for the release workflow: [Issues for a person](release.md#issues-for-a-person).

## What it doesn't do

- **Put a package on npm for the first time.** `cutter connect npm` does.
- **Attach a package to the GitHub release.**
- **Publish a [restricted package](#restricted-packages).**
- **Build, or run your code.** It publishes files that your jobs built and tested.
- **Remove or deprecate a version.** npm keeps what it took.
- **Publish to another registry than npm's.**
- **Publish a release on a later run.** Only the run that published a release, or that run's `npm` job run again, publishes it.

## Cost

A run downloads Cutter, its Ruby, Node.js (35 MB), and the artifact. For each package, it makes two or three requests to npm before the publish, one exchange, and the requests of `npm publish`, and for a package that another requires, one request every 10 seconds until npm shows it. Most of the job's time can be [that wait](#waiting-for-npm).
