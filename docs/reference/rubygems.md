# The RubyGems.org job

`setdef/Cutter/.github/workflows/rubygems.yml` is a reusable workflow, which a job after `release` calls. It pushes the gems of each release to RubyGems.org. [Publish a gem to RubyGems.org](../how-to/push-gems.md) shows how to set it up.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  rubygems:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/rubygems.yml@v3.2.5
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

RubyGems.org trusts the job itself, by [trusted publishing](https://guides.rubygems.org/trusted-publishing/), so there is no key to store.

## What a run does

For each release that the run published:

1. It asks RubyGems.org which files it has of each gem in the GitHub release.
2. It downloads each of the release's other `.gem` files, and checks it against GitHub's checksum.
3. It pushes each of them.

Before its first push, a run asks RubyGems.org for one key, which works for 15 minutes, for the gems that trust the job. A run with nothing to push doesn't ask.

A file that RubyGems.org has counts as published. When RubyGems.org doesn't give its list, the job pushes every file, and still counts one that RubyGems.org has as published.

A beta's gem has the number as RubyGems writes it, such as `invoice-2.0.0.pre.beta.1.gem`.

### RubyGems.org's limits

RubyGems.org [limits how many pushes](https://github.com/rubygems/rubygems.org/blob/master/config/initializers/rack_attack.rb) it takes over 5 minutes, an hour, and 25 hours, and answers 429 past a limit. A run then pushes nothing more, and doesn't wait for the limit to pass. It still asks which files RubyGems.org has, so a release with every file there counts as published. A warning says how many files of how many releases wait, and each of those releases gets an issue. Run the job again later.

### Gems for several platforms

RubyGems installs a gem with no platform in its name on every computer that the version has no other gem for. So Cutter pushes that one last, and only once all the others are there.

> [!WARNING]
> **Cutter knows only the gems in the release.** If your build leaves one platform out, people there get the gem with no platform. Have your workflow fail when a platform's gem isn't built.

## Inputs

| Input | What it is |
| - | - |
| `releases` | Required. The `releases` output of your `release` job. |
| `artifact` | The artifact with your gems. A run reads it only [to say what it would publish](../how-to/preview-publishing.md). |
| `environment` | The environment that `cutter connect rubygems` made |

## Trusted publisher

[`cutter connect rubygems`](cli.md#rubygemsorg) adds it. By hand, on the gem's page, under **Trusted publishers**:

| Field | Value |
| - | - |
| Repository owner, and name | Yours, such as `acme` and `invoice` |
| Workflow filename | `rubygems.yml`, Cutter's file and not yours |
| Workflow repository owner, and name | `setdef` and `Cutter` |
| Environment | `rubygems` |

## What a run says

When it can't publish a release, it files the issue ``Cutter can't publish `v0.4.0` to RubyGems.org`` with one of these reasons, and the job stays green. Put it right, and run the job again: it pushes only what is missing.

| Reason | What to do |
| - | - |
| RubyGems.org gave no key | Run `cutter connect rubygems`. No trusted publisher matches the job. |
| RubyGems.org refused the push | The message has its words. The gem may belong to somebody else. |
| RubyGems.org's limit on pushes is reached | Run the job again later: see [RubyGems.org's limits](#rubygemsorgs-limits) |
| The release has no `.gem` file | Put the gems in the artifact that `release` publishes |
| A gem's name has another version number | The build didn't check out [Cutter's commit](prepare.md) |
| A gem was held back until the other platforms' are there | Look at the reason for the other gem |
| A download doesn't match GitHub's checksum, or a request failed | Run the job again |

## What it doesn't do

It doesn't create a gem on RubyGems.org, which `cutter connect` does. It doesn't attest a gem, yank one, or push to another registry.
