# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientBisectBranchTest < ClientTestCase
  SHA = "b" * 40
  NEXT = "c" * 40
  MATCHING = "GET #{REPO}/git/matching-refs/heads/bisect/?per_page=100".freeze
  CREATE = "POST #{REPO}/git/refs".freeze
  DELETE = "DELETE #{REPO}/git/refs/heads/bisect/#{SHA}".freeze

  def test_lists_the_branches_whose_names_start_with_bisect
    stand_in.on(MATCHING, [{ ref: "refs/heads/bisect/#{SHA}", object: { sha: SHA } }])

    assert_equal ["bisect/#{SHA}"], cop.bisect_branches
  end

  def test_follows_the_pages_of_branches
    stand_in.paginate(MATCHING, [{ ref: "refs/heads/bisect/#{SHA}" }], "/refs-page-2")
    stand_in.on("GET /refs-page-2", [{ ref: "refs/heads/bisect/#{NEXT}" }])

    assert_equal ["bisect/#{SHA}", "bisect/#{NEXT}"], cop.bisect_branches
  end

  def test_creates_a_branch_at_a_commit
    stand_in.on(CREATE, { ref: "refs/heads/bisect/#{SHA}" }, 201)
    cop.create_branch("bisect/#{SHA}", SHA)
    created = request(0)

    assert_equal [CREATE, { "ref" => "refs/heads/bisect/#{SHA}", "sha" => SHA }], [created.line, created.json]
  end

  def test_raises_when_github_refuses_to_create_a_branch
    stand_in.on(CREATE, { message: "Reference already exists" }, 422)

    error = assert_raises(Cutter::GitHub::Error) { cop.create_branch("bisect/#{SHA}", SHA) }
    assert_equal "GitHub answered 422 to #{CREATE}", error.message
  end

  def test_deletes_a_branch
    stand_in.on(DELETE, {}, 204)
    cop.delete_branch("bisect/#{SHA}")

    assert_equal DELETE, request(0).line
  end

  def test_raises_when_github_refuses_to_delete_a_branch
    stand_in.on(DELETE, { message: "Reference does not exist" }, 422)

    assert_raises(Cutter::GitHub::Error) { cop.delete_branch("bisect/#{SHA}") }
  end
end
