# frozen_string_literal: true

require "test_helper"
require "support/package_record_test_case"

class RecordStepPackageLinksTest < PackageRecordTestCase
  PAGES = "https://github.com/acme/invoice"

  def test_links_each_release_at_the_foot_of_its_changelog
    record_each

    assert_equal [foot_links("invoice/v0.4.0", "0.4.0"), foot_links("receipt/v1.3.0", "1.3.0")],
                 [changelog_after(0, INVOICE).lines.last(2).join, changelog_after(1, RECEIPT).lines.last(2).join]
  end

  private

  def foot_links(tag, version)
    "[Unreleased]: #{PAGES}/compare/#{tag}...HEAD\n[#{version}]: #{PAGES}/releases/tag/#{tag}\n"
  end
end
