# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientBranchPointTest < ClientTestCase
  RELEASED = "1" * 40
  REF = "GET #{REPO}/git/ref/heads/stable".freeze
  CREATE = "POST #{REPO}/git/refs".freeze
  UPDATE = "PATCH #{REPO}/git/refs/heads/stable".freeze

  def test_creates_a_branch_the_repository_does_not_have
    stand_in.on(CREATE, { ref: "refs/heads/stable" }, 201)

    assert_equal [[REF, CREATE], { "ref" => "refs/heads/stable", "sha" => RELEASED }], pointed
  end

  def test_forces_a_branch_to_the_commit
    points_somewhere
    stand_in.on(UPDATE, { ref: "refs/heads/stable" })

    assert_equal [[REF, UPDATE], { "sha" => RELEASED, "force" => true }], pointed
  end

  def test_fails_when_github_refuses_to_move_a_branch
    points_somewhere
    stand_in.on(UPDATE, { message: "Resource not accessible by integration" }, 403)

    assert_equal "GitHub answered 403 to #{UPDATE}", assert_raises(Cutter::GitHub::Error) { pointed }.message
  end

  private

  def points_somewhere = stand_in.on(REF, { ref: "refs/heads/stable", object: { type: "commit", sha: "2" * 40 } })

  def pointed
    client.branch("stable").point(RELEASED)
    requests = stand_in.requests
    [requests.map(&:line), requests.last.json]
  end
end
