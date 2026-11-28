# Check the version file of a project installed from its tag

In this guide, you add a job to your CI workflow that turns trunk red when your version file says another version than your changelog calls for. You need it when people install your project straight from its git tag, so that the tagged tree says the version it is tagged as.

You need a CI workflow whose last job calls Cutter's release workflow, as [Getting started](../getting-started.md) shows, and a version file that holds the version on one line. The examples use a gem, `invoice`, whose `lib/invoice/version.rb` has `VERSION = "0.4.0"`.

## Who needs this

Some projects are installed from a tag with no build between the tag and the installer: a gem that its users install with `gem "invoice", github: "acme/invoice", tag: "v0.4.0"` in their Gemfile, a Go module, or a Swift package. The installer reads the tagged tree as it is.

By default, Cutter takes the version from the tag: [your CI writes it into what it builds](publish-ci-artifacts.md#write-the-tags-version-into-your-project), and the [`record-command`](../reference/release.md#record-command) raises the version file on trunk after the release. A project installed from its tag has no built copy to carry the version, so with that default the tagged tree says the version before it. Here, the version file changes before the tag, in the commit that changes the version, and a job in your CI workflow checks it on every run for trunk.

## Add the job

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
          expected="$RELEASE_VERSION"
          if [ -z "$expected" ]; then
            expected=$(git tag --list 'v[0-9]*' --merged HEAD --sort=-version:refname | sed -n '1s/^v//p')
          fi
          if [ -z "$expected" ]; then
            echo "No release yet, and the changelog lists nothing new: nothing to compare."
            exit 0
          fi
          actual=$(sed -n 's/^ *VERSION = "\([^"]*\)".*/\1/p' "$VERSION_FILE")
          if [ "$actual" != "$expected" ]; then
            echo "::error file=$VERSION_FILE::$VERSION_FILE says '$actual', and it has to say '$expected'"
            exit 1
          fi
          echo "$VERSION_FILE says $actual, as it has to."
```
<!-- SPDX-SnippetEnd -->

Set `VERSION_FILE` to your version file, and change the `sed` expression if the file words the version another way.

- **`if: github.ref == 'refs/heads/trunk'`** runs the job for pushes to trunk and for `workflow_dispatch` on it. On a run for a tag, the job is skipped.
- **`fetch-depth: 0`** fetches trunk's whole history. When `version` is empty, the job reads the tags that trunk's history holds, and a checkout of one commit has no history to read them from.
- **`RELEASE_VERSION` in `env:`** hands the output to the script as a variable, so nothing from the output is pasted into the script's text.

## What the job compares

| `version` | The version file has to say | Because |
| - | - | - |
| A version, such as `0.4.0` | That version | The changelog lists something new, so a release of this commit is `v0.4.0`, and the tag's tree would otherwise say another version. |
| Empty | The last release's version | The changelog lists nothing new, so this commit releases nothing, and its tree is the last release's. |

When `version` is empty, the job finds the last release's version in trunk's tags. List the version tags that trunk's history holds, newest version first:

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
v0.4.0
v0.3.2
v0.3.1
```

The first line is the last release, so the job takes `0.4.0`. A tag on a `release/X.Y` branch isn't in trunk's history, and the list leaves it out. A repository with no release and nothing new in its changelog has no tag to compare with, and the job passes.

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

## Leave `record-command` empty

Leave the release job's `record-command` input empty:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [test, package]
    uses: setdef/Cutter/.github/workflows/release.yml@v0.1.0
    permissions:
      contents: write
      actions: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

The record step runs on trunk as it stands after the release, not as it stood at the tagged commit. When commits that call for `0.5.0` have landed since the tag, the version file says `0.5.0` there, and a `record-command` that wrote `0.4.0` into it would turn the check red. The tagged tree has the released version already, so the command has nothing to add.

## Tag runs

Tag a commit whose run on trunk passed, as [Release a version](release.md#pick-the-commit) says. That run passed this job, so the commit's version file says the version Cutter accepts for its tag: Cutter releases a tag only when its version is the one the changelog calls for. The job is skipped for a tag, so nothing in the tag's run stops the release of a commit whose run on trunk failed this job.

The release job's check that every other job passed leaves out a job that needs `release`, since GitHub creates such a job only after `release` has finished. A job that doesn't need `release` has to be in its `needs:`, as [Publish what your CI builds](publish-ci-artifacts.md#make-the-release-job-wait-for-every-job) says.

## When trunk goes red

A version file that disagrees with the changelog fails the job, and trunk's run is red. Handle it as any broken commit: revert it, or let the build cop do so ([Put a red trunk right](build-cop.md)), and land the commit again with the version file changed.

## What this guide doesn't cover

- **Uploading the release's files.** The release job still publishes the files that your CI uploads as its artifact, so a run for a tag still needs one. Leave out the step that writes the tag's version into the build: [Publish what your CI builds](publish-ci-artifacts.md).
- **Release branches.** The job runs for trunk only, so nothing here checks the version file of a `release/X.Y` branch: [Release a fix for an older version](patch-release.md).
- **More than one version file.** The job reads one. When your project states its version in a second file, such as a lockfile, compare that file in the same script, and change both in the same commit.

## Related

- Every output of the release workflow: [Outputs](../reference/release.md#outputs).
- Why Cutter writes nothing to trunk before a release: [Why a release is a tag on a proven commit](../explanation/releases.md).
