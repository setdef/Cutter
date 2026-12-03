# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientBranchCreateTest < ClientTestCase
  CREATE = "POST #{REPO}/git/refs".freeze
  TARGET = ("1" * 40).freeze

  def test_creates_the_branch_without_asking_whether_it_exists_or_forcing_anything
    stand_in.on(CREATE, { ref: "refs/heads/release/1.0" }, 201)

    client.branch("release/1.0").create(TARGET)

    requests = stand_in.requests

    assert_equal [[CREATE], { "ref" => "refs/heads/release/1.0", "sha" => TARGET }],
                 [requests.map(&:line), requests.last.json]
  end

  def test_fails_when_the_branch_exists
    stand_in.on(CREATE, { message: "Reference already exists" }, 422)

    assert_equal "GitHub answered 422 to #{CREATE}",
                 assert_raises(Cutter::GitHub::Error) { client.branch("release/1.0").create(TARGET) }.message
  end
end
