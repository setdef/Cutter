# Push your gem to RubyGems.org

Not in v0.10.2 or earlier: [setdef/Cutter#52](https://github.com/setdef/Cutter/issues/52).

In this guide, you push your gem's 1.0.0 to RubyGems.org yourself, and then set up your repository and RubyGems.org so that Cutter pushes each release after it, with no RubyGems.org key stored anywhere. Cutter pushes the `.gem` files of each GitHub release it publishes, with [trusted publishing](https://guides.rubygems.org/trusted-publishing/).

You need a gem that Cutter releases, whose build puts its `.gem` file in the artifact the release publishes ([Publish what your CI builds](publish-ci-artifacts.md)), an account on RubyGems.org, and the release of 1.0.0 from [Release 1.0.0](release-1.0.md).

## Push 1.0.0 yourself

Cutter never pushes a gem's 1.0.0, or a version before it, since a person settles the gem's name on RubyGems.org. Once Cutter has published your 1.0.0 on GitHub, push its gem from that release, so that RubyGems.org gets the same file:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
gh release download v1.0.0 --pattern '*.gem'
gem push invoice-1.0.0.gem
```
<!-- SPDX-SnippetEnd -->

`gem push` asks for your RubyGems.org account, and for a code when your account has multi-factor authentication.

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
    uses: setdef/Cutter/.github/workflows/rubygems.yml@d99e399a547c9f2a275c406d52646c0d3a9241a7 # v0.10.3
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
```
<!-- SPDX-SnippetEnd -->

Pin it at the same commit as your `release` job. Grant all three permissions on this job alone: GitHub refuses to start a run of your CI workflow whose calling job grants less than Cutter's workflow asks for.

## Check that it works

The next release after 1.0.0, such as 1.0.1 or 1.1.0, runs the `rubygems` job after the `release` job. Its summary says `Pushed invoice-1.1.0.gem to RubyGems.org.`, and RubyGems.org lists the version.

When the job can't push, it files an issue in your repository titled ``Cutter can't push `v1.1.0` to RubyGems.org``, with the reason, and succeeds. Put the cause right, then run the `rubygems` job of that run again: [What a run says](../reference/rubygems.md#what-a-run-says).

## Let only some runs push

Every run of a workflow in your repository that calls Cutter's `rubygems.yml` can ask RubyGems.org for a key, whichever branch or tag it runs for. To limit pushes to the runs you choose, keep the job in a GitHub environment:

1. In your repository's **Settings**, open **Environments**, and create an environment named `rubygems`. Under **Deployment branches and tags**, allow `trunk`, your `release/*` branches, and your `v*` tags. Add no required reviewer and no wait timer: each would hold every run of the job.
2. Give the job the input `environment: rubygems`, under `with:`.
3. On RubyGems.org, enter `rubygems` in the trusted publisher's **Environment** field.

RubyGems.org then gives a key only to a job that names that environment, and GitHub lets only the runs that the environment's rules allow name it: [Tokens and permissions](../explanation/security.md#rubygemsorg).

## What this guide doesn't cover

- A gem in a repository of several packages: each package's gem needs a trusted publisher of its own, with the same fields, and the job pushes the gems of each package's release.
- Publishing to another registry, such as npm: a job of your own after `release` reads `needs.release.outputs.releases`, as [Outputs](../reference/release.md#outputs) describes.
