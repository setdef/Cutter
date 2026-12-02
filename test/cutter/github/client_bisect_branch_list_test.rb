# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"
require "support/not_bisect_branches"

class GitHubClientBisectBranchListTest < ClientTestCase
  SHA = NotBisectBranches::SHA
  NEXT = "c" * 40
  MATCHING = "GET #{REPO}/git/matching-refs/heads/bisect/?per_page=100".freeze

  def test_lists_the_branches_named_bisect_and_a_sha
    stand_in.on(MATCHING, [{ ref: "refs/heads/bisect/#{SHA}", object: { sha: SHA } }])

    assert_equal ["bisect/#{SHA}"], cop.bisect_branches
  end

  def test_lists_no_branch_with_another_name
    refs = [*NotBisectBranches::NAMES.grep(%r{\Abisect/}), "bisect/#{NEXT}"].map { { ref: "refs/heads/#{it}" } }
    stand_in.on(MATCHING, refs)

    assert_equal ["bisect/#{NEXT}"], cop.bisect_branches
  end

  def test_follows_the_pages_of_branches
    stand_in.paginate(MATCHING, [{ ref: "refs/heads/bisect/#{SHA}" }], "/refs-page-2")
    stand_in.on("GET /refs-page-2", [{ ref: "refs/heads/bisect/#{NEXT}" }])

    assert_equal ["bisect/#{SHA}", "bisect/#{NEXT}"], cop.bisect_branches
  end
end
