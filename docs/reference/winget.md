# The WinGet workflow

`setdef/Cutter/.github/workflows/winget.yml` is a reusable workflow. A job of your CI workflow that runs after the `release` job calls it with `uses:`. For each release that the run published, it proposes the version to Microsoft, in a pull request in [microsoft/winget-pkgs](https://github.com/microsoft/winget-pkgs), the repository that WinGet installs from. Microsoft reviews each request, and may refuse it. [Publish your app to WinGet](../how-to/publish-to-winget.md) has the steps to set it up.

## Calling it

Call it from a job that needs your `release` job, and only when that job published a release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  winget:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/winget.yml@v2.11.0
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

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says, the same one as in the `release` job.

The job starts after `release` has ended, so the `release` job's check of the run's other jobs doesn't count it. Keep the `if:` line: without it, the job takes a Windows runner in every run of your CI workflow. To see what Cutter would propose, [add to the line](../how-to/publish-to-winget.md#see-what-cutter-would-propose), so that the job also runs when you ask for it.

## Settings

The job reads the package and the account from `winget` in [`.config/cutter.yml`](release.md#the-settings-file), at the run's commit:

| Key | What it is |
| - | - |
| `package` | The package's identifier on WinGet, such as `Acme.Invoice`: the publisher, the app, and up to six words more, with a period between. Each has up to 32 letters, digits, `_`, `+`, and `-`. |
| `account` | The GitHub account that proposes the versions, such as `acme-bot`. It has a fork of microsoft/winget-pkgs, called `winget-pkgs`. |

In a repository of several [packages](release.md#packages), the account is beside `packages`, once, and each package's identifier is in its entry. A package with no `winget` doesn't go to WinGet:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
winget:
  account: acme-bot
packages:
  - prefix: invoice/
    changelog: apps/invoice/CHANGELOG.md
    winget:
      package: Acme.Invoice
  - prefix: receipt/
    changelog: apps/receipt/CHANGELOG.md
```
<!-- SPDX-SnippetEnd -->

A release of Cutter from before this workflow refuses a file with the key `winget`, in every job that reads the file, the build cop's included. So pin the later release in all of them before you add it.

Cutter refuses a file with a `package` beside `packages`, with an identifier and no account, or with one identifier for two packages.

## What a run does

For each release in the `releases` input, in its order:

1. It leaves out a pre-release, such as `v2.0.0-beta.1`, with a notice, since WinGet would give it to everyone.
2. It asks which versions WinGet has, and which one your open request adds. It proposes nothing when WinGet has the version, or has or gets a higher one. A patch of an older version, such as 1.0.1 after 1.1.0, still goes out.
3. It writes the version's **manifests,** the files that tell WinGet about it: [What the manifests say](#what-the-manifests-say).
4. It has WinGet check them, with `winget validate`.
5. It puts them on a branch of the account's fork, and opens a request. When a request for an earlier version is open, the version goes into that one, which keeps its place and its review. A patch of an older version gets a request of its own.

A release that Cutter can't propose gets a warning for each problem, and one issue titled ``Cutter can't publish `v0.4.0` to WinGet``, and the job succeeds. A red job after the release would send the [build cop](build-cop.md) after the commit that the run released. Put right what the issue says, then run the `winget` job of that run again, which closes the issue once the version is proposed. GitHub lets you run a job again for 30 days after the run. No later run proposes that release. A later version takes its place, and closes its issue, once a request for it is open or merged, so the issue stays while the later release can't be proposed either. A pre-release closes no issue.

The job says that Microsoft reviews a version, and never that WinGet has it before Microsoft has merged the request.

### What the manifests say

**When WinGet has the package,** or a request adds it, Cutter takes the manifests of the highest version there. It changes the version, and each address and hash, and takes out the release notes and the release date. Everything else stays, whoever wrote it, so also what a reviewer changed in a request. Each address has to be one of a file of your releases, and the release has to have a file of that name, with the new version where the old name has the old one.

**For a package that WinGet doesn't have,** Cutter writes the first ones:

| What | Where it comes from |
| - | - |
| The publisher and the name | The words of the identifier |
| The license, the description, and the address | Your repository on GitHub. GitHub has to know the license, and the description has 3 to 256 characters. |
| The files, one for each of x64 and ARM64 | The release's [files for Windows](#files-that-cutter-takes) |
| The kind of a setup program | The words that NSIS or Inno Setup leaves in it |
| The program in a `.zip` | The `.exe` with whose name the archive's name starts, or the only one |

WinGet adds the program of a `.zip` to the `PATH`, under the program's name.

### Files that Cutter takes

Cutter goes by a file's name, whether or not [Fledge](https://github.com/setdef/Fledge) built it, in letters of either case:

- **The processor** is x64 for `x64`, `x86_64`, `x86-64`, `amd64`, or `win64`, and ARM64 for `arm64` or `aarch64`.
- **A `.zip` is for Windows** when its name has `win`, `win32`, `win64`, `windows`, `mingw`, or `msvc`.
- **A setup program** ends in `.exe`, and has `setup` or `install` in its name. When a release has one, Cutter leaves out every `.zip`.

It compares each file that it opens with the SHA-256 that GitHub gives for it. A release with two such files for one processor isn't proposed, since Cutter can't tell which one is your app. An MSI, an MSIX, and a bare `.exe` aren't either: [Propose a version by hand](../how-to/publish-to-winget.md#propose-a-version-by-hand).

## What Microsoft answers

Microsoft's checks and reviewers answer with labels on the request, an hour or days after the job has ended. No run of Cutter's waits for them. Instead, each run of your [build cop](build-cop.md) with `revert: true` reads them, for the releases of the last 30 days.

| What Microsoft says | What Cutter does |
| - | - |
| It merged the request, or WinGet has the version from somebody else | Closes the release's issue, if there is one. |
| Nothing yet, or a label that asks for nothing, such as `Needs-Attention` | Nothing. |
| A check failed for a reason that may pass: a label that starts with `Internal-Error`, or `Error-Analysis-Timeout`, `Error-Installer-Availability`, `Error-Hash-Mismatch`, `Validation-Hash-Verification-Failed`, `URL-Validation-Error`, `Validation-Open-Url-Failed`, or `Validation-Merge-Conflict` | Runs the `winget` job of the release's run again, which writes the request anew, twice at most for one label. After the same label a third time, it files an issue. |
| It closed the request because nobody answered, with `No-Recent-Activity` | Runs the job again, which opens another request, once. After that, it files an issue. |
| Something only a person settles: `Needs-CLA`, `Binary-Validation-Error`, `Validation-Defender-Error`, a label that starts with `Policy-Test-`, or `Changes-Requested`; or `Needs-Author-Feedback` or `Blocking-Issue` with no label of the row about checks | Files an issue. |
| It closed the request for any other reason | Files an issue. |

The issue is the same one that the job files, titled ``Cutter can't publish `v0.4.0` to WinGet``. It closes once Microsoft has merged the version, or a request with a later version that takes its place is open or merged.

**The build cop runs the job again only when that disturbs nothing:** at least 6 hours after GitHub created the release's run, while every branch it guards is green, and while no run of your CI workflow is queued or in progress. It does so once for each thing that Microsoft says, so a job that can't settle it doesn't run again and again.

**Without a build cop with `revert: true`,** nothing reads Microsoft's answer after the job has ended. `cutter connect winget` says so. The job's summary links the request.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `releases` | string, required | | The [`releases`](release.md#outputs) output of your `release` job, passed as `needs.release.outputs.releases`. With `{}`, the run proposes nothing, and shows [what it would propose](#see-what-a-run-would-propose). |
| `environment` | string | empty | The name of an environment of your repository that the job references, with the option `deployment: false`, so GitHub doesn't create a deployment. The `account-token` secret can be in it, and its rules for branches and tags then decide which runs can read the token. GitHub creates an environment that doesn't exist yet. Empty means none. |

With a required reviewer or a wait timer in the environment, each run of the job waits.

## Secrets

| Secret | What it is |
| - | - |
| `account-token` | A [classic personal access token](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens#personal-access-tokens-classic) of the account, with the scope `public_repo`. [`cutter connect winget`](cli.md#winget) stores it. Without it, the job files an issue. |

GitHub's fine-grained tokens can't open a request in a repository of somebody else's. Pass the secret by name, also when it is in the environment. Then GitHub gives the job the environment's.

## Permissions

Grant the calling job these two, and no others:

| Permission | Why |
| - | - |
| `contents: read` | To read the release and the settings file, and to check out Cutter. |
| `issues: write` | To file, update, and close the issue of a release that isn't proposed. |

The workflow's job asks for both, and GitHub doesn't start a run of your CI workflow whose calling job grants less: the whole run fails before any job starts.

## See what a run would propose

With `{}` as `releases`, a run says in its summary what Cutter would propose for the newest release of each package, after WinGet's check, and changes nothing. It starts with `Cutter would propose Acme.Invoice 0.4.0 to Microsoft, with these manifests:`, and has the text of each. It works without the token, and doesn't file an issue. [See what Cutter would propose](../how-to/publish-to-winget.md#see-what-cutter-would-propose) shows how to run the job only when you ask for it.

## What a run says

Each warning starts with `Cutter can't publish v0.4.0 to WinGet: `, and Cutter files the release's issue for it.

| Message | Kind | Cause |
| - | - | - |
| `Microsoft reviews Acme.Invoice 0.4.0: https://github.com/microsoft/winget-pkgs/pull/NUMBER` | notice | The request is open. |
| `WinGet has Acme.Invoice 0.4.0.` | notice | Microsoft has merged the version. |
| `WinGet has or gets a newer version than Acme.Invoice 0.4.1.` | notice | A higher version is there, or in the open request. |
| `Cutter doesn't propose the pre-release v2.0.0-beta.1 to WinGet.` | notice | WinGet would give it to everyone. |
| `Microsoft waits for you in https://github.com/microsoft/winget-pkgs/pull/NUMBER, with the label Needs-CLA: ...` | warning | Only a person settles what the [label](#what-microsoft-answers) says. The message has what to do. |
| `.config/cutter.yml says of no package which one it is on WinGet, and from which account Cutter proposes it: give it a winget mapping` | warning | The file at the run's commit has no [`winget`](#settings). |
| `the job got no token of the account that proposes the app: ...` | warning | The secret is missing where the job looks for it. Run `cutter connect winget`, then the job again. |
| `GitHub refuses the token of the account that proposes the app: ...` | warning | Someone deleted the token, or GitHub did, since nobody had used it for a year. The same steps put it right. |
| `the token is one of kim, and .config/cutter.yml gives the account acme-bot: ...` | warning | The secret holds the token of another account. |
| `there is no repository acme-bot/winget-pkgs on GitHub` | warning | The fork is gone. `cutter connect winget` makes it. |
| `the release has no .zip or setup program for Windows whose name states x64 or arm64` | warning | The release has no [file for Windows](#files-that-cutter-takes). |
| `the name of invoice-windows.zip doesn't state x64 or arm64` | warning | Rename the file in your build. |
| `the release has invoice-x64.msi, and Cutter takes a .zip, or a setup program that NSIS or Inno Setup made, alone: ...` | warning | [Propose the version by hand](../how-to/publish-to-winget.md#propose-a-version-by-hand). |
| `WinGet has the package as an installer of the type msi: ...` | warning | The same, for a package that WinGet has already. |
| `the release has more than one app for x64: invoice-x64-mingw-ucrt.zip, receipt-x64-mingw-ucrt.zip` | warning | Cutter can't tell which one is your app. |
| `Cutter can't tell which program in invoice-x64-mingw-ucrt.zip is the app: a.exe, b.exe` | warning | No program has a name with which the archive's name starts. |
| `invoice-x64-mingw-ucrt.zip is no archive that opens` | warning | Windows' `tar` can't read the file. |
| `invoice-x64-mingw-ucrt.zip differs from GitHub's digest of it` | warning | The download was damaged. Run the job again. |
| `GitHub gives no SHA-256 for invoice-x64-mingw-ucrt.zip of v0.4.0` | warning | GitHub has no digest of the file. |
| `the release v0.4.0 has no file invoice-arm64-mingw-ucrt.zip` | warning | WinGet installs that file for the version before, and this release lacks it. |
| `the package installs https://example.com/invoice.zip, which is no file of a release of acme/invoice` | warning | WinGet has the package from another place than your releases, or it is another project's. |
| `the package's manifest has an address without a hash` | warning | The manifests that WinGet has don't have the form that Cutter can update. |
| `GitHub finds no license in https://github.com/acme/invoice, and WinGet asks for one` | warning | Add a `LICENSE` file whose text GitHub [knows](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/licensing-a-repository). |
| `https://github.com/acme/invoice has no description of 3 to 256 characters, which WinGet shows people` | warning | Write one on your repository's page, under **About**. |
| `winget validate refused the manifests: ...` | warning | WinGet's check found a fault. The message has the first 300 characters of what it says. |
| `WinGet, which checks the manifests, could not be downloaded` | warning | The download from GitHub failed, or its SHA-256 differs. |
| `GitHub has no published release of v0.4.0` | warning | The release was deleted, or is a draft. |
| `GitHub answered 502 to GET /repos/microsoft/winget-pkgs/pulls?...` | warning | A request to GitHub failed. |
| `the releases input is no object of releases with tags, as the release workflow's releases output is` | warning | The `releases` input isn't the release workflow's output. Cutter files an issue titled `Cutter can't tell which releases to publish to WinGet`. |
| `Cutter or its Ruby could not be downloaded, so nothing went to WinGet; run the winget job of this run again` | warning | A download at the start of the job failed. Cutter can't file an issue without them, so only the run's page says so. |

In a run for a branch, neither a failed download nor an issue that GitHub refuses to file fails the job. In a run for a tag, such as `v1.0.0`, both do, as for the release workflow: [Issues for a person](release.md#issues-for-a-person).

## What it doesn't do

- **Agree to Microsoft's terms.** A person does, once for the account.
- **Make the fork, or the token.** `cutter connect winget` makes the fork, and you make the token.
- **Install or run your app.** Microsoft's checks do, before they merge a request.
- **Take a version off WinGet.** Propose that to Microsoft by hand.
- **Propose a release on a later run.** Only the run that published a release, or that run's `winget` job run again, does.

## Cost

A run takes one job on a Windows runner, `windows-2025`, since WinGet's check runs on Windows alone. It downloads WinGet's release (317 MB). On GitHub, a run that had nothing to propose took 17 seconds. The build cop makes three requests to GitHub in each of its runs for each package with a release in the last 30 days, and a few more when Microsoft has said something.
