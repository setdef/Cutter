# Push your gem to RubyGems.org

In this guide, you set up RubyGems.org and your repository so that Cutter pushes your gem to RubyGems.org with every release, whatever its version. Cutter pushes the `.gem` files of each GitHub release it publishes, with [trusted publishing](https://guides.rubygems.org/trusted-publishing/), so you don't store a RubyGems.org key anywhere.

You need a gem that Cutter releases, whose build puts its `.gem` file in the artifact the release publishes ([Publish what your CI builds](publish-ci-artifacts.md)), and an account on RubyGems.org. When RubyGems.org has your gem already, your account has to be one of its owners.

## Create the gem on RubyGems.org

Skip this section when RubyGems.org has your gem already, in any version.

Cutter can push only a gem that RubyGems.org has, and your first push creates it. Push the gem of your newest GitHub release, here 0.1.0, so that RubyGems.org gets the same file:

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

`gem push` asks for your RubyGems.org account, and for a code when your account has multi-factor authentication. The account becomes the gem's owner.

## Add a trusted publisher

1. On RubyGems.org, open your gem's page, and choose **Trusted publishers**. Choose **Create**.
2. Fill in the fields as [Set up RubyGems.org](../reference/rubygems.md#set-up-rubygemsorg) lists them: your repository's owner and name, the workflow filename `rubygems.yml`, and the workflow repository `setdef` and `Cutter`. Leave **Environment** empty.
3. Choose **Create Rubygem trusted publisher**.

The workflow filename is `rubygems.yml`, Cutter's workflow, whatever your CI workflow's file is called: RubyGems.org matches the workflow that runs the job.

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
    uses: setdef/Cutter/.github/workflows/rubygems.yml@v2.3.0
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
```
<!-- SPDX-SnippetEnd -->

Pin it at the same release of Cutter as your `release` job. Grant all three permissions on this job alone: GitHub refuses to start a run of your CI workflow whose calling job grants less than Cutter's workflow asks for.

## Check that it works

Your next release, such as 0.2.0, runs the `rubygems` job after the `release` job. Its summary says `Pushed invoice-0.2.0.gem to RubyGems.org.`, and RubyGems.org lists the version. You do nothing for that version or a later one.

When the job can't push, it files an issue in your repository titled ``Cutter can't push `v0.2.0` to RubyGems.org``, with the reason, and succeeds. Put the cause right, then run the `rubygems` job of that run again: [What a run says](../reference/rubygems.md#what-a-run-says).

## Let only some runs push

Every run of a workflow in your repository that calls Cutter's `rubygems.yml` can ask RubyGems.org for a key, whichever branch or tag it runs for. To limit pushes to the runs you choose, keep the job in a GitHub environment:

1. In your repository's **Settings**, open **Environments**, and create an environment named `rubygems`. Under **Deployment branches and tags**, allow your trunk, such as `main`, your `release/*` branches, and your `v*` tags. Add no required reviewer and no wait timer: each would hold every run of the job.
2. Give the job the input `environment: rubygems`, under `with:`.
3. On RubyGems.org, enter `rubygems` in the trusted publisher's **Environment** field.

RubyGems.org then gives a key only to a job whose environment is `rubygems`, and GitHub lets only the runs that the environment's rules allow use it: [Tokens and permissions](../explanation/security.md#rubygemsorg).

## What this guide doesn't cover

- A gem in a repository of several packages: create each package's gem on RubyGems.org, and give each a separate trusted publisher, with the same fields. One job pushes the gems of each package's release.
- The releases from before you added the job: Cutter doesn't push them. Push the ones you want with `gem push`.
- Publishing to another registry, such as npm: a job you write after `release` reads `needs.release.outputs.releases`, as [Outputs](../reference/release.md#outputs) describes.
