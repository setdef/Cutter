# frozen_string_literal: true

require "test_helper"
require "support/package_record_run"

class RecordPackageTest < Minitest::Test
  def test_dates_the_release_in_the_packages_changelog_alone
    run = PackageRecordRun.run
    invoice, receipt = run.changelogs

    assert_equal [0, PackageRecordRun::FILES.fetch(BillingRepository::RECEIPT)], [run.status, receipt]
    assert_match(/^## \[0\.4\.0\] - \d{4}-\d{2}-\d{2}$/, invoice)
  end

  def test_runs_the_record_command_with_the_packages_prefix_version_and_changelog
    assert_equal "invoice/ 0.4.0 gems/invoice/CHANGELOG.md\n", PackageRecordRun.run.version
  end

  def test_names_the_packages_tag_in_the_record_commit
    assert_match(%r{\Achore: record invoice/v0\.4\.0 in the changelog <}, PackageRecordRun.run.subject)
  end
end
