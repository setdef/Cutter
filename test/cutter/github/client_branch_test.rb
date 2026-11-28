# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientBranchTest < ClientTestCase
  TAGGED = "2" * 40

  def test_finds_a_commit_off_a_branch_the_repository_does_not_have
    # The stand-in answers 404 to a comparison it holds no answer for, as
    # GitHub answers one with a branch that doesn't exist.
    refute client.on_branch?(TAGGED, "release/1.0")
  end

  def test_fails_when_github_cannot_compare_a_commit_with_a_branch
    stand_in.on("GET #{REPO}/compare/#{TAGGED}...trunk?per_page=1", { message: "Server Error" }, 500)

    assert_raises(Cutter::GitHub::Error) { client.on_branch?(TAGGED, "trunk") }
  end
end
