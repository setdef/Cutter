# frozen_string_literal: true

require "test_helper"
require "support/init_replaced_test_case"

class InitReplacedEntriesTest < InitReplacedTestCase
  # Packages, and an entry that each of them shares.
  SHARED = <<~YAML
    packages:
      - {prefix: invoice/, changelog: gems/invoice/CHANGELOG.md}
    version-files:
      - {paths: gems/*/needs.yml, before: '{package}: "', after: '"'}
  YAML
  PACKAGES = "    packages: invoice/ gems/invoice/CHANGELOG.md\n      record"

  def test_keeps_the_entries_every_package_shares
    add(SETTINGS => SHARED)
    workflow("ci.yml", RELEASE.sub("    changelog: docs/CHANGELOG.md\n      record", PACKAGES))

    assert_includes init("--force").last, "version-files:\n  - paths: \"gems/*/needs.yml\"\n    before: " \
                                          "\"{package}: \\\"\"\n    after: \"\\\"\"\n"
  end
end
