# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandPackagesTest < PrepareTestCase
  PACKAGES = "packages:\n  - {prefix: invoice/, changelog: invoice/CHANGELOG.md}\n  " \
             "- {prefix: receipt/, changelog: receipt/CHANGELOG.md}\n"

  def test_makes_one_commit_for_every_package_with_something_new
    packages("invoice" => InvoiceChangelog::TAGGED, "receipt" => InvoiceChangelog::TAGGED)
    prepare

    assert_equal ["chore: release invoice/v0.1.0, receipt/v0.1.0", '{"invoice/":"0.1.0","receipt/":"0.1.0"}', ""],
                 [made.message.lines.first.chomp, *outputs.values_at("versions", "version")]
  end

  def test_leaves_out_a_package_with_nothing_new
    packages("invoice" => InvoiceChangelog::TAGGED, "receipt" => "## [Unreleased]\n")
    prepare

    assert_equal ["0.1.0", '{"invoice/":"0.1.0"}'], outputs.values_at("version", "versions")
  end

  def test_says_where_to_give_the_path_of_a_packages_changelog_that_is_elsewhere
    packages("invoice" => "## [Unreleased]\n")
    prepare

    assert_includes summary, "receipt/CHANGELOG.md at c0ffee0 does not exist"
    assert_includes summary, "for a package as its changelog under packages"
  end

  private

  def packages(changelogs)
    files = changelogs.to_h { |name, text| ["#{name}/CHANGELOG.md", text] }
    held({ ".config/cutter.yml" => PACKAGES, **files }, tags: {}, releases: [])
  end
end
