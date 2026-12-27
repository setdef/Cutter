# frozen_string_literal: true

require "test_helper"
require "support/rubygems_run"

class RubyGemsUnreadTest < Minitest::Test
  RUN = RubyGemsRun.run("[]", { "CUTTER_ISSUES" => "true", "GITHUB_REF_TYPE" => "branch" }) do |stand_in|
    stand_in.on("GET /repos/acme/invoice/issues?state=open&labels=cutter&per_page=100", [])
    stand_in.on("POST /repos/acme/invoice/issues", { "number" => 5, "html_url" => "https://example.com/5" }, 201)
  end

  def test_succeeds_so_that_no_commit_is_reverted_for_it
    assert_equal 0, RUN.status
  end

  def test_files_an_issue_that_says_which_input_to_give
    issue = RUN.asked("POST /repos/acme/invoice/issues").json

    assert_equal "Cutter can't tell which releases to publish to RubyGems.org", issue.fetch("title")
    assert_includes issue.fetch("body"), "`${{ needs.release.outputs.releases }}`"
  end
end
