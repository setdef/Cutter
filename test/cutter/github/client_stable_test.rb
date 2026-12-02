# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientStableTest < ClientTestCase
  REF = "GET #{REPO}/git/ref/heads/stable".freeze
  OLDER = "2" * 40

  def test_gives_the_commit_a_branch_points_at_asking_once
    stand_in.on(REF, { ref: "refs/heads/stable", object: { type: "commit", sha: OLDER } })

    assert_equal [[OLDER, OLDER], [REF]], asked_twice
  end

  def test_gives_no_commit_for_a_branch_the_repository_does_not_have
    assert_equal [[nil, nil], [REF]], asked_twice
  end

  def test_asks_nothing_until_asked
    client.branch("stable")

    assert_empty stand_in.requests
  end

  def test_fails_when_github_cannot_say_where_a_branch_points
    stand_in.on(REF, { message: "Server Error" }, 500)

    assert_equal "GitHub answered 500 to #{REF}",
                 assert_raises(Cutter::GitHub::Error) { client.branch("stable").commit }.message
  end

  private

  def asked_twice
    stable = client.branch("stable")
    [Array.new(2) { stable.commit }, stand_in.requests.map(&:line)]
  end
end
