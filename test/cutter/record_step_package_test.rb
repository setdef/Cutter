# frozen_string_literal: true

require "test_helper"
require "support/package_record_test_case"

class RecordStepPackageTest < PackageRecordTestCase
  def test_names_each_tag_in_its_record_commit
    record_each

    assert_equal(TAGS.map { "chore: record #{it} in the changelog" }, pushed.map(&:message))
  end

  def test_dates_each_release_in_its_changelog
    record_each

    assert_equal ["## [0.4.0] - 2026-11-27", "## [1.3.0] - 2026-11-27"],
                 [changelog_after(0, INVOICE).lines.fetch(2).chomp, changelog_after(1, RECEIPT).lines.fetch(2).chomp]
  end

  def test_changes_no_other_packages_changelog
    record_each
    first = pushed.first.files

    assert_equal [FILES.fetch(RECEIPT), first.fetch(INVOICE)], [first.fetch(RECEIPT), changelog_after(1, INVOICE)]
  end
end
