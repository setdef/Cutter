# The Scoop workflow

`setdef/Cutter/.github/workflows/scoop.yml` is a reusable workflow. A job of your CI workflow that runs after the `release` job calls it with `uses:`. For each release that the run published, it puts the version, addresses, and hashes of the release's files in your project's Scoop manifest, in a bucket of yours, or writes the first manifest. [Publish your program through Scoop](../how-to/publish-to-scoop.md) has the steps to set it up.

## Calling it

Call it from a job that needs your `release` job, and only when that job published a release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  scoop:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/scoop.yml@v2.12.2
    permissions:
      contents: read
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      environment: scoop
    secrets:
      bucket-key: ${{ secrets.SCOOP_BUCKET_KEY }}
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says, the same one as in the `release` job.

The job starts after `release` has ended, so the `release` job's check of the run's other jobs doesn't count it. Keep the `if:` line: without it, the job takes a runner in every run of your CI workflow. To see what a build would change before you release it, [add to the line](../how-to/publish-to-scoop.md#see-what-cutter-would-publish), so that the job also runs when you ask for it.

## What a run does

For each release in the `releases` input, in its order:

1. It leaves out a pre-release, such as `v2.0.0-beta.1`, with a notice.
2. It lists the files of the release that GitHub has published, with the SHA-256 digest that GitHub gives for each, and fetches the bucket.
3. It finds the project's manifests: those with a `url` that is the address of a file of one of your releases, at the top of the manifest or under `architecture`. It reads the `.json` files in the bucket's `bucket` folder, or all of them where there is no such folder. In a repository of several [packages](release.md#packages), only the addresses of the same package's releases count. When there are none, it [writes the first one](#the-first-manifest).
4. Of several manifests of the project, it [changes](#what-changes-in-a-manifest) those at the highest version among them, when that version is lower than the release's. A manifest that is behind the others stays as it is.
5. It has [Scoop's check](#scoops-check) read each changed manifest.
6. It pushes one commit to the bucket's default branch, such as `invoice 0.5.0`, by `github-actions[bot]`. When someone pushed to the bucket first, it starts again from step 2, three times at most. It never pushes with force.

A release that a run can't put in the bucket gets a warning for each problem, and one issue titled ``Cutter can't publish `v0.5.0` to Scoop``, and the job succeeds. The bucket stays as it was. A red job after the release would send the [build cop](build-cop.md) after the commit that the run released. Put right what the issue says, then run the `scoop` job of that run again, which closes the issue once the release is in the bucket. No later run publishes that release by itself. Once a later release is in the bucket, Cutter closes the issue.

### What changes in a manifest

- **`version`** becomes the release's.
- **Each `url` of a file of your releases,** and the `hash` that goes with it: the one at the same place in the list of hashes. The tag becomes the release's, and so does the version in a file's name, but not where it is within a longer number, as `1.2.0` is in `4.1.2.0`. A fragment at the end of an address, such as `#/dl.zip`, by which Scoop names the download, stays. The hash is the SHA-256 in hexadecimal digits.
- **A folder in `extract_dir`** whose name has the version before.

Every other byte stays, line endings included. `checkver` and `autoupdate` stay as they are. When one of the addresses is of a file that the release lacks, nothing changes, and you get an issue.

A manifest that has a comment or a trailing comma isn't JSON, and Cutter doesn't find addresses in it.

### The first manifest

Cutter writes `bucket/invoice.json` for a release with zips of the program `invoice` whose names end in `-x64-mingw-ucrt.zip` or `-aarch64-mingw-ucrt.zip`, the latter for `arm64`. A zip whose name has the release's version before the platform, such as `invoice-0.4.0-x64-mingw-ucrt.zip`, doesn't count, since a manifest's name can't have a version that each release changes. If every zip's name has the version, name the zips without it, or write the first manifest yourself. Cutter keeps your manifest in step, whatever its files are called. The manifest's file name is the program's, in lowercase. A bucket that keeps its manifests beside its other files, with no `bucket` folder, gets it there. A release with zips of several programs gets a manifest for each.

The manifest takes each zip's one top folder to be named as the zip without `.zip`, and the program to be `invoice.exe` in it, which `bin` gives as the command. Its description and license are your repository's on GitHub. With no license that GitHub can tell for certain, such as a GNU license, whose "only" or "or later" GitHub doesn't say, it says `Unknown`. It has no `checkver` and no `autoupdate`: Cutter updates it.

### Scoop's check

The job checks each changed manifest with the validator and the schema that [Scoop's bucket tests](https://github.com/ScoopInstaller/Scoop/blob/master/test/Import-Bucket-Tests.ps1) use, from one commit of Scoop that Cutter pins, under the PowerShell of GitHub's runner. It runs nothing of the manifest. A manifest goes in the bucket when the check finds nothing in it, or nothing that it doesn't find in the manifest that is there, on the same line. So a fault of yours from before doesn't hold a version back. A first manifest has to pass whole.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `releases` | string, required | | The [`releases`](release.md#outputs) output of your `release` job, passed as `needs.release.outputs.releases`. With `{}`, the run changes nothing. |
| `bucket` | string | empty | The owner and name of the bucket's repository, such as `acme/scoop-tools`. Empty means `scoop-bucket` of your repository's owner. It has to be public. |
| `artifact` | string | empty | The name of the artifact with your zips, for [a preview](#see-what-a-run-would-publish). A run that released something doesn't read it. |
| `environment` | string | empty | The name of an environment of your repository that the job references, with the option `deployment: false`, so GitHub doesn't create a deployment. The `bucket-key` secret can be in it, and its rules for branches and tags then decide which runs can read the key. GitHub creates an environment that doesn't exist yet. Empty means none. |

With a required reviewer or a wait timer in the environment, each run of the job waits.

## Secrets

| Secret | What it is |
| - | - |
| `bucket-key`, required | The private key of a [deploy key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys) of the bucket that may write there, as `ssh-keygen` writes it. [`cutter connect scoop`](cli.md#scoop) makes it. |

Pass the secret by name, also when it is in the environment. Then GitHub gives the job the environment's.

## Permissions

Grant the calling job these two, and no others:

| Permission | Why |
| - | - |
| `contents: read` | To read the release, and to check out Cutter. |
| `issues: write` | To file, update, and close the issue of a release that isn't in the bucket. |

The workflow's job asks for both, and GitHub doesn't start a run of your CI workflow whose calling job grants less: the whole run fails before any job starts.

## See what a run would publish

With the `artifact` input, a run that didn't publish a release says in its summary what it would do, after Scoop's check, and changes nothing:

```text
Cutter would put the next release in bucket/invoice.json, which is at 0.4.0, for Scoop, in acme/scoop-bucket.
```

It doesn't file an issue. In a repository of several packages, it takes each package's files from the folder of the artifact named by its [tag prefix](release.md#several-packages-from-one-run). [See what Cutter would publish](../how-to/publish-to-scoop.md#see-what-cutter-would-publish) shows how to run the job only when you ask for it.

## What a run says

Each warning starts with `Cutter can't publish v0.5.0 to Scoop: `, and Cutter files the release's issue for it.

| Message | Kind | Cause |
| - | - | - |
| `acme/scoop-bucket has invoice 0.5.0, so Cutter changed nothing there for v0.5.0` | notice | The manifest has the version, as after a run of the job again, or a higher one. |
| `v2.0.0-beta.1 is a pre-release, which nobody gets who asks for no version, so Cutter leaves it out of Scoop, in acme/scoop-bucket` | notice | `scoop update` gives everyone the manifest's version. |
| `the release invoice/v0.5.0 has no file that a program is installed from there, so Cutter published nothing of it to Scoop, in acme/scoop-bucket` | notice | In a repository of several packages, this one has no manifest, and no zip for a first one. |
| `the release v0.5.0 has no file that a program is installed from there` | warning | No manifest of the bucket has an address of your releases, and the release has no zip for [a first one](#the-first-manifest). |
| `the name invoice-0.5.0-x64-mingw-ucrt.zip has the version before the platform; name the archive without it, or write the first manifest by hand` | warning | No manifest of the bucket has an address of your releases, and each zip for [a first one](#the-first-manifest) has the version in its name. In a repository of several packages, it is a notice that starts `Cutter published nothing of the release invoice/v0.5.0 to Scoop, in acme/scoop-bucket, since`. |
| `the release v0.5.0 has no file invoice-aarch64-mingw-ucrt.zip` | warning | The manifest has an address of a file that this release lacks. Attach the file to later releases, or take the address out of the manifest. |
| `https://github.com/acme/invoice/releases/download/v0.4.0/invoice-x64-mingw-ucrt.zip has no hash` | warning | The manifest has to give each file's hash, at the same place in the list as the address. |
| `bucket/invoice.json is there, and has no address of a release of acme/invoice that Cutter can read; write each address in it whole` | warning | The manifest with your program's name is of another project, isn't JSON, or has its addresses only under `autoupdate`. |
| `bucket/invoice.json: Property 'nope' has not been defined and the schema does not allow additional properties, on line 4` | warning | Scoop's check found a fault that the manifest there doesn't have. |
| `Scoop's check failed, and gave no reason that Cutter can read` | warning | The check didn't run to its end. The log has what PowerShell wrote. |
| `GitHub gives no SHA-256 of invoice-x64-mingw-ucrt.zip` | warning | GitHub has no digest of the file. |
| `GitHub shows this job no repository acme/scoop-bucket; it has to be there, and public` | warning | The bucket is missing or private. [`cutter connect scoop`](cli.md#scoop) makes it. |
| `the secret with the deploy key is empty` | warning | The secret is missing where the job looks for it, such as in the repository and not in the environment. |
| `git push failed, as it does once the deploy key is gone from the repository; the log has git's words` | warning | GitHub didn't take the key. Run `cutter connect scoop`, then the job again. |
| `GitHub refused the push to main: ...` | warning | The bucket's branch has a rule against such a push. In a ruleset, add deploy keys to the bypass list. |
| `acme/scoop-bucket moved under every try to push to it` | warning | Others pushed to the bucket three times meanwhile. Run the job again. |
| `GitHub has no published release of v0.5.0` | warning | The release was deleted, or is a draft. |
| `GitHub answered 502 to GET /repos/acme/invoice/releases/tags/v0.5.0` | warning | A request to GitHub failed. |
| `the releases input is no object of releases with tags, as the release workflow's releases output is` | warning | The `releases` input isn't the release workflow's output. Cutter files an issue titled `Cutter can't tell which releases to publish to Scoop`. |
| `Cutter, its Ruby, or Scoop's check could not be downloaded, so Cutter changed no manifest; run the scoop job of this run again` | warning | A download at the start of the job failed. Only the run's page says so. |

In a run for a branch, neither a failed download nor an issue that GitHub refuses to file fails the job. In a run for a tag, such as `v1.0.0`, both do, as for the release workflow: [Issues for a person](release.md#issues-for-a-person).

## What it doesn't do

- **Make the bucket or the key.** `cutter connect scoop` does.
- **Install or run your program,** on Windows or anywhere. The check reads the manifest alone.
- **Delete a manifest,** or a version of one.
- **Publish a release on a later run.** Only the run that published a release, or that run's `scoop` job run again, does.

## Cost

A run takes one job on a Linux runner, and no Windows runner. It downloads Cutter, its Ruby, and about 1 MB of Scoop's check. PowerShell checks a manifest in about a second.
