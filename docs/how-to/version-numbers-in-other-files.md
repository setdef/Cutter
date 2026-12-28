# How to keep the version number in your pages up to date

This guide shows you how to have Cutter write each new version number in files that it doesn't find by itself, such as the install line in your README.

Cutter finds the usual files with no setting: a gem's `version.rb` or gemspec, `package.json`, `Cargo.toml`, `pyproject.toml`, and their lockfiles. To see what it finds in your project, run:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
cutter lint --places
```
<!-- SPDX-SnippetEnd -->

```text
lib/invoice/version.rb:2:14: 0.4.0
Gemfile.lock:4:14: 0.4.0
```

## Add a line of a page

Say your README tells people to add this to their Gemfile:

```ruby
gem "invoice", github: "acme/invoice", tag: "v0.4.0"
```

Give Cutter the text before and after the number, in `.config/cutter.yml`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
version-files:
  - path: lib/invoice/version.rb
    kind: version.rb
  - path: Gemfile.lock
    kind: Gemfile.lock
    name: invoice
  - path: README.md
    before: 'github: "acme/invoice", tag: "v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

The first two entries are the files that Cutter found before. Once you list any file, Cutter goes by your list alone.

## Add every example in a folder

For install lines in many pages, give `paths` in place of `path`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
  - paths: docs/**/*.md
    before: 'github: "acme/invoice", tag: "v'
    after: '"'
```
<!-- SPDX-SnippetEnd -->

Cutter changes each one that states your last release, and leaves one that states another version, such as in a page about upgrading. Pages you add later are covered too.

> [!WARNING]
> **Give enough text that only your project's lines match.** With `before: "v"`, Cutter also changes another project's `v0.4.0` when yours happens to be at 0.4.0.

## Check it

Run `cutter lint --places` again, and look for the new lines. `cutter lint` fails when a line you listed is gone, as after somebody rewrote the paragraph, so run it with your tests too.

## Related

- Every key, and what Cutter finds: [Version files](../reference/version-files.md).
- To change files in any other way for a release, such as to generate a page: [`record-command`](../reference/settings.md#record-command).
