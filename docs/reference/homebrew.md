# The Homebrew workflow

`setdef/Cutter/.github/workflows/homebrew.yml` is a reusable workflow. A job of your CI workflow that runs after the `release` job calls it with `uses:`. For each release that the run published, it puts the version, addresses, and hashes of the release's files in your project's formula, in a tap of yours, or writes the first formula. [Publish your program through Homebrew](../how-to/publish-to-homebrew.md) has the steps to set it up.

## Calling it

Call it from a job that needs your `release` job, and only when that job published a release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  homebrew:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/homebrew.yml@v2.11.2
    permissions:
      contents: read
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      environment: homebrew
    secrets:
      tap-key: ${{ secrets.HOMEBREW_TAP_KEY }}
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says, the same one as in the `release` job.

The job starts after `release` has ended, so the `release` job's check of the run's other jobs doesn't count it. Keep the `if:` line: without it, the job takes a runner in every run of your CI workflow. To see what a build would change before you release it, [add to the line](../how-to/publish-to-homebrew.md#see-what-cutter-would-publish), so that the job also runs when you ask for it.

## What a run does

For each release in the `releases` input, in its order:

1. It leaves out a pre-release, such as `v2.0.0-beta.1`, with a notice.
2. It lists the files of the release that GitHub has published, with the SHA-256 digest that GitHub gives for each, and fetches the tap.
3. It finds the project's formulas: those with a `url` that is the address of a file of one of your releases, as in `https://github.com/acme/invoice/releases/download/v0.4.0/invoice-arm64-darwin.tar.gz`. In a repository of several [packages](release.md#packages), only the addresses of the same package's releases count. When there are none, it [writes the first one](#the-first-formula).
4. It [changes each formula](#what-changes-in-a-formula) that has a lower version, and none that has the version or a higher one.
5. It has [Homebrew check](#homebrews-check) each changed formula.
6. It pushes one commit to the tap's default branch, such as `invoice 0.5.0`, by `github-actions[bot]`. When someone pushed to the tap first, it starts again from step 2, three times at most. It never pushes with force.

A release that a run can't put in the tap gets a warning for each problem, and one issue titled ``Cutter can't publish `v0.5.0` to Homebrew``, and the job succeeds. The tap stays as it was. A red job after the release would send the [build cop](build-cop.md) after the commit that the run released. Put right what the issue says, then run the `homebrew` job of that run again, which closes the issue once the release is in the tap. No later run publishes that release by itself. Once your formulas are past it with a later release, Cutter closes the issue. It stays open while a formula such as `invoice@1.1` still lacks that release.

### What changes in a formula

- **Each `url` of a file of your releases,** and the `sha256` after it. The tag becomes the release's, and so does the version in a file's name, but not where it is within a longer number, as `1.2.0` is in `4.1.2.0`.
- **A `version` line** that states the version before.
- **A `revision` line** goes, since Homebrew counts with it the rebuilds of one version.

Every other byte stays. When one of the addresses is of a file that the release lacks, nothing changes, and you get an issue. A formula with a `bottle` block isn't changed either.

A formula whose name has a version, such as `invoice@1.1`, gets only the releases of that version: 1.1.1 and later ones of 1.1. So a patch of an older version never goes in `invoice` once that has a higher one.

### The first formula

Cutter writes `Formula/invoice.rb` for a release with archives of the program `invoice` whose names end in `-arm64-darwin.tar.gz`, `-x86_64-darwin.tar.gz`, `-x86_64-linux.tar.gz`, or `-aarch64-linux.tar.gz`. An archive whose name has the release's version before the platform, such as `invoice-0.4.0-arm64-darwin.tar.gz`, doesn't count, since a formula's name can't have a version that each release changes. If every archive's name has the version, name the archives without it, or write the first formula yourself. Cutter keeps your formula in step, whatever its files are called. A tap that keeps its formulas in `HomebrewFormula`, or beside its other files, gets it there. A release with archives of several programs gets a formula for each.

The formula installs the archive's whole folder where Homebrew keeps it off `PATH`, and links the program alone into `bin`. Its description and license are your repository's on GitHub. Cutter shortens or changes a description that Homebrew's check refuses, such as one that starts with "The". It leaves out a GNU license, since GitHub doesn't say whether yours is "only" or "or later". Its test checks that the program is there, and doesn't run it.

### Homebrew's check

The job runs `brew audit` on each changed formula, with the Homebrew of GitHub's runner, for macOS and Linux on both processors. A formula goes in the tap when the check finds nothing in it, or nothing that it doesn't find in the formula that is there. So a fault of yours from before, or a rule that Homebrew adds, doesn't hold a version back. A first formula has to pass whole.

The job never runs your program. It runs the formula, as Homebrew does to read it: [Homebrew](../explanation/security.md#homebrew), in Tokens and permissions, says what that means for a tap that you share.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `releases` | string, required | | The [`releases`](release.md#outputs) output of your `release` job, passed as `needs.release.outputs.releases`. With `{}`, the run changes nothing. |
| `tap` | string | empty | The owner and name of the tap's repository, such as `acme/homebrew-tools`. Empty means `homebrew-tap` of your repository's owner. It has to be public. |
| `artifact` | string | empty | The name of the artifact with your archives, for [a preview](#see-what-a-run-would-publish). A run that released something doesn't read it. |
| `environment` | string | empty | The name of an environment of your repository that the job references, with the option `deployment: false`, so GitHub doesn't create a deployment. The `tap-key` secret can be in it, and its rules for branches and tags then decide which runs can read the key. GitHub creates an environment that doesn't exist yet. Empty means none. |

With a required reviewer or a wait timer in the environment, each run of the job waits.

## Secrets

| Secret | What it is |
| - | - |
| `tap-key`, required | The private key of a [deploy key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys) of the tap that may write there, as `ssh-keygen` writes it. [`cutter connect homebrew`](cli.md#homebrew) makes it. |

Pass the secret by name, also when it is in the environment. Then GitHub gives the job the environment's.

## Permissions

Grant the calling job these two, and no others:

| Permission | Why |
| - | - |
| `contents: read` | To read the release, and to check out Cutter. |
| `issues: write` | To file, update, and close the issue of a release that isn't in the tap. |

The workflow's job asks for both, and GitHub doesn't start a run of your CI workflow whose calling job grants less: the whole run fails before any job starts. The job turns off its access to your repository's caches, with `cache-mode: none`.

## See what a run would publish

With the `artifact` input, a run that didn't publish a release says in its summary what it would do, after Homebrew's check, and changes nothing:

```text
Cutter would put the next release in Formula/invoice.rb, which is at 0.4.0, for Homebrew, in acme/homebrew-tap.
```

It doesn't file an issue. In a repository of several packages, it takes each package's files from the folder of the artifact named by its [tag prefix](release.md#several-packages-from-one-run). [See what Cutter would publish](../how-to/publish-to-homebrew.md#see-what-cutter-would-publish) shows how to run the job only when you ask for it.

## What a run says

Each warning starts with `Cutter can't publish v0.5.0 to Homebrew: `, and Cutter files the release's issue for it.

| Message | Kind | Cause |
| - | - | - |
| `acme/homebrew-tap has invoice 0.5.0, so Cutter changed nothing there for v0.5.0` | notice | The formula has the version, as after a run of the job again, or a higher one. |
| `v2.0.0-beta.1 is a pre-release, which nobody gets who asks for no version, so Cutter leaves it out of Homebrew, in acme/homebrew-tap` | notice | A formula has one version, which everyone gets. |
| `the release invoice/v0.5.0 has no file that a program is installed from there, so Cutter published nothing of it to Homebrew, in acme/homebrew-tap` | notice | In a repository of several packages, this one has no formula, and no archive for a first one. |
| `the release v0.5.0 has no file that a program is installed from there` | warning | No formula of the tap has an address of your releases, and the release has no archive for [a first one](#the-first-formula). |
| `the name invoice-0.5.0-arm64-darwin.tar.gz has the version before the platform; name the archive without it, or write the first formula by hand` | warning | No formula of the tap has an address of your releases, and each archive for [a first one](#the-first-formula) has the version in its name. In a repository of several packages, it is a notice that starts `Cutter published nothing of the release invoice/v0.5.0 to Homebrew, in acme/homebrew-tap, since`. |
| `the release v0.5.0 has no file invoice-x86_64-linux.tar.gz` | warning | The formula has an address of a file that this release lacks. Attach the file to later releases, or take the address out of the formula. |
| `https://github.com/acme/invoice/releases/download/v0.4.0/invoice-arm64-darwin.tar.gz has no sha256 after it` | warning | The formula has to state each file's hash. |
| `Formula/invoice.rb is there, and has no address of a release of acme/invoice that Cutter can read; write each address in it whole` | warning | The formula with your program's name is of another project, or works its addresses out. |
| `Formula/invoice.rb has a bottle block, whose files are of the version before; Cutter updates only a formula that installs the release's files` | warning | A bottle is a file that Homebrew built, and Cutter builds none. |
| `Formula/invoice.rb: Description is too long. It should be less than 80 characters. The current length is 91., for linux on intel` | warning | Homebrew's check found a fault that the formula there doesn't have. |
| `brew audit failed, and gave no reason that Cutter can read` | warning | The check didn't run to its end. The log has what Homebrew wrote. |
| `GitHub gives no SHA-256 of invoice-arm64-darwin.tar.gz` | warning | GitHub has no digest of the file. |
| `GitHub shows this job no repository acme/homebrew-tap; it has to be there, and public` | warning | The tap is missing or private. [`cutter connect homebrew`](cli.md#homebrew) makes it. |
| `the secret with the deploy key is empty` | warning | The secret is missing where the job looks for it, such as in the repository and not in the environment. |
| `git push failed, as it does once the deploy key is gone from the repository; the log has git's words` | warning | GitHub didn't take the key. Run `cutter connect homebrew`, then the job again. |
| `GitHub refused the push to main: ...` | warning | The tap's branch has a rule against such a push. In a ruleset, add deploy keys to the bypass list. |
| `acme/homebrew-tap moved under every try to push to it` | warning | Others pushed to the tap three times meanwhile. Run the job again. |
| `GitHub has no published release of v0.5.0` | warning | The release was deleted, or is a draft. |
| `GitHub answered 502 to GET /repos/acme/invoice/releases/tags/v0.5.0` | warning | A request to GitHub failed. |
| `the releases input is no object of releases with tags, as the release workflow's releases output is` | warning | The `releases` input isn't the release workflow's output. Cutter files an issue titled `Cutter can't tell which releases to publish to Homebrew`. |
| `Cutter or its Ruby could not be downloaded, so Cutter changed no formula; run the homebrew job of this run again` | warning | A download at the start of the job failed. Cutter can't file an issue without them, so only the run's page says so. |

In a run for a branch, neither a failed download nor an issue that GitHub refuses to file fails the job. In a run for a tag, such as `v1.0.0`, both do, as for the release workflow: [Issues for a person](release.md#issues-for-a-person).

## What it doesn't do

- **Make the tap or the key.** `cutter connect homebrew` does.
- **Install or run your program.** Homebrew's check reads the formula alone.
- **Delete a formula,** or a version of one.
- **Update a cask,** Homebrew's file for a windowed app.
- **Publish a release on a later run.** Only the run that published a release, or that run's `homebrew` job run again, does.

## Cost

A run takes one job on a Linux runner. `brew audit` downloads the gems it needs, and its first check took 50 seconds on one computer, and each one after it 8. A formula in which the check finds a fault is checked again for each of four kinds of computer, and so is the one it would replace.
