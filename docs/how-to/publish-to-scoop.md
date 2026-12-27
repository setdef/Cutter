# Publish your program through Scoop

In this guide, you set your repository up so that `scoop update` gives people on Windows each version you release. You run one command and say yes once. After that, nobody edits a manifest. A **manifest** is the file by which [Scoop](https://scoop.sh) installs a program, and a **bucket** is a repository on GitHub with manifests.

You need:

- a public project that Cutter releases, as in [Getting started](../getting-started.md);
- a program in a zip for each kind of Windows computer, such as [Fledge](https://github.com/setdef/Fledge) builds;
- `cutter` ([Get the command line](get-cutter.md)), and `gh`, [GitHub's command line](https://cli.github.com), logged in as someone who may create a repository for the owner of your project and change your project's settings.

## Attach the zips to your releases

Cutter publishes the files of your GitHub releases. Have your CI build a zip for each platform, and put them in the artifact that you give the `release` job, as [Build for several platforms](publish-ci-artifacts.md#build-for-several-platforms) shows. For Cutter to write your first manifest, name each one for your program and one of these platforms, with no version before the platform:

| Zip | For |
| - | - |
| `invoice-x64-mingw-ucrt.zip` | Windows on x64 |
| `invoice-aarch64-mingw-ucrt.zip` | Windows on ARM64 |

Each has one folder at its top, named as the zip without `.zip`, such as `invoice-x64-mingw-ucrt`, with `invoice.exe` in it and whatever the program needs beside it. Leave out a platform you don't build for.

If your zips look otherwise, write `bucket/invoice.json` yourself, once, as [Fledge's guide](https://github.com/setdef/Fledge/blob/trunk/docs/how-to/package-managers.md#scoop) shows. Cutter keeps it in step from then on.

## Add the job

Add a job to the CI workflow that calls Cutter's release workflow, and pin it at the same release of Cutter as your `release` job:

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

Your manifests go in the repository `scoop-bucket` of your project's owner, here `acme/scoop-bucket`. To use another bucket, add `bucket: acme/scoop-tools` under `with:`. Several projects can share one bucket.

## Connect the project to its bucket

In your clone, see what the command would do, and then have it done:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect scoop --dry-run
cutter connect scoop
```
<!-- SPDX-SnippetEnd -->

```text
cutter connect scoop will, for acme/invoice and its workflow ci.yml:
  acme/scoop-bucket    make the public repository
  environment scoop    make or limit it for runs of trunk, release/*, v* alone, unless it has branch rules
  SCOOP_BUCKET_KEY     make a deploy key that may write to acme/scoop-bucket, and keep it as this secret, unless both are there
  bucket/invoice.json  write it for 0.4.0
The key can change every file of acme/scoop-bucket, and reaches no other repository. It doesn't end. To take it
back, delete it at https://github.com/acme/scoop-bucket/settings/keys.
cutter does this as you, through gh, GitHub's command line, and never sees your login.
Do all of this on GitHub? [y/N]
```

Answer `y`. When it is done, commit the job, and push it to trunk. If your newest release came before the setup, people can install it from the bucket now. Without a release that has the zips, the plan has no line for the manifest, and the job writes it with your next release.

> [!NOTE]
> **An organization may not allow deploy keys,** and a new one doesn't. An owner turns them on in the organization's settings, under **Member privileges**, **Deploy keys**. Then run the command again.

## Tell people how to install it

Give them the bucket once, under a name of your choice, and the program's name:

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

Your next release changes the manifest, and `scoop update invoice` installs it. The summary of the `scoop` job says `Published invoice 0.5.0 to Scoop, in acme/scoop-bucket.`

To install an older version, a person asks Scoop for it, and Scoop finds it in the bucket's history:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```powershell
scoop install acme/invoice@0.4.0
```
<!-- SPDX-SnippetEnd -->

## Make the manifest yours

Edit the manifest in the bucket whenever you like, such as to add a `shortcuts` entry or a better description. With each release, Cutter changes the version, the addresses, and the hashes, and the folder in `extract_dir` when it has the version in its name. It leaves everything else as you wrote it.

Write each address whole, outside `autoupdate`. Cutter finds your project's manifests by the addresses of your releases in them:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```jsonc
// Wrong: Cutter doesn't find an address with $version, which is for Scoop's autoupdate.
"url": "https://github.com/acme/invoice/releases/download/v$version/invoice-x64-mingw-ucrt.zip"

// Right:
"url": "https://github.com/acme/invoice/releases/download/v0.4.0/invoice-x64-mingw-ucrt.zip"
```
<!-- SPDX-SnippetEnd -->

> [!WARNING]
> **Keep comments and trailing commas out of the manifest.** Scoop may read it, but it isn't JSON, so Cutter can't find your addresses in it and files an issue.

A copy of a manifest that you keep at an older version, such as `bucket/invoice1.json` at 1.4.0 beside `invoice.json` at 2.0.0, stays as it is: Cutter changes only the manifests at your project's highest version in the bucket. The copy doesn't get that line's patches either.

## When something is missing

When Cutter can't publish a release, it files one issue in your repository, titled ``Cutter can't publish `v0.5.0` to Scoop``, with the reason and what to do. The manifest in the bucket still installs the version before. [What a run says](../reference/scoop.md#what-a-run-says) lists every reason. Once a later release is in the bucket, Cutter closes the issue.

If someone deletes the deploy key or the secret, run `cutter connect scoop` again. It makes what is missing, and leaves the rest.

## See what Cutter would publish

To see whether your manifest takes a build before you release it, let yourself ask for it when you start the workflow by hand:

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

2. In the `scoop` job, start it for that input too: `if: needs.release.outputs.published == 'true' || inputs.preview`. Add the name of the artifact with your zips under `with:`, such as `artifact: release`.
3. In your repository's **Settings**, **Environments**, `scoop`, allow the branch that you want to try, such as `try-my-manifest`. GitHub fails the job on a branch that the environment's rules leave out.
4. Push your work to that branch, and start the workflow there: `gh workflow run ci.yml --ref try-my-manifest -f preview=true`.

The job's summary then says `Cutter would put the next release in bucket/invoice.json, which is at 0.4.0, for Scoop, in acme/scoop-bucket.`, or what keeps it out. Cutter releases nothing from such a branch, and changes nothing in the bucket. Take the branch out of the environment's rules afterward: while it is there, a workflow on it can read the key.

## Take the right to push back

1. On GitHub, open the bucket's **Settings**, then **Deploy keys**, and delete `Cutter, for the Scoop releases of acme/invoice`. An earlier `cutter` titled it `Cutter, for the releases of acme/invoice`. From then on, nobody can push with the key, whoever has a copy. Other projects have keys of their own, which go on working.
2. Remove the `scoop` job from your CI workflow, and delete the secret `SCOOP_BUCKET_KEY`.

## What this guide doesn't cover

- **Who could misuse the key:** [Scoop](../explanation/security.md#scoop), in Tokens and permissions. Read it before you share a bucket with people who may not write to your project.
- **Scoop's known buckets,** such as `main` and `extras`. Their maintainers decide what goes in them.
- **A private project.** Scoop downloads a release's files with no login, so it can't install them.
- **WinGet,** which comes with Windows: [Publish your app to WinGet](publish-to-winget.md).
- **macOS and Linux:** [Publish your program through Homebrew](publish-to-homebrew.md).
- **Package registries:** [Push your gem to RubyGems.org](push-gems.md), [Publish your packages to npm](publish-to-npm.md), [Publish your wheels to PyPI](publish-to-pypi.md).
