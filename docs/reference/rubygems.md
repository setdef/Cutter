# The RubyGems.org workflow

`setdef/Cutter/.github/workflows/rubygems.yml` is a reusable workflow. A job of your CI workflow that runs after the `release` job calls it with `uses:`. For each release that the run published, whatever its version, it pushes each `.gem` file of the GitHub release to RubyGems.org with [trusted publishing](https://guides.rubygems.org/trusted-publishing/): RubyGems.org gives the job a key for its GitHub Actions token, and you don't store a RubyGems.org key anywhere. [Push your gem to RubyGems.org](../how-to/push-gems.md) has the steps to set it up.

## Calling it

Call it from a job that needs your `release` job, and only when that job published a release:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  rubygems:
    needs: release
    if: needs.release.outputs.published == 'true'
    uses: setdef/Cutter/.github/workflows/rubygems.yml@v2.11.2
    permissions:
      contents: read
      id-token: write
      issues: write
    with:
      releases: ${{ needs.release.outputs.releases }}
```
<!-- SPDX-SnippetEnd -->

Pin Cutter at a release's tag, as [Pinning Cutter](README.md#pinning-cutter) says, the same one as in the `release` job.

The job starts after `release` has ended, so the `release` job's check of the run's other jobs doesn't count it. Without the `if:` line, the job runs in every run, and pushes nothing when the run published nothing, since `releases` is then `{}`.

To see what a build would publish before you release it, give the `artifact` input too, and start the job when you ask for it: [See what Cutter would publish](../how-to/push-gems.md#see-what-cutter-would-publish).

## Set up RubyGems.org

RubyGems.org gives a key only for a token that a trusted publisher of the gem matches. [`cutter connect rubygems`](cli.md#rubygemsorg) creates the gem if need be, and adds the publisher. To add it yourself, on the gem's page on RubyGems.org, choose **Trusted publishers**, then **Create**, and give these values:

| Field | Value |
| - | - |
| Repository owner | The owner of your gem's repository, such as `acme`. |
| Repository name | Your gem's repository, such as `invoice`. |
| Workflow filename | `rubygems.yml` |
| Workflow Repository Owner | `setdef` |
| Workflow Repository Name | `Cutter` |
| Environment | Empty, or the value of your [`environment`](#inputs) input. |

The workflow filename is Cutter's, not your CI workflow's. RubyGems.org matches the token's `job_workflow_ref` claim, which holds the path of the called workflow, `setdef/Cutter/.github/workflows/rubygems.yml`, and the publisher's workflow repository fields say where that file is. RubyGems.org takes the token whichever release or commit of Cutter you pin.

RubyGems.org has a page for the gem only once someone has pushed a version of it, so without `cutter connect`, push one version of a gem that isn't there yet first: [Set up a gem on the website](../how-to/push-gems.md#set-up-a-gem-on-the-website).

## What a run does

For each release in the `releases` input, in its order:

1. It reads the files of the release that GitHub has published for the tag, through GitHub's API, and takes each file whose name ends in `.gem`. A file whose name lacks the version in the form `gem build` writes, such as `invoice-1.2.0.gem` or `invoice-1.2.0-x86_64-linux.gem` for 1.2.0, is refused. A pre-release's gem carries the version as RubyGems spells it: `invoice-2.0.0.pre.beta.1.gem` for `v2.0.0-beta.1`, a release of [`breaking: pre-release`](release.md#breaking).
2. It downloads each gem, and refuses one whose SHA-256 digest isn't the one GitHub gives for the file.
3. Before its first push, it asks GitHub for the job's token for the audience `rubygems.org`, and RubyGems.org for a key in exchange. RubyGems.org accepts the key for 15 minutes, and only for pushes of the gems whose trusted publishers match the token. One key serves every push of the run. As soon as Cutter has the token and the key, it writes the workflow command `::add-mask::` with each to standard output, so that GitHub's runner hides both in the job's log.
4. It pushes each gem, and writes a line of the summary for it, such as `Published invoice-1.2.0.gem to RubyGems.org.` It pushes a gem for the platform `ruby`, such as `invoice-1.2.0.gem`, [after the version's other gems](#the-gem-for-the-platform-ruby).

When RubyGems.org has the gem's version already, the run doesn't push that file, says so in a notice, and counts the file as pushed. RubyGems.org refuses a second push of a version, whoever made the first.

A release whose gems the run can't all push gets a warning for each problem, and an issue titled ``Cutter can't publish `v1.2.0` to RubyGems.org``, and the job succeeds. A red job after the release would send the [build cop](build-cop.md) after the commit that the run released. Put right what the issue says, then run the `rubygems` job of that run again: it pushes what RubyGems.org lacks, and closes the issue once every gem of the release is pushed. No later run pushes that release by itself.

With `releases: {}` and an [`artifact`](#inputs), the run publishes nothing and doesn't ask for a key. It reads each file of the artifact whose name ends in `.gem`, at any depth, asks RubyGems.org which versions of the gem it has, and writes a line of the summary for each file, as [What a run says](#what-a-run-says) lists.

For a `releases` input that isn't an object of releases with tags, the run pushes nothing, warns, and files the issue `Cutter can't tell which releases to publish to RubyGems.org`. The next release whose input Cutter can read closes it.

## The gem for the platform `ruby`

RubyGems and Bundler take a version's gem for the platform `ruby`, the one with no platform in its file's name, on a computer that the version has no other gem for. So while a platform's gem is missing from RubyGems.org, the computers of that platform would install the `ruby` one. That matters when the `ruby` gem is a different program from the platforms' gems, such as one that compiles from source, or one whose installation stops with a message.

For that reason, of a release's gems of one name, Cutter pushes the `ruby` one only once every other is on RubyGems.org, pushed by this run or there already. With `invoice-1.2.0.gem`, `invoice-1.2.0-arm64-darwin.gem`, and `invoice-1.2.0-x86_64-linux.gem`, the two platforms' gems go first. When the run can't push one of them, `invoice-1.2.0.gem` stays back, and the release's issue says so. Run the job again to publish what is missing. A platform's file that carries another version, such as `invoice-1.1.0-arm64-darwin.gem`, also keeps `invoice-1.2.0.gem` back, since the release has no gem of 1.2.0 for that platform. A gem of another name in the release, such as `invoice-cli`, doesn't wait for those of `invoice`.

> [!WARNING]
> **Cutter knows only the gems that the release has.** When your build leaves a platform's gem out of the release, Cutter pushes the `ruby` gem, and the computers of that platform install it.

## Inputs

| Input | Type | Default | What it is |
| - | - | - | - |
| `releases` | string, required | | The [`releases`](release.md#outputs) output of your `release` job, passed as `needs.release.outputs.releases`. With `{}`, the run pushes nothing. |
| `artifact` | string | empty | The name of the artifact with your gems, the same one that you give the [release workflow](release.md#inputs). The run reads it only when `releases` is `{}`, to say what it would publish. A run that published a release takes the gems from GitHub, whatever this input is. Empty means that a run with `{}` says nothing. |
| `environment` | string | empty | The name of an environment of your repository that the job references, with the option `deployment: false`, so GitHub doesn't create a deployment. A trusted publisher with the environment's name matches the job's token only then, and the environment's rules for branches and tags decide which runs may push. GitHub creates an environment that doesn't exist yet. Empty means none. |

The environment's rules apply to every run of the job. With a required reviewer or a wait timer, each run waits, and a deployment branch or tag rule has to allow trunk, your `release/X.Y` branches, and your version tags, as for the release workflow's [`app-environment`](release.md#a-github-app).

## Permissions

Grant the calling job these three, and no others:

| Permission | Why |
| - | - |
| `contents: read` | To read the files of the release that GitHub published. |
| `id-token: write` | To ask GitHub for the job's token, which RubyGems.org takes in exchange for a key. |
| `issues: write` | To file, update, and close the issue of a release the run can't publish. |

The workflow's job asks for all three, and GitHub doesn't start a run of your CI workflow whose calling job grants less: the whole run fails before any job starts.

## What a run says

| Message | Kind | Cause |
| - | - | - |
| `Cutter would publish invoice-1.2.0.gem to RubyGems.org.` | summary | The run didn't publish a release, and the artifact holds a gem whose version RubyGems.org lacks. Nothing was published. |
| `RubyGems.org has invoice-1.2.0.gem already.` | summary | The run didn't publish a release, and RubyGems.org has the version of the gem in the artifact, for its platform. |
| `RubyGems.org doesn't have invoice yet. Once GitHub has a release with it, run cutter connect rubygems invoice, which publishes it.` | summary | The run didn't publish a release, and RubyGems.org has no version of the gem in the artifact. |
| `The artifact holds nothing that Cutter would publish to RubyGems.org.` | summary | The run has no artifact with the name in the `artifact` input, or the artifact has no gem in it. |
| `Cutter can't tell what it would publish to RubyGems.org: invoice-1.2.0.gem is no gem that RubyGems can read` | summary | A file of the artifact isn't a gem, or a request to RubyGems.org failed. The job succeeds, and Cutter doesn't file an issue. |
| `RubyGems.org has the version of invoice-1.2.0.gem already, so Cutter published nothing of it` | notice | RubyGems.org answered 409 to the push, as after a run of the job again, or after a person pushed the version. |
| `Cutter can't publish v1.2.0 to RubyGems.org: GitHub has no published release of v1.2.0` | warning | GitHub has no published release of the tag. Cutter files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: the release v1.2.0 has no file whose name ends in .gem` | warning | The artifact that the release published holds no gem. Cutter files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: invoice-1.1.0.gem is named for no gem of 1.2.0` | warning | A gem's name carries another version than the release's, as from a build that doesn't check out the commit that the cut workflow gives, or ignores the version workflow's `version` output. Cutter pushes nothing of that file, and files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: Cutter didn't push invoice-1.2.0.gem, which RubyGems would install on a computer whose platform's gem is missing. It goes up once RubyGems.org has invoice-1.2.0-arm64-darwin.gem.` | warning | Another gem of the same name didn't reach RubyGems.org, for the reason in its warning: [The gem for the platform `ruby`](#the-gem-for-the-platform-ruby). Cutter files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: GitHub sent bytes of invoice-1.2.0.gem whose SHA-256 is not the digest it gives for the file` | warning | The download doesn't match GitHub's digest of the file. Cutter files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: RubyGems.org answered 404 to POST /api/v1/oidc/trusted_publisher/exchange_token` | warning | RubyGems.org refused to give a key for the job's token, as it does when no trusted publisher matches it: add one, or check its fields, as [Set up RubyGems.org](#set-up-rubygemsorg) says. The message gives RubyGems.org's status and nothing of its answer. Cutter files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: RubyGems.org answered 201 to POST /api/v1/oidc/trusted_publisher/exchange_token: the answer holds no key Cutter can read` | warning | RubyGems.org's answer isn't the JSON its API gives, as when something in between answers for it. Cutter files the issue. Run the job again later. |
| `Cutter can't publish v1.2.0 to RubyGems.org: RubyGems.org answered 403 to POST /api/v1/gems: You are not allowed to push this gem.` | warning | RubyGems.org refused the push, as it does for a gem that it doesn't have, or that has no matching trusted publisher, when another gem of your repository has one. The message ends with the first line of RubyGems.org's answer, up to 200 characters. Cutter files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: GitHub gave this job no ID token: grant id-token: write to the job that calls Cutter's workflow` | warning | The job's environment has no URL or token to ask GitHub for its token with. Cutter files the issue. |
| `Cutter can't publish v1.2.0 to RubyGems.org: GitHub answered 502 to GET /repos/acme/invoice/releases/tags/v1.2.0` | warning | A request to GitHub or RubyGems.org failed, as for a status Cutter didn't expect, a timeout, or a failed connection. Cutter files the issue. |
| `Cutter or its Ruby could not be downloaded, so no gem went to RubyGems.org; run the rubygems job of this run again` | warning | In a run for a branch, a download at the start of the job failed. Cutter can't file an issue without them, so only the run's page says so. |
| `the releases input is no object of releases with tags, as the release workflow's releases output is` | warning | The `releases` input isn't the release workflow's output. Cutter files the issue `Cutter can't tell which releases to publish to RubyGems.org`. |

In a run for a branch, neither a failed download nor an issue that GitHub refuses to file fails the job, since the [build cop](build-cop.md) would act on the released commit. The job writes a warning, and only the run's page says that the gems weren't pushed. In a run for a tag, such as `v1.0.0`, the job fails, as the release workflow's does: [Issues for a person](release.md#issues-for-a-person). In both, run the `rubygems` job again.

## What it doesn't do

- **Create a gem on RubyGems.org.** [`cutter connect rubygems`](cli.md#rubygemsorg) does, once for each gem.
- **Push a file that GitHub didn't publish.** It pushes from the GitHub release, never from the run's artifact, which it reads for a preview alone, so what RubyGems.org serves is what the release's page lists.
- **Attest a gem.** It pushes the gem without a Sigstore attestation.
- **Push a release on a later run.** Only the run that published a release, or that run's `rubygems` job run again, pushes it.
- **Push to any registry but RubyGems.org.** A job of yours after `release` can publish the same files elsewhere.

## Cost

A run makes one request to GitHub for each release, one download of each of its gems, one request for the job's token, one exchange with RubyGems.org, and one push of each gem. A run that says what it would publish downloads the artifact, and makes one request to RubyGems.org for each gem name in it. A run that pushes nothing doesn't ask for a token or a key.
