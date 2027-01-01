# Getting started

In this tutorial, we will make a small Ruby gem and put it on GitHub, where Cutter will release it for us, twice. We never pick a version number or push a tag. We write down what changed, and push.

You need [git](https://git-scm.com/), [Ruby](https://www.ruby-lang.org/) 3.2 or later, and a [GitHub](https://github.com/) account. The gem is only for practice, so you can delete it when we're done.

If you get stuck, ask on the [Cutter forum](https://forum.setdef.com/c/cutter), and say which step you're on.

## 1. Make the gem

First, we make a folder for the gem. Run these commands in your terminal:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
mkdir -p invoice/lib/invoice invoice/test invoice/.config invoice/.github/workflows
cd invoice
git init --initial-branch=main
```
<!-- SPDX-SnippetEnd -->

Now, we write four files. The first has the gem's version number. Create `lib/invoice/version.rb`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
module Invoice
  VERSION = "0.1.0"
end
```
<!-- SPDX-SnippetEnd -->

Create `lib/invoice.rb`, which does the gem's work:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require_relative "invoice/version"

module Invoice
  def self.total(lines) = lines.sum
end
```
<!-- SPDX-SnippetEnd -->

Create `test/invoice_test.rb`, which tests it:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require "minitest/autorun"
require_relative "../lib/invoice"

class InvoiceTest < Minitest::Test
  def test_adds_up_the_lines
    assert_equal 30, Invoice.total([10, 20])
  end
end
```
<!-- SPDX-SnippetEnd -->

Create `invoice.gemspec`, which tells RubyGems how to build the gem:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require_relative "lib/invoice/version"

Gem::Specification.new do |spec|
  spec.name = "invoice"
  spec.version = Invoice::VERSION
  spec.summary = "Adds up invoices"
  spec.authors = ["Your name"]
  spec.files = Dir["lib/**/*.rb"]
end
```
<!-- SPDX-SnippetEnd -->

Let's check that the test passes:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
ruby test/invoice_test.rb
```
<!-- SPDX-SnippetEnd -->

The last line should look like this:

```text
1 runs, 1 assertions, 0 failures, 0 errors, 0 skips
```

## 2. Write down what changed

Cutter reads a changelog to find out what is new. Create `CHANGELOG.md`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
# Changelog

## [Unreleased]

### Added

- `Invoice.total` adds up an invoice's lines.
```
<!-- SPDX-SnippetEnd -->

Notice the heading `## [Unreleased]`. We always write under it, and Cutter does the rest.

## 3. Add Cutter

Cutter needs to know which branch we push to. Create `.config/cutter.yml`, with this one line:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
trunk: main
```
<!-- SPDX-SnippetEnd -->

Now, we tell GitHub what to do each time we push. Create `.github/workflows/release.yml`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```yaml
name: Test and release

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read

jobs:
  prepare:
    uses: setdef/Cutter/.github/workflows/prepare.yml@v3.1.2
    permissions:
      contents: write
      actions: read
      issues: write

  test:
    needs: prepare
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
      - run: ruby test/invoice_test.rb

  package:
    needs: prepare
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          ref: ${{ needs.prepare.outputs.commit }}
          persist-credentials: false
      - uses: ruby/setup-ruby@145243922b4465b78e04dd66294782c7de45901f # v1.345.0
        with:
          ruby-version: "4.0"
      - run: gem build invoice.gemspec
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: release
          path: "*.gem"

  release:
    needs: [prepare, test, package]
    if: ${{ !cancelled() }}
    uses: setdef/Cutter/.github/workflows/release.yml@v3.1.2
    permissions:
      contents: write
      actions: write
      issues: write
    with:
      artifact: release
```
<!-- SPDX-SnippetEnd -->

It has four jobs. `prepare` and `release` are Cutter's. `test` and `package` are ours, and they run the test and build the gem.

Notice the line that starts with `ref:` in both of ours. With it, they work on the commit that Cutter is about to release.

## 4. Release 0.1.0

[Make a new repository](https://github.com/new) on GitHub, named `invoice`. Leave it empty: don't add a README, a `.gitignore`, or a license. Then push the gem to it, with your GitHub username in place of `YOU`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit -m "Add up an invoice's lines"
git remote add origin https://github.com/YOU/invoice.git
git push -u origin main
```
<!-- SPDX-SnippetEnd -->

Open the repository's **Actions** tab, and choose the run named after our commit. `prepare` starts first, then our two jobs, and then `release`. After a few minutes, all four are green.

When `release` is green, go back to the repository's front page. Under **Releases**, there is now **invoice 0.1.0**. Open it. Its notes are the line we wrote in the changelog, and its files include `invoice-0.1.0.gem`.

Let's see what Cutter did to get there. Pull its work:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git pull
git log --oneline
```
<!-- SPDX-SnippetEnd -->

There are two commits, and the newer one is Cutter's. Yours will have other letters and digits at the start:

```text
9c8b7a6 (HEAD -> main, tag: v0.1.0, origin/main) chore: release v0.1.0
5be1d07 Add up an invoice's lines
```

Notice `tag: v0.1.0` beside it. That is the commit GitHub tested, and the one it released.

Now, open `CHANGELOG.md`. Our line has moved under a heading with the version number and today's date, and `## [Unreleased]` is empty again, ready for the next change:

```markdown
# Changelog

## [Unreleased]

## [0.1.0] - 2026-12-27

### Added

- `Invoice.total` adds up an invoice's lines.

[Unreleased]: https://github.com/YOU/invoice/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/YOU/invoice/releases/tag/v0.1.0
```

The two links at the end are Cutter's too. On GitHub, they turn the headings into links to what changed.

## 5. Release the next version

Let's do it again, with a real change. In `lib/invoice.rb`, add a second method:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
require_relative "invoice/version"

module Invoice
  def self.total(lines) = lines.sum
  def self.average(lines) = total(lines) / lines.length
end
```
<!-- SPDX-SnippetEnd -->

In `test/invoice_test.rb`, add a test for it, below the first one:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```ruby
  def test_averages_the_lines
    assert_equal 15, Invoice.average([10, 20])
  end
```
<!-- SPDX-SnippetEnd -->

In `CHANGELOG.md`, write it down under `## [Unreleased]`:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```markdown
## [Unreleased]

### Added

- `Invoice.average` gives the average of an invoice's lines.
```
<!-- SPDX-SnippetEnd -->

Leave `lib/invoice/version.rb` alone. Before we push, take a guess: what will this version be?

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git add .
git commit -m "Average an invoice's lines"
git push
```
<!-- SPDX-SnippetEnd -->

Watch the run in the **Actions** tab. When `release` is green, there is a second release: **invoice 0.1.1**. Pull again, and look at the version number:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```sh
git pull
cat lib/invoice/version.rb
```
<!-- SPDX-SnippetEnd -->

```ruby
module Invoice
  VERSION = "0.1.1"
end
```

We never touched that file. Cutter saw something new under `### Added`, worked out that 0.1.1 comes after 0.1.0, and wrote it there: [How Cutter picks a version](explanation/versions.md).

## What you've made

You have a gem that releases itself. Each time you push a change and write it down, GitHub tests it, and Cutter releases it.

Next, do the same for a project of your own: [Set up a project](how-to/cutter-init.md). That also sets up Cutter's build cop, which takes back a change that breaks the tests. To read about why it all works this way, see [Why Cutter releases the way it does](explanation/releases.md).
