# Check the version file of a project installed from its tag

In this guide, you add a job to your CI workflow that turns a run red, and stops its release, when your version file says another version than the run would release as. You need it when people install your project straight from its git tag, so that the tagged tree says the version it is tagged as.

You need a CI workflow with a `release` job that calls Cutter's release workflow, and a `version` job that calls Cutter's version workflow, as [Publish what your CI builds](publish-ci-artifacts.md#write-the-version-into-your-project) shows, and a version file that holds the version on one line. The examples use a gem, `invoice`, whose `lib/invoice/version.rb` has `VERSION = "0.4.0"`.

Not in v0.1.7 or earlier: [setdef/Cutter#54](https://github.com/setdef/Cutter/issues/54).

## Who needs this

Some projects are installed from a tag with no build between the tag and the installer: a gem that its users install with `gem "invoice", github: "acme/invoice", tag: "v0.4.0"` in their Gemfile, a Go module, or a Swift package. The installer reads the tagged tree as it is.

By default, Cutter takes the version from the version workflow: [your CI writes it into what it builds](publish-ci-artifacts.md#write-the-version-into-your-project), and the [`record-command`](../reference/release.md#record-command) raises the version file on the branch the commit is on after the release. A project installed from its tag has no built copy to carry the version, so with that default the tagged tree says the version before it. Here, the version file changes before the release, in the commit that changes the version, and one job checks it on every run for trunk or a tag, before anything is published.

## Check every run

Add this job to your CI workflow. It needs `version`, and compares the version file with its `version` output, which on a run for trunk is the version the commit would release as, and on a run for a tag is the tag's ([The version workflow](../reference/version.md#outputs)):

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  version-file:
    needs: version
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          fetch-depth: 0
          persist-credentials: false
      - name: Check that the version file says the version this run releases
        shell: bash
        env:
          RELEASE_VERSION: ${{ needs.version.outputs.version }}
          REF: ${{ github.ref }}
          VERSION_FILE: lib/invoice/version.rb
        run: |
          if [ "$REF" != "refs/heads/trunk" ] && [ "${REF#refs/tags/}" = "$REF" ]; then
            echo "This run is for $REF, neither trunk nor a tag: nothing to compare."
            exit 0
          fi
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

Set `VERSION_FILE` to your version file, and change the `sed` expression if the file words the version another way. Then put the job in the `needs:` of `release`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [version, test, package, version-file]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

- **No `if:`:** the job runs for every event, and its script passes at once unless the run is for trunk or a tag. GitHub skips a job whose `needs:` holds a skipped job ([`jobs.<job_id>.needs`](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#jobsjob_idneeds)), so an `if:` that skipped this job would skip `release` too.
- **In the `needs:` of `release`:** a run whose version file says another version releases nothing, since `release` doesn't run when a job it needs failed, and Cutter releases nothing when any other job of its run did not pass ([step 4](../reference/release.md#what-a-run-does)).
- **`fetch-depth: 0`** fetches the whole history. The job reads the tags that the history holds, and a checkout of one commit has no history to read them from.
- **`RELEASE_VERSION` and `REF` in `env:`** hand the output and the run's ref to the script as variables, so nothing from them is pasted into the script's text.

## What the job compares

| `version` | The version file has to say | Because |
| - | - | - |
| A version, such as `0.4.0` | That version | The changelog lists something new, so a release of this commit is `v0.4.0`, and the tag's tree would otherwise say another version. On a run for a tag you push, it is the tag's version. |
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

When the last release is a `0.X.Y` and `version` is a version, a version file that says exactly `1.0.0` passes too, so that the commit you tag as `v1.0.0`, which Cutter accepts whatever the changelog calls for, passes on its run for trunk as on its run for the tag ([Release 1.0.0](release-1.0.md)).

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

A commit whose version file says another version fails the job. The message gives both versions:

```text
::error file=lib/invoice/version.rb::lib/invoice/version.rb says '0.3.2', and it has to say '0.4.0'
```

On a run for a tag you push, nothing is published and the tag stays, and its version is used up ([How Cutter picks a version](../explanation/versions.md)): put the right version in the version file on trunk, and release the next version from a commit that has it.

## Leave `record-command` empty

Leave the release job's `record-command` input empty:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  release:
    needs: [version, test, package, version-file]
    uses: setdef/Cutter/.github/workflows/release.yml@2358c1e2ff846713041e8abdd1e851f5ff059ea9 # v0.1.7
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

The record step runs on the branch the released commit is on, as it stands after the release, not as it stood at that commit. When commits that call for `0.5.0` have landed since the tag, the version file says `0.5.0` there, and a `record-command` that wrote `0.4.0` into it would turn the check red. The tagged tree has the released version already, so the command has nothing to add.

## When trunk goes red

A version file that disagrees with the changelog fails the job, and trunk's run is red and releases nothing. Handle it as any broken commit: revert it, or let the build cop do so ([Put a red trunk right](build-cop.md)), and land the commit again with the version file changed.

## What this guide doesn't cover

- **Uploading the release's files.** Not in v0.1.7 or earlier: [setdef/Cutter#62](https://github.com/setdef/Cutter/issues/62). A project that people install from its tag builds nothing to publish, so it leaves the `artifact` input out of the release job, and the release has its notes and no files: [`artifact`](../reference/release.md#artifact). GitHub attaches the tagged tree to every release as its source code archives. A project that publishes files too uploads them as its artifact, and leaves out the step that writes the version into the build: [Publish what your CI builds](publish-ci-artifacts.md).
- **Release branches.** The job compares only on runs for trunk or a tag, so nothing here checks the version file of a push to a `release/X.Y` branch, which may release its commit: [Release a fix for an older version](patch-release.md).
- **More than one version file.** The job reads one. When your project states its version in a second file, such as a lockfile, compare that file in the same script, and change both in the same commit.

## Related

- Every output of the release workflow: [Outputs](../reference/release.md#outputs).
- Why Cutter writes nothing to trunk before a release: [Why a release is a tag on a proven commit](../explanation/releases.md).
