# frozen_string_literal: true

require "test_helper"
require "support/packages_record_run"

class RecordPackagesTest < Minitest::Test
  def test_dates_each_released_package_in_its_changelog
    run = PackagesRecordRun.run

    assert_equal [0, ["0.4.0", "1.3.0"]], [run.status, run.changelogs.map { it[/^## \[(\d+\.\d+\.\d+)\] - /, 1] }]
  end

  def test_records_each_release_in_a_commit_of_its_own
    assert_equal ["chore: record receipt/v1.3.0 in the changelog", "chore: record invoice/v0.4.0 in the changelog"],
                 PackagesRecordRun.run.subjects
  end
end
