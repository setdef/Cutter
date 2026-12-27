# Keep the version files of a project installed from its tag in step

In this guide, you list the files that state your project's version in `.config/cutter.yml`, so that the tree of each tag states the version it is tagged as. You need it when people install your project straight from its git tag.

You need a CI workflow with a `release` job that calls Cutter's release workflow, and a job that calls Cutter's version workflow, as [Calling it](../reference/version.md#calling-it) shows. A project that also publishes files has a `cut` job in place of that one: [Publish what your CI builds](publish-ci-artifacts.md#build-the-commit-that-cutter-cuts). The examples use a gem, `invoice`, whose `lib/invoice/version.rb` has `VERSION = "0.4.0"`.

## Who needs this

Some projects are installed from a tag with no build between the tag and the installer: a gem that its users install with `gem "invoice", github: "acme/invoice", tag: "v0.4.0"` in their Gemfile, a Go module, or a Swift package. The installer reads the tagged tree as it is.

A tag can point only at a commit that exists, so a tagged tree states its version only when the version was written in a commit before the tag. Once your tests pass, Cutter makes such a commit on the one that was tested, with the version in the files you list, and the same run tags it. The commit that records the release then writes the version into the files on your branch.

In the version commit, Cutter changes the version on the lines you declare, and nothing else. Cutter doesn't run a generator, and doesn't commit anything the run built, such as a checksums file. A file you keep in step with the version in another way stays as you last committed it: [The version commit](../reference/release.md#the-version-commit).

## List your version files

When you list none, Cutter finds the files of the kinds it ships that state the version of your last release, such as `lib/invoice/version.rb`, and their lockfiles: [Files Cutter finds](../reference/release.md#files-cutter-finds). List them when you want files it doesn't find, such as an install line in your README.

Add `version-files` to `.config/cutter.yml`, at your repository's root, with an entry for each file that states the version:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
```
<!-- SPDX-SnippetEnd -->

With `kind: version.rb`, Cutter finds the line `VERSION = "0.4.0"`, as `bundle gem` writes it. [Declarations](../reference/release.md#declarations) lists the kinds Cutter reads and writes, such as `gemspec`, `package.json`, `Cargo.toml`, `pyproject.toml`, and the lockfiles `Gemfile.lock`, `Cargo.lock`, `uv.lock`, and `package-lock.json`. A gemspec that reads `VERSION` from `version.rb`, as `bundle gem` writes it, needs no entry.

For a file of another kind, give the literal text before and after the version on its line, and, where another line could match first, the text that starts the line to look below. This entry finds the tag in the install line of a README:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - path: README.md
    below: "## Install"
    before: 'tag: "v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

Cutter looks below the first line that starts with `## Install`, up to the next line that starts with `#`, for the first line that holds `tag: "v`, a version, and `"`, and writes the version there. It changes no other byte of the file.

> [!WARNING]
> Every text is literal, never a regular expression. `before: "VERSION = '"` finds nothing in a file that writes `VERSION = "0.4.0"`, and a run that finds no line for an entry releases nothing, and Cutter names the file in a warning and an issue.

## Keep every example in your pages in step

An entry with a `path` covers one line. To keep each install line of your documentation in step, wherever it is, give `paths`, a pattern, in place of `path`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - paths: docs/**/*.md
    before: 'gem "invoice", github: "acme/invoice", tag: "v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

In every Markdown file below `docs/`, Cutter raises each `gem "invoice", github: "acme/invoice", tag: "v0.4.0"` that states your last release, and leaves one that you set to another version, such as in a page about an upgrade. The entry covers a page you add later too. Give enough text in `before` that only your project's lines hold it: [Places in many files](../reference/release.md#places-in-many-files) has the pattern's rules, and which versions Cutter changes.

Before you release, run `cutter lint`, in your CI too. It fails when a file or a line you list is gone, as after someone rewraps a paragraph or moves a file, or when a line states a version Cutter can't read: [`cutter lint`](../reference/cli.md#cutter-lint). Run `cutter lint --places` to see each line Cutter will write your next version in: [Get the command line](get-cutter.md).

A repository of several packages gives each package's files in its entry of `packages`: [Declarations](../reference/release.md#declarations).

## Keep your other jobs out of the files

Cutter writes the files, so nothing else should raise them:

- Leave the files out of your `record-command`, and delete a `record-command` that only raises them. `record-command` is deprecated, and a later major version of Cutter will remove it: `version-files` keeps your version files in step before the tag, with no command to run ([Deprecated settings](../reference/release.md#deprecated-settings)). The record step runs the command on the branch as it stands after the release, where a later version commit may have written a higher version.
- If you copied a job that compares a version file with the version workflow's output, from an earlier version of this guide, delete it, and take it out of the `needs:` of `release`. It fails the run of every commit whose files Cutter hasn't written yet.
- You needn't raise the files with the changelog entry. A commit whose files state the version its changelog calls for releases with no version commit, and a passing run writes a version that its changelog calls for over a lower one. It never writes over a higher one.

## What happens on trunk

Say the last release is `v0.4.0`, and you land a commit, `4f2a9c1`, with a `### Added` entry. Its tests pass, and the `cut` job makes `9c8b7a6` on it, in which `lib/invoice/version.rb` states `0.4.1` and nothing else differs. The `release` job tags `9c8b7a6` as `v0.4.1`. In a project that publishes no files and sets [`tag-tested-commits-only`](../reference/release.md#tag-tested-commits-only) to `false`, the `release` job makes that commit too. Then it pushes the record commit to trunk, which dates `v0.4.1` in your changelog and writes `0.4.1` into the file there, also when others have pushed since.

When nobody has, trunk gets `9c8b7a6` too, below the record commit. Otherwise it stays beside trunk, and only the tag holds it: `git fetch --tags` gets it, where `git pull` doesn't.

Cutter pushes with the run's token, so a rule on trunk has to let `github-actions[bot]` push: [Let Cutter push to trunk](../reference/README.md#let-cutter-push-to-trunk). The same holds for a release branch.

No CI run tests `9c8b7a6`: the run of `4f2a9c1` tested all of it but the version. When a check of yours has to see the commit that gets the tag, set `tag-tested-commits-only: true` in `.config/cutter.yml`. Cutter then writes the version in a commit on trunk first, and the CI run of that commit releases it: [`tag-tested-commits-only`](../reference/release.md#tag-tested-commits-only).

The build cop never reverts a version commit, even when it turns trunk red, since the next passing run would write it again. It reports the commit instead, and you put the cause right, in the declarations or in what the version broke: [What it never reverts](../reference/build-cop.md#what-it-never-reverts).

## Release a version you tag yourself

Cutter never picks 1.0.0, so a version commit never writes it, and it never lowers a version you declared. Write `1.0.0` into your version files in the commit you tag `v1.0.0`, or in an earlier commit. A run for a commit whose files state a version higher than the one it previews writes nothing and releases nothing from that commit, whether or not the tag is pushed yet, and says so in a notice ([A version higher than the preview](../reference/release.md#a-version-higher-than-the-preview)). The order of your pushes doesn't matter ([Release 1.0.0](release-1.0.md)).

A run for a tag whose tree doesn't state the tag's version in every listed file releases nothing, files the release's issue, and says what each file states:

```text
the version files at 4f2a9c1 don't all state 1.0.0: lib/invoice/version.rb states 0.4.0; tag the next version on a commit whose version files state it
```

The tag's version is used up once you push it, so write the next version into the files, and tag that one.

## What this guide doesn't cover

- **Uploading the release's files.** A project that people install from its tag builds nothing to publish, so it leaves the `artifact` input out of the release job, and the release has its notes and no files: [`artifact`](../reference/release.md#artifact). GitHub attaches the tagged tree to every release as its source code archives.
- **A version stated across several lines,** or on a line that no literal texts tell apart from another line. No entry can describe it, so Cutter can't keep that file in step.

## Related

- Why a release is a tag on a commit CI tested, and the version commit's place in it: [Why a release is a tag on a proven commit](../explanation/releases.md).
- Every key of a declaration, each kind's line, and every message: [Version files](../reference/release.md#version-files).
