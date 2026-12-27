# Push your gem to RubyGems.org

In this guide, you set up your repository and RubyGems.org so that Cutter pushes your gem to RubyGems.org with every release, whatever its version. Cutter pushes the `.gem` files of each GitHub release it publishes, with [trusted publishing](https://guides.rubygems.org/trusted-publishing/), so you don't store a RubyGems.org key anywhere.

You need:

- a gem that Cutter releases, whose build puts its `.gem` file in the artifact the release publishes ([Publish what your CI builds](publish-ci-artifacts.md)), with at least one release on GitHub;
- an account on RubyGems.org. When RubyGems.org has your gem already, the account has to be one of its owners; and
- `cutter`, Cutter's command line: [Get the command line](get-cutter.md). For a private repository, you don't need it: [Set up a gem on the website](#set-up-a-gem-on-the-website).

## Call the RubyGems.org workflow

Add a job to the CI workflow that calls Cutter's release workflow:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  rubygems:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/rubygems.yml@v2.11.0
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
```
<!-- SPDX-SnippetEnd -->

Pin it at the same release of Cutter as your `release` job. Grant all three permissions on this job alone: GitHub refuses to start a run of your CI workflow whose calling job grants less than Cutter's workflow asks for.

## Set up RubyGems.org

See what `cutter` will do, from your clone, with the job in your workflow file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
cutter connect rubygems --dry-run
```
<!-- SPDX-SnippetEnd -->

```text
cutter connect rubygems will, for acme/invoice and its workflow ci.yml:
  invoice  create it with invoice-0.1.0.gem, and have RubyGems.org trust Cutter's rubygems.yml in this repository
```

Check each gem's name and files, since you can yank a push, but not undo it. Then run it without `--dry-run`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
cutter connect rubygems
```
<!-- SPDX-SnippetEnd -->

It asks for your RubyGems.org username or email, your password, and a second factor if your account has one, since RubyGems.org gives a key only for these. It pushes each gem of your newest release that RubyGems.org lacks, a gem for the platform `ruby` after its platforms' gems, and has RubyGems.org trust Cutter's workflow in your repository. [`cutter connect`](../reference/cli.md#rubygemsorg) says what it does with your password and the key.

When it says that RubyGems.org has your version and trusts the workflow, commit the job, and push it to trunk.

## Release gems for several platforms

When your release has a gem for each platform and one for the platform `ruby`, such as `invoice-0.2.0.gem`, Cutter and `cutter connect` push the `ruby` one only once each of the others is on RubyGems.org, since RubyGems and Bundler would otherwise install it on a computer whose platform's gem isn't there yet: [The gem for the platform `ruby`](../reference/rubygems.md#the-gem-for-the-platform-ruby).

Cutter knows only the gems that the release has. Have your CI workflow fail when one platform's gem isn't built, so that no release goes out without it.

## Check that it works

Your next release, such as 0.2.0, runs the `rubygems` job after the `release` job. Its summary says `Published invoice-0.2.0.gem to RubyGems.org.`, and RubyGems.org lists the version. You do nothing for that version or a later one.

When the job can't publish a gem, it files an issue in your repository titled ``Cutter can't publish `v0.2.0` to RubyGems.org``, with the reason, and succeeds. Put the cause right, then run the `rubygems` job of that run again: [What a run says](../reference/rubygems.md#what-a-run-says).

## See what Cutter would publish

To see which gems a build would put on RubyGems.org before you release it, let yourself ask for it when you start the workflow by hand:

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

2. Start the `rubygems` job when it is set, and give the job the artifact that your `release` job publishes, here `gems`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```yaml
     rubygems:
       needs: release
       if: needs.release.outputs.published == 'true' || inputs.preview
       uses: setdef/Cutter/.github/workflows/rubygems.yml@v2.11.0
       permissions:
         contents: read
         id-token: write
         issues: write
       with:
         releases: ${{ needs.release.outputs.releases }}
         artifact: gems
   ```
   <!-- SPDX-SnippetEnd -->

3. When the job is in a GitHub environment, as [Let only some runs push](#let-only-some-runs-push) sets up, open your repository's **Settings**, **Environments**, `rubygems`, and allow the branch that you want to try, such as `try-my-gem`. GitHub fails the job on a branch that the environment's rules leave out.
4. Push your work to that branch, and start the workflow there:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```zsh
   gh workflow run ci.yml --ref try-my-gem -f preview=true
   ```
   <!-- SPDX-SnippetEnd -->

The job's summary then has a line for each gem, such as `Cutter would publish invoice-0.2.0.gem to RubyGems.org.` Cutter releases nothing from such a branch. On trunk, a run that passes releases what your changelog calls for, and the job publishes that. In a run where nobody asked for a preview, and that didn't release anything, GitHub skips the job. If you allowed the branch in an environment, take it out of the rules afterward: while it is there, a workflow on it can push your gem.

## Let only some runs push

Every run of a workflow in your repository that calls Cutter's `rubygems.yml` can ask RubyGems.org for a key, whichever branch or tag it runs for. To limit pushes to the runs you choose, keep the job in a GitHub environment:

1. In your repository's **Settings**, open **Environments**, and create an environment named `rubygems`. Under **Deployment branches and tags**, allow your trunk, such as `main`, your `release/*` branches, and your `v*` tags. Add no required reviewer and no wait timer: each would hold every run of the job.
2. Give the job the input `environment: rubygems`, under `with:`.
3. Run `cutter connect rubygems` again. It adds a trusted publisher with the environment.
4. On RubyGems.org, open your gem's page, choose **Trusted publishers**, and delete the publisher that has no environment. While it is there, RubyGems.org takes a job without the environment too, and `cutter` never deletes one.

RubyGems.org then gives a key only to a job whose environment is `rubygems`, and GitHub lets only the runs that the environment's rules allow use it: [Tokens and permissions](../explanation/security.md#rubygemsorg).

## Set up a gem on the website

`cutter connect` reads your releases without a token, so it can't set up a private repository. Set each gem up yourself:

1. When RubyGems.org doesn't have the gem in any version, push the gem of your newest GitHub release, here 0.1.0. The push creates the gem, and your account becomes its owner:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```zsh
   gh release download v0.1.0 --pattern '*.gem'
   gem push invoice-0.1.0.gem
   ```
   <!-- SPDX-SnippetEnd -->

2. On RubyGems.org, open your gem's page, and choose **Trusted publishers**. Choose **Create**.
3. Fill in the fields as [Set up RubyGems.org](../reference/rubygems.md#set-up-rubygemsorg) lists them: your repository's owner and name, the workflow filename `rubygems.yml`, and the workflow repository `setdef` and `Cutter`. Leave **Environment** empty, unless you gave the job one.
4. Choose **Create Rubygem trusted publisher**.

The workflow filename is `rubygems.yml`, Cutter's workflow, whatever your CI workflow's file is called: RubyGems.org matches the workflow that runs the job.

## What this guide doesn't cover

- A repository of several packages: the steps are the same. `cutter connect rubygems` sets up the gem of each package that has a release, and one job pushes the gems of each package's release. Run the command again after a package's first release.
- The releases from before you added the job: Cutter doesn't push them. Push the ones you want with `gem push`.
- Publishing to another registry. For npm: [Publish your packages to npm](publish-to-npm.md). For PyPI: [Publish your wheels to PyPI](publish-to-pypi.md). For any other, a job you write after `release` reads `needs.release.outputs.releases`, as [Outputs](../reference/release.md#outputs) describes.
