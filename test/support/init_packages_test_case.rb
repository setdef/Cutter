# frozen_string_literal: true

require "support/init_test_case"

class InitPackagesTestCase < InitTestCase
  QUESTION = <<~TEXT
    The repository has 3 changelogs, and tags with the prefixes invoice/ and receipt/:
      CHANGELOG.md
      gems/invoice/CHANGELOG.md
      gems/receipt/CHANGELOG.md
    Does it release
      1  one project, with CHANGELOG.md
      2  packages apart: invoice/ with gems/invoice/CHANGELOG.md, receipt/ with gems/receipt/CHANGELOG.md
  TEXT

  PROMPT = "Answer 1 or 2: "

  PACKAGES = <<~YAML
    packages:
      - prefix: "invoice/"
        changelog: "gems/invoice/CHANGELOG.md"
      - prefix: "receipt/"
        changelog: "gems/receipt/CHANGELOG.md"
  YAML

  def initialize(name)
    super
    # A changelog at the root, a changelog for each of two packages, and a
    # tag of each package.
    add("gems/invoice/CHANGELOG.md" => "# Changelog\n", "gems/receipt/CHANGELOG.md" => "# Changelog\n")
    tag("invoice/v0.1.0", "receipt/v0.2.0")
  end
end
