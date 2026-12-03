# Check the version file of a project installed from its tag

In this guide, you add two jobs to your CI workflow. One turns trunk red when your version file says another version than your changelog calls for. The other stops the release of a tag whose version is not the one your version file says. You need them when people install your project straight from its git tag, so that the tagged tree says the version it is tagged as.

You need a CI workflow with a `release` job that calls Cutter's release workflow, as [Getting started](../getting-started.md) shows, and a version file that holds the version on one line. The examples use a gem, `invoice`, whose `lib/invoice/version.rb` has `VERSION = "0.4.0"`.

## Who needs this

Some projects are installed from a tag with no build between the tag and the installer: a gem that its users install with `gem "invoice", github: "acme/invoice", tag: "v0.4.0"` in their Gemfile, a Go module, or a Swift package. The installer reads the tagged tree as it is.

By default, Cutter takes the version from the tag: [your CI writes it into what it builds](publish-ci-artifacts.md#write-the-tags-version-into-your-project), and the [`record-command`](../reference/release.md#record-command) raises the version file on the branch the tag is on after the release. A project installed from its tag has no built copy to carry the version, so with that default the tagged tree says the version before it. Here, the version file changes before the tag, in the commit that changes the version. One job in your CI workflow checks it on every run for trunk, and another checks it on every run for a tag, before anything is published.

## Check runs for trunk

Add this job to your CI workflow, beside `release`. It needs `release`, and compares the version file with the release job's `version` output, which on a run for trunk is the version the commit would release as ([Outputs](../reference/release.md#outputs)):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  version-file:
    needs: release
    if: github.ref == 'refs/heads/trunk'
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0
          persist-credentials: false
      - name: Check that the version file says the version this commit releases as
        shell: bash
        env:
          RELEASE_VERSION: ${{ needs.release.outputs.version }}
          VERSION_FILE: lib/invoice/version.rb
        run: |
          last_release=$(git tag --list 'v[0-9]*' --merged HEAD --sort=-version:refname | sed -n 's/^v\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)$/\1/p' | sed -n 1p)
          expected="$RELEASE_VERSION"
          if [ -z "$expected" ]; then
            expected="$last_release"
          fi
          if [ -z "$expected" ]; then
            echo "No release yet, and the changelog lists nothing new: nothing to compare."
            exit 0
          fi
          actual=$(sed -n 's/^ *VERSION = "\([^"]*\)".*/\1/p' "$VERSION_FILE")
          if [ "$actual" = "1.0.0" ] && [ -n "$RELEASE_VERSION" ] && [[ "$last_release" == 0.* ]]; then
            echo "$VERSION_FILE says 1.0.0, which Cutter releases after the $last_release release whatever the changelog calls for."
            exit 0
          fi
          if [ "$actual" != "$expected" ]; then
            echo "::error file=$VERSION_FILE::$VERSION_FILE says '$actual', and it has to say '$expected'"
            exit 1
          fi
          echo "$VERSION_FILE says $actual, as it has to."
```
<!-- SPDX-SnippetEnd -->

Set `VERSION_FILE` to your version file, and change the `sed` expression if the file words the version another way.

- **`if: github.ref == 'refs/heads/trunk'`** runs the job for pushes to trunk and for `workflow_dispatch` on it. On a run for a tag, the job is skipped, and [the next section's job](#check-runs-for-a-tag) checks the tag.
- **`fetch-depth: 0`** fetches trunk's whole history. The job reads the tags that trunk's history holds, and a checkout of one commit has no history to read them from.
- **`RELEASE_VERSION` in `env:`** hands the output to the script as a variable, so nothing from the output is pasted into the script's text.

## What the job compares

| `version` | The version file has to say | Because |
| - | - | - |
| A version, such as `0.4.0` | That version | The changelog lists something new, so a release of this commit is `v0.4.0`, and the tag's tree would otherwise say another version. |
| Empty | The last release's version | The changelog lists nothing new, so this commit releases nothing, and its tree is the last release's. Or the changelog calls for a version whose tag exists already on a `release/X.Y` branch, which no tag on this commit can release ([The summary of a run on a branch](../reference/release.md#the-summary-of-a-run-on-a-branch)), so this commit releases nothing either. |

The job finds the last release's version in trunk's tags, to compare with when `version` is empty. List the version tags that trunk's history holds, newest version first:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
git tag --list 'v[0-9]*' --merged HEAD --sort=-version:refname
```
<!-- SPDX-SnippetEnd -->

```text
v1.0.0-rc.1
v0.4.0
v0.3.2
v0.3.1
```

The job keeps only the tags that are `v` and three numbers, since a tag such as `v1.0.0-rc.1` is never one of Cutter's releases. The first of the rest is the last release, so the job takes `0.4.0`. A tag on a `release/X.Y` branch isn't in trunk's history, and the list leaves it out. A repository with no release and nothing new in its changelog has no tag to compare with, and the job passes.

When the last release is a `0.X.Y` and `version` is a version, a version file that says exactly `1.0.0` passes too, so that the commit you tag as `v1.0.0`, which Cutter accepts whatever the changelog calls for, passes both jobs ([Release 1.0.0](release-1.0.md)).

> [!WARNING]
> After you release a fix from a `release/X.Y` branch, a trunk commit that holds that fix and no other new entry calls for the version you released there, and `version` is empty. Its version file has to say the last release in trunk's history, which is older than the fix. When it says the fix's version, as it does when the commit that landed the fix raised it, the job fails until an entry that calls for another version lands with its version file.

## Change the version file with the changelog entry

The job fails on a commit whose version file says another version than `version`. So the commit that adds the entry that changes the version, such as the first `### Added` entry after a release, also changes the version file. Work the version out by the rules in [How Cutter picks a version](../explanation/versions.md). When your version file is wrong, the job's error gives the version to write.

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```zsh
# Right: one commit holds the entry and the version it calls for.
git add CHANGELOG.md lib/invoice/version.rb
git commit -m "feat: export an invoice as CSV"

# Wrong: the commit with the entry says 0.3.2 while its entry calls for 0.4.0,
# so CI on trunk is red until the second commit lands.
git add CHANGELOG.md
git commit -m "feat: export an invoice as CSV"
git add lib/invoice/version.rb
git commit -m "chore: raise the version to 0.4.0"
```
<!-- SPDX-SnippetEnd -->

Entries after the first one that fixes the version, such as a second `### Added` entry before the release, leave it alone.

Cutter has no way to tell your contributors this rule, so write it in your project's contributing guide, such as `CONTRIBUTING.md`, where each contributor, person or agent, reads how to land a change: a commit that adds the entry that changes the version also changes the version file. The job's error tells a contributor only after the commit is on trunk and its run is red.

## Check runs for a tag

The job above is skipped for a tag, and it needs `release`, so in a tag's run GitHub creates it only after `release` has finished. It can't stop a release. Add a second job that runs before `release` and compares the version file with the tag's name without its leading `v`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  tag-version-file:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - name: Check that the version file says the tag's version
        shell: bash
        env:
          REF_TYPE: ${{ github.ref_type }}
          REF_NAME: ${{ github.ref_name }}
          VERSION_FILE: lib/invoice/version.rb
        run: |
          if [ "$REF_TYPE" != "tag" ]; then
            echo "This run is for a $REF_TYPE, not a tag: nothing to compare."
            exit 0
          fi
          expected="${REF_NAME#v}"
          actual=$(sed -n 's/^ *VERSION = "\([^"]*\)".*/\1/p' "$VERSION_FILE")
          if [ "$actual" != "$expected" ]; then
            echo "::error file=$VERSION_FILE::$VERSION_FILE says '$actual', and the tag $REF_NAME is for '$expected'"
            exit 1
          fi
          echo "$VERSION_FILE says $actual, as the tag $REF_NAME has to."
```
<!-- SPDX-SnippetEnd -->

Set `VERSION_FILE` to your version file, and change the `sed` expression if the file words the version another way, as in the job for trunk. Then put the job in the `needs:` of `release`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package, tag-version-file]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: write
      actions: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

- **No `if:`:** the job runs for every event, and its script passes at once unless the run is for a tag. GitHub skips a job whose `needs:` holds a skipped job ([`jobs.<job_id>.needs`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#jobsjob_idneeds)), so an `if:` that skipped this job on a run for trunk would skip `release` there too.
- **`REF_TYPE` and `REF_NAME` in `env:`** hand the run's ref to the script as variables, so nothing from the ref's name is pasted into the script's text.
- **No `fetch-depth: 0`:** the job reads only the version file of the tagged commit.

A tag on a commit whose version file says another version fails this job. The message gives both versions:

```text
lib/invoice/version.rb says '0.3.2', and the tag v0.4.0 is for '0.4.0'
```

`release` doesn't run when a job it needs failed, and Cutter stops a release when any other job of its run did not pass ([step 4](../reference/release.md#what-a-run-does)), so nothing is published. The tag stays, and its version is used up ([How Cutter picks a version](../explanation/versions.md)): put the right version in the version file on trunk, and release the next version from a commit that has it.

Tag a commit whose run on trunk passed, as [Release a version](release.md#pick-the-commit) says. That run passed the job for trunk, so the version file at that commit says the version Cutter accepts for its tag: the one the changelog calls for, or `1.0.0` after a `0.X.Y` release, [as the job for trunk lets it say](#what-the-job-compares). With both jobs, the version file and the tag agree on every release, and the changelog agrees with them on every release but `v1.0.0`.

The jobs differ in what Cutter's check that every other job passed can see. The job for a tag doesn't need `release`, so it is in the release job's `needs:`, as [Publish what your CI builds](publish-ci-artifacts.md#make-the-release-job-wait-for-every-job) says. The job for trunk needs `release`, and Cutter's check leaves out a job like that, since GitHub creates it only after `release` has finished.

## Leave `record-command` empty

Leave the release job's `record-command` input empty:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package, tag-version-file]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: write
      actions: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

The record step runs on the branch the tag is on, as it stands after the release, not as it stood at the tagged commit. When commits that call for `0.5.0` have landed since the tag, the version file says `0.5.0` there, and a `record-command` that wrote `0.4.0` into it would turn the check red. The tagged tree has the released version already, so the command has nothing to add.

## When trunk goes red

A version file that disagrees with the changelog fails the job, and trunk's run is red. Handle it as any broken commit: revert it, or let the build cop do so ([Put a red trunk right](build-cop.md)), and land the commit again with the version file changed.

## What this guide doesn't cover

- **Uploading the release's files.** The release job still publishes the files that your CI uploads as its artifact, so a run for a tag still needs one. Leave out the step that writes the tag's version into the build: [Publish what your CI builds](publish-ci-artifacts.md).
- **Release branches.** The job for trunk runs for trunk only, so nothing here checks the version file of a push to a `release/X.Y` branch. A tag on one is checked by the job for tags: [Release a fix for an older version](patch-release.md).
- **More than one version file.** The job reads one. When your project states its version in a second file, such as a lockfile, compare that file in the same script, and change both in the same commit.

## Related

- Every output of the release workflow: [Outputs](../reference/release.md#outputs).
- Why Cutter writes nothing to trunk before a release: [Why a release is a tag on a proven commit](../explanation/releases.md).
