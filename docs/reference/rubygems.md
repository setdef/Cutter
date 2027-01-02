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
    uses: setdef/Cutter/.github/workflows/rubygems.yml@v3.6.1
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

1. It asks RubyGems.org which of the release's `.gem` files it has already, and leaves those out.
2. It takes each of the others from the GitHub release, and checks it against GitHub's checksum.
3. It pushes them.

RubyGems.org gives the job a key that works for 15 minutes. One key serves every gem of the run, and a job that goes on for longer gets another. The only time limit on the job is GitHub's, 6 hours.

A beta's gem has the number as RubyGems writes it, such as `invoice-2.0.0.pre.beta.1.gem`.

### Gems for several platforms

RubyGems installs a gem with no platform in its name on every computer that the version has no other gem for. So Cutter pushes that one last, and only once all the others are there.

> [!WARNING]
> **Cutter knows only the gems in the release.** If your build leaves one platform out, people there get the gem with no platform. Have your workflow fail when a platform's gem isn't built.

### RubyGems.org's limit on pushes

RubyGems.org takes [300 pushes in 5 minutes, 400 in an hour, and 600 in 25 hours](https://github.com/rubygems/rubygems.org/blob/master/config/initializers/rack_attack.rb). Each `.gem` file is one push, and all the gems of a run count together.

When a run reaches the limit, the job pushes nothing more, warns of how many files wait, and files the issue of each release whose files wait. It stays green.

The [build cop](build-cop.md#rubygemsorg) then runs the job again, an hour or more after the job last started, until RubyGems.org has every gem or the release is 2 days old. The issue closes once every gem is there. A release of more than 600 files can take longer than a day, and has some of its gems on RubyGems.org before the others.

After the 2 days, or in a project without the build cop, the gems wait until you run the job again.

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
| RubyGems.org's limit on pushes is reached | Nothing, for 2 days: [the build cop runs the job again](#rubygemsorgs-limit-on-pushes) |
| The release has no `.gem` file | Put the gems in the artifact that `release` publishes |
| A gem's name has another version number | The build didn't check out [Cutter's commit](prepare.md) |
| A gem was held back until the other platforms' are there | Look at the reason for the other gem |
| A download doesn't match GitHub's checksum, or a request failed | Run the job again |

## What it doesn't do

It doesn't create a gem on RubyGems.org, which `cutter connect` does. It doesn't attest a gem, yank one, or push to another registry.
