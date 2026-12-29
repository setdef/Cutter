# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandUnpassedTest < ReleaseCommandTestCase
  TITLE = "A job keeps Cutter from releasing from `trunk`"

  def test_files_an_issue_about_a_job_that_github_skipped
    held(jobs: [Cutter::Job.new(1, "docs", "skipped"), PASSED.last])

    assert_equal 0, release
    filed = tracker.changes.fetch(0)

    assert_equal TITLE, filed.title
    assert_includes filed.body, "docs did not pass in this run, so v0.4.0 is not released"
  end

  def test_files_no_issue_about_a_job_that_failed
    # The build cop settles a red run.
    held(jobs: [Cutter::Job.new(1, "docs", "skipped"), Cutter::Job.new(2, "test", "failure"), PASSED.last])
    release

    assert_empty tracker.changes
  end

  def test_files_an_issue_about_the_tag_that_a_person_pushed
    held(jobs: [Cutter::Job.new(1, "docs", "skipped"), PASSED.last], tags: { "v1.0.0" => PREPARED },
         tag_commits: { "v1.0.0" => PREPARED },
         files: { ["CHANGELOG.md", PREPARED] => InvoiceChangelog::RECORDED.sub("0.4.0", "1.0.0") })
    release({ "GITHUB_REF" => "refs/tags/v1.0.0", "GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v1.0.0",
              "GITHUB_SHA" => PREPARED }, note: nil)

    filed = tracker.changes.fetch(0)

    assert_equal "Cutter can't finish the release of `v1.0.0`", filed.title
    assert_includes filed.body, "Cutter releases nothing else from there until 1.0.0 is out"
  end
end
