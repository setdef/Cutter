# frozen_string_literal: true

require "test_helper"
require "json"
require "support/canned_filing"
require "support/release_run"

class ReleaseIssuesTest < Minitest::Test
  # A run for a tag whose name is no version, with issues on.
  RUN = ReleaseRun.against("secret-token", CannedFiling, "GITHUB_REF_NAME" => "v0.4", "CUTTER_ISSUES" => "true",
                           &:answer)

  def test_files_an_issue_for_the_check_that_stopped_the_release_and_succeeds
    assert_equal [0, ["Cutter can't finish the release of `v0.4`"]], [RUN.status, filings.map { it.fetch("title") }]
  end

  def test_never_writes_the_token_in_the_issue
    refute_includes RUN.requests.find { it.line == CannedIssues::FILED }.body, "secret-token"
  end

  private

  def filings = RUN.requests.select { it.line == CannedIssues::FILED }.map { JSON.parse(it.body) }
end
