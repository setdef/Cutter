# How to publish a gem to RubyGems.org

This guide shows you how to have Cutter push your gem to RubyGems.org with every release. You set it up once, and store no key.

You need:

- a gem that Cutter releases, with its `.gem` file on each GitHub release: [Publish files with your releases](publish-files.md);
- at least one release;
- an account on RubyGems.org, which owns the gem if it's there already;
- `cutter` ([Get the command line](get-cutter.md)) and [`gh`](https://cli.github.com), logged in as an admin of the repository.

## Add the job

Add this to the workflow that has your `release` job:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  rubygems:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/rubygems.yml@v3.6.0
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
      artifact: release
      environment: rubygems
```
<!-- SPDX-SnippetEnd -->

## Connect the project

See what the command would do, and then have it done:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter connect rubygems --dry-run
cutter connect rubygems
```
<!-- SPDX-SnippetEnd -->

It downloads the gem of your newest release, if RubyGems.org lacks it, asks for your RubyGems.org login and second factor, pushes the gem, and has RubyGems.org trust the job.

Commit the job, and push it to trunk. Your next release is on RubyGems.org a minute after it's on GitHub. The job's summary says `Published invoice-0.2.0.gem to RubyGems.org.`

## If it can't publish

Cutter files an issue that says why. Put it right, and run the `rubygems` job of that run again. [What a run says](../reference/rubygems.md#what-a-run-says) lists every reason.

## If RubyGems.org's limit holds gems back

A release with hundreds of `.gem` files can reach [RubyGems.org's limit on pushes](../reference/rubygems.md#rubygemsorgs-limit-on-pushes). The issue then says `RubyGems.org's limit on pushes is reached`, and there is nothing to put right. The [build cop](../reference/build-cop.md#rubygemsorg) runs the `rubygems` job again later, for up to 2 days, and the issue closes once every gem is there.

If the issue is still open after that, run the `rubygems` job of that run again yourself. Do the same if your project doesn't have the build cop.

`cutter connect rubygems` can reach the limit too, and then says which files wait. Run it again after an hour or more, until every gem is set up.

## Related

- To try the job before a release: [See what Cutter would publish](preview-publishing.md).
- If your gem has a file for each platform: [Gems for several platforms](../reference/rubygems.md#gems-for-several-platforms).
- Releases from before you added the job stay off RubyGems.org until you push them, with `gem push`.
