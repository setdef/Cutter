# How to leave out work that a change doesn't need

This guide shows you how to have each run do only the work that its change needs, such as no tests for a change to the documentation, and still release. That saves time, and in a private repository it saves runner minutes.

You need a project that Cutter releases, or [Set up a project](cutter-init.md) at hand.

## Skip the steps, not the job

Cutter releases a version once every other job of its run has passed, and a job that GitHub skipped [hasn't passed](../explanation/releases.md#a-skipped-job-holds-a-version-back). GitHub skips a job whose `if:` is false, and then the jobs that need it. So a condition on a job holds your versions back:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  # Wrong: when the condition is false, Cutter releases nothing.
  docs:
    needs: [prepare, plan]
    if: needs.plan.outputs.docs == 'true'
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - run: bin/check-docs
```
<!-- SPDX-SnippetEnd -->

Put the condition on each step of the job instead. When it's false, GitHub starts the job and skips its steps, and the job passes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  # Right: the job passes, whether it had work or not.
  docs:
    needs: [prepare, plan]
    runs-on: ubuntu-24.04
    steps:
      - if: needs.plan.outputs.docs == 'true'
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - if: needs.plan.outputs.docs == 'true'
        run: bin/check-docs
```
<!-- SPDX-SnippetEnd -->

Here, the output `docs` of a job `plan` says whether the pages changed. [Plan the work in one job](#plan-the-work-in-one-job) shows how to write such a job.

If Cutter held a version back for a skipped job, push the corrected workflow. The changes go out with that push.

A job that needs `release`, such as one that publishes to a registry, keeps its `if:`. It starts after Cutter has looked at the others.

## Move out a job that no release waits for

Put a job that has nothing to do with what you release, such as one that publishes your website, in a workflow of its own. A test or a build stays, since it keeps a broken version from going out. Cutter looks only at the jobs of the run that releases, and the build cop doesn't revert a commit for the other workflow. That one can run for changes to some files alone, and then no other change starts a runner:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
on:
  push:
    branches: [main]
    paths: ["docs/**"]
```
<!-- SPDX-SnippetEnd -->

Don't put `paths:` or `paths-ignore:` in the workflow that has Cutter's jobs. Cutter releases in its runs, and the build cop needs one for each push.

## Plan the work in one job

For work that a release waits for, such as tests and builds, have one job look at what changed, and let the others go by its answer. In this example, the tests run on three systems. A change to the documentation needs none of them, a change in `ext/macos/` or `ext/windows/` needs those of one system, and any other change needs them all. So does a run that releases:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  plan:
    needs: prepare
    runs-on: ubuntu-24.04
    outputs:
      systems: ${{ steps.plan.outputs.systems }}
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
          fetch-depth: 0
      - name: Say which systems have work
        id: plan
        env:
          VERSIONS: ${{ needs.prepare.outputs.versions }}
        run: |
          systems=(ubuntu-24.04 macos-15 windows-2025)
          if [ "$GITHUB_EVENT_NAME" = push ] && [ "$VERSIONS" = '{}' ] &&
             released=$(git describe --tags --abbrev=0 --match 'v*'); then
            changed=$(git diff --name-only --no-renames "$released" HEAD)
            needed=()
            while read -r file; do
              case "$file" in
                docs/* | *.md) ;;
                ext/macos/*) needed+=(macos-15) ;;
                ext/windows/*) needed+=(windows-2025) ;;
                *) needed=("${systems[@]}"); break ;;
              esac
            done <<< "$changed"
            systems=("${needed[@]}")
          fi
          echo "systems=$(jq -cn '$ARGS.positional' --args "${systems[@]}")" | tee -a "$GITHUB_OUTPUT"

  test:
    needs: [prepare, plan]
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-24.04, macos-15, windows-2025]
    runs-on: ${{ contains(fromJSON(needs.plan.outputs.systems), matrix.os) && matrix.os || 'ubuntu-24.04' }}
    env:
      NEEDED: ${{ contains(fromJSON(needs.plan.outputs.systems), matrix.os) }}
    steps:
      - if: env.NEEDED == 'true'
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - if: env.NEEDED == 'true'
        uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
          bundler-cache: true
      - if: env.NEEDED == 'true'
        run: bundle exec rake test
```
<!-- SPDX-SnippetEnd -->

Add `plan` to the `needs:` of `release`. When only a page has changed, the log of `plan` says `systems=[]`. Each `test` job then starts on Linux, skips its steps, and is green within seconds.

To fit the example to your project, change the systems, and the paths after `case`. Keep the rest of the plan:

- **It does everything in a run that isn't for a push.** The build cop starts such runs to find the commit that broke trunk. It takes a job that passes there for one that did its work, so a plan that leaves work out there can cost you a good commit.
- **It does everything in a run that releases,** where `versions` isn't `{}`. Everything that goes out is then tested and built in that run.
- **It does everything for a path that it doesn't know,** in the line that starts with `*)`. Give a path a line only if you know what reads it. A folder that you add later is tested until you do.
- **It compares with your last release,** whose tag `fetch-depth: 0` gets. Cutter tags a commit only once its run has passed, so whatever isn't released yet is tested in each run. The exception is 1.0.0, whose tag you push before its tests. If they fail, delete the tag, or the plan goes on comparing with it and leaves out what failed: [If 1.0.0 doesn't come out](release-1.0.md#if-100-doesnt-come-out).

> [!WARNING]
> **Don't compare with the commit before.** Say one push breaks the tests, and the next changes a page. The run of the second leaves the tests out and passes. Trunk is then green with the broken code on it, and Cutter can release it.
>
> <!--
> SPDX-SnippetBegin
> SPDX-License-Identifier: MIT-0
> SPDX-SnippetCopyrightText: 2026 setdef
> -->
> ```sh
> # Wrong: misses what the pushes before this one changed.
> changed=$(git diff --name-only HEAD^ HEAD)
> ```
> <!-- SPDX-SnippetEnd -->

## Leave out a build by the same plan

A build in every run shows at once when a change breaks it. To leave out one that nothing since your last release can affect, have it go by the plan too. Give the job the `runs-on:` and `env:` of `test`, `plan` in its `needs:`, and the `if:` on each step. A job that merges [the files of several platforms](publish-files.md#build-for-several-platforms) has work when any of them has:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  merge:
    needs: [plan, package]
    runs-on: ubuntu-24.04
    steps:
      - if: needs.plan.outputs.systems != '[]'
        uses: actions/upload-artifact/merge@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          pattern: release-*
```
<!-- SPDX-SnippetEnd -->

In a run that builds nothing, GitHub shows the error `Unable to download artifact(s)` in the job `release`. The job passes, and there was nothing to release.

## If you have several packages

Have the plan list packages in place of systems. In this example, the gem `receipt` needs the gem `invoice`. A change in `gems/receipt/` can break the build of `receipt` alone. A change in `gems/invoice/` can break both, so it has no line in the plan, and falls under `*)`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  plan:
    needs: prepare
    runs-on: ubuntu-24.04
    outputs:
      packages: ${{ steps.plan.outputs.packages }}
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
          fetch-depth: 0
      - name: Say which packages to build
        id: plan
        env:
          VERSIONS: ${{ needs.prepare.outputs.versions }}
        run: |
          needed=(invoice/ receipt/)
          if [ "$GITHUB_EVENT_NAME" = push ] && released=$(git describe --tags --abbrev=0 --match '*/v*'); then
            changed=$(git diff --name-only --no-renames "$released" HEAD)
            all=("${needed[@]}")
            needed=()
            while read -r file; do
              case "$file" in
                docs/* | *.md) ;;
                gems/receipt/*) needed+=(receipt/) ;;
                *) needed=("${all[@]}"); break ;;
              esac
            done <<< "$changed"
          fi
          packages=$(jq -c 'keys + $ARGS.positional | unique' --args "${needed[@]}" <<< "$VERSIONS")
          echo "packages=$packages" | tee -a "$GITHUB_OUTPUT"

  package:
    needs: [prepare, plan]
    runs-on: ubuntu-24.04
    env:
      NEEDED: ${{ needs.plan.outputs.packages != '[]' }}
    steps:
      - if: env.NEEDED == 'true'
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - if: env.NEEDED == 'true'
        uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
      - name: Build the gems
        if: env.NEEDED == 'true'
        env:
          PACKAGES: ${{ needs.plan.outputs.packages }}
        run: |
          for package in $(jq -r '.[]' <<< "$PACKAGES"); do
            gem=${package%/}
            mkdir -p "release/$gem"
            (cd "gems/$gem" && gem build "$gem.gemspec" && mv "$gem"-*.gem "../../release/$gem/")
          done
      - if: env.NEEDED == 'true'
        uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: release/
          if-no-files-found: error
```
<!-- SPDX-SnippetEnd -->

The rules for the first plan hold here too, but for one: a run that releases doesn't build every package. `versions` lists those that it releases, and the plan adds them to the ones that a change can affect, so whatever goes out is always built. Tests can go by the same list.

## What it costs

Each job with nothing to do still takes a runner for a few seconds. In a private repository, GitHub [counts that as a whole minute](https://docs.github.com/en/billing/reference/actions-runner-pricing). When only a page has changed, the plan and the tests of the example come to four minutes, one for each job. They are all Linux minutes, which cost less than those of Windows or macOS, and no job waits for a Mac.

## Related

- What Cutter does about a version that it held back: [When a version doesn't come out](../reference/release.md#when-a-version-doesnt-come-out).
- What the build cop needs of your jobs: [What your workflow needs](../reference/build-cop.md#what-your-workflow-needs).
