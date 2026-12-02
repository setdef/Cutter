# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"
require "support/not_bisect_branches"

class GitHubClientBisectBranchTest < ClientTestCase
  SHA = NotBisectBranches::SHA
  CREATE = "POST #{REPO}/git/refs".freeze

  def test_creates_a_branch_at_the_commit_whose_sha_is_in_its_name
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

  def test_creates_no_branch_with_another_name
    NotBisectBranches::NAMES.each { |name| assert_raises(Cutter::GitHub::Error, name) { cop.create_branch(name, SHA) } }

    assert_empty stand_in.requests
  end

  def test_creates_no_branch_at_a_commit_other_than_the_one_in_its_name
    ["trunk", "c" * 40, SHA.upcase].each do |commit|
      assert_raises(Cutter::GitHub::Error, commit) { cop.create_branch("bisect/#{SHA}", commit) }
    end

    assert_empty stand_in.requests
  end
end
