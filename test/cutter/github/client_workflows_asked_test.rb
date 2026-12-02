# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientWorkflowsAskedTest < ClientTestCase
  RELEASED = "1" * 40
  AT_COMMIT = "GET #{REPO}/contents/.github?ref=#{RELEASED}".freeze
  AT_DEFAULT = "GET #{REPO}/contents/.github".freeze

  def test_asks_for_the_folder_at_the_commit_and_at_the_default_branch
    client.workflows_differ?(RELEASED)

    assert_equal [AT_COMMIT, AT_DEFAULT], stand_in.requests.map(&:line)
  end

  def test_fails_when_github_cannot_list_the_folder
    stand_in.on(AT_COMMIT, { message: "Server Error" }, 500)

    assert_raises(Cutter::GitHub::Error) { client.workflows_differ?(RELEASED) }
  end
end
