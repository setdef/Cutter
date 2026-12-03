# frozen_string_literal: true

require "test_helper"
require "json"
require "support/build_cop_run"

class BuildCopIssuesExecutableTest < Minitest::Test
  def test_files_an_issue_for_the_report_and_succeeds
    assert_equal [0, 1], [BuildCopRun::RUNS[BuildCopKind.filing].status, filings.size]
  end

  def test_files_it_with_the_label_and_a_link_to_the_run
    filed = JSON.parse(filings.first.body)

    assert_equal [["cutter"], true], [filed.fetch("labels"), filed.fetch("body").include?("/actions/runs/7)")]
  end

  def test_never_writes_the_token_in_the_issue
    refute_includes filings.first.body, BuildCopKind::TOKEN
  end

  def test_files_nothing_with_issues_off
    assert_empty(BuildCopRun.of_workflow_change(true).requests.select { it.line == CannedIssues::FILED })
  end

  private

  def filings = BuildCopRun::RUNS[BuildCopKind.filing].requests.select { it.line == CannedIssues::FILED }
end
