# Publish your program through Homebrew

In this guide, you set your repository up so that `brew upgrade` gives people each version you release. You run one command and say yes once. After that, nobody edits a formula. A **formula** is the file by which Homebrew installs a program, and a **tap** is a repository on GitHub with formulas.

You need:

- a public project that Cutter releases, as in [Getting started](../getting-started.md);
- a program in an archive for each kind of computer, such as [Fledge](https://github.com/setdef/Fledge) builds;
- `cutter` ([Get the command line](get-cutter.md)), and `gh`, [GitHub's command line](https://cli.github.com), logged in as someone who may create a repository for the owner of your project and change your project's settings.

## Attach the archives to your releases

Cutter publishes the files of your GitHub releases. Have your CI build an archive for each platform, and put them in the artifact that you give the `release` job, as [Build for several platforms](publish-ci-artifacts.md#build-for-several-platforms) shows. For Cutter to write your formula, name each one for your program and one of these platforms, with no version before the platform:

| Archive | For |
| - | - |
| `invoice-arm64-darwin.tar.gz` | macOS on Apple silicon |
| `invoice-x86_64-darwin.tar.gz` | macOS on Intel |
| `invoice-x86_64-linux.tar.gz` | Linux on x86-64 |
| `invoice-aarch64-linux.tar.gz` | Linux on ARM64 |

Each has one folder at its top, with the program `invoice` in it, and whatever the program needs beside it. Leave out the platforms you don't build for. If you write the formula yourself, name the archives as you like.

## Add the job

Add a job to the CI workflow that calls Cutter's release workflow, and pin it at the same release of Cutter as your `release` job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  homebrew:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/homebrew.yml@v2.12.1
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

Your formulas go in the repository `homebrew-tap` of your project's owner, here `acme/homebrew-tap`. To use another tap, add `tap: acme/homebrew-tools` under `with:`. Several projects can share one tap.

## Connect the project to its tap

In your clone, see what the command would do, and then have it done:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect homebrew --dry-run
cutter connect homebrew
```
<!-- SPDX-SnippetEnd -->

```text
cutter connect homebrew will, for acme/invoice and its workflow ci.yml:
  acme/homebrew-tap     make the public repository
  environment homebrew  make or limit it for runs of trunk, release/*, v* alone, unless it has branch rules
  HOMEBREW_TAP_KEY      make a deploy key that may write to acme/homebrew-tap, and keep it as this secret, unless both are there
  Formula/invoice.rb    write it for 0.4.0
The key can change every file of acme/homebrew-tap, and reaches no other repository. It doesn't end. To take it
back, delete it at https://github.com/acme/homebrew-tap/settings/keys.
cutter does this as you, through gh, GitHub's command line, and never sees your login.
Do all of this on GitHub? [y/N]
```

Answer `y`. When it is done, commit the job, and push it to trunk. If your newest release came before the setup, people can install it from the tap now. Without a release that has the archives, the plan has no line for the formula, and the job writes it with your next release.

> [!NOTE]
> **An organization may not allow deploy keys,** and a new one doesn't. An owner turns them on in the organization's settings, under **Member privileges**, **Deploy keys**. Then run the command again.

## Tell people how to install it

A tap's name is that of its repository, without `homebrew-`. With the formula `invoice` in `acme/homebrew-tap`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
brew install acme/tap/invoice
```
<!-- SPDX-SnippetEnd -->

Your next release changes the formula, and `brew upgrade` installs it. The summary of the `homebrew` job says `Published invoice 0.5.0 to Homebrew, in acme/homebrew-tap.`

## Make the formula yours

Edit the formula in the tap whenever you like, such as to add a dependency, a better description, or a test that runs your program. With each release, Cutter changes the version, the addresses, and the hashes, and takes out a `revision`. It leaves everything else as you wrote it.

Write each address whole. Cutter finds your project's formulas by the addresses of your releases in them, and can't read one that the formula works out:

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

**To keep an older version installable,** copy the formula to one with the version in its name, such as `Formula/invoice@1.1.rb`, with the class `InvoiceAT11`. Cutter puts only the releases of 1.1 in it.

## When something is missing

When Cutter can't publish a release, it files one issue in your repository, titled ``Cutter can't publish `v0.5.0` to Homebrew``, with the reason and what to do. The formula in the tap still installs the version before. [What a run says](../reference/homebrew.md#what-a-run-says) lists every reason. Once your formulas are past the release with a later one, Cutter closes the issue.

If someone deletes the deploy key or the secret, run `cutter connect homebrew` again. It makes what is missing, and leaves the rest.

## See what Cutter would publish

To see whether your formula takes a build before you release it, let yourself ask for it when you start the workflow by hand:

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

2. In the `homebrew` job, start it for that input too: `if: needs.release.outputs.published == 'true' || inputs.preview`. Add the name of the artifact with your archives under `with:`, such as `artifact: release`.
3. In your repository's **Settings**, **Environments**, `homebrew`, allow the branch that you want to try, such as `try-my-formula`. GitHub fails the job on a branch that the environment's rules leave out.
4. Push your work to that branch, and start the workflow there: `gh workflow run ci.yml --ref try-my-formula -f preview=true`.

The job's summary then says `Cutter would put the next release in Formula/invoice.rb, which is at 0.4.0, for Homebrew, in acme/homebrew-tap.`, or what keeps it out. Cutter releases nothing from such a branch, and changes nothing in the tap. Take the branch out of the environment's rules afterward: while it is there, a workflow on it can read the key.

## Take the right to push back

1. On GitHub, open the tap's **Settings**, then **Deploy keys**, and delete `Cutter, for the Homebrew releases of acme/invoice`. An earlier `cutter` titled it `Cutter, for the releases of acme/invoice`. From then on, nobody can push with the key, whoever has a copy. Other projects have keys of their own, which go on working.
2. Remove the `homebrew` job from your CI workflow, and delete the secret `HOMEBREW_TAP_KEY`.

## What this guide doesn't cover

- **Who could misuse the key, and what else runs in the job:** [Homebrew](../explanation/security.md#homebrew), in Tokens and permissions. Read it before you share a tap with people who may not write to your project.
- **Homebrew's official repository,** `homebrew/core`. It takes [programs that it can build from source](https://docs.brew.sh/Acceptable-Formulae), and has its own way to update them.
- **A private project.** Homebrew downloads a release's files with no login, so it can't install them.
- **Windows:** [Publish your program through Scoop](publish-to-scoop.md) or [Publish your app to WinGet](publish-to-winget.md).
- **Package registries:** [Push your gem to RubyGems.org](push-gems.md), [Publish your packages to npm](publish-to-npm.md), [Publish your wheels to PyPI](publish-to-pypi.md).
