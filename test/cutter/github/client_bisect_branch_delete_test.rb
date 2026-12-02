# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"
require "support/not_bisect_branches"

class GitHubClientBisectBranchDeleteTest < ClientTestCase
  SHA = NotBisectBranches::SHA
  DELETE = "DELETE #{REPO}/git/refs/heads/bisect/#{SHA}".freeze

  def test_deletes_a_branch_named_bisect_and_a_sha
    stand_in.on(DELETE, {}, 204)
    cop.delete_branch("bisect/#{SHA}")

    assert_equal DELETE, request(0).line
  end

  def test_raises_when_github_refuses_to_delete_a_branch
    stand_in.on(DELETE, { message: "Reference does not exist" }, 422)

    assert_raises(Cutter::GitHub::Error) { cop.delete_branch("bisect/#{SHA}") }
  end

  def test_deletes_no_branch_with_another_name
    NotBisectBranches::NAMES.each { |name| assert_raises(Cutter::GitHub::Error, name) { cop.delete_branch(name) } }

    assert_empty stand_in.requests
  end
end
