# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientRepositoryTest < ClientTestCase
  RELEASED = "1" * 40
  TAGGED = "2" * 40

  def test_lists_each_tags_commit_across_pages
    stand_in.paginate("GET #{REPO}/tags?per_page=100", [{ name: "v0.3.2", commit: { sha: RELEASED } }], "/page-2")
    stand_in.on("GET /page-2", [{ name: "v0.4.0", commit: { sha: TAGGED } }])

    assert_equal({ "v0.3.2" => RELEASED, "v0.4.0" => TAGGED }, client.tags)
  end

  def test_finds_a_commit_before_another_in_its_history
    compare(RELEASED, TAGGED, "ahead")

    assert_equal :before, client.place(RELEASED, TAGGED)
  end

  def test_finds_a_commit_is_no_ancestor_of_itself
    compare(TAGGED, TAGGED, "identical")

    assert_nil client.place(TAGGED, TAGGED)
  end

  def test_finds_a_commit_is_no_ancestor_of_one_on_another_line
    compare(RELEASED, TAGGED, "diverged")

    assert_nil client.place(RELEASED, TAGGED)
  end

  def test_finds_a_commit_before_a_branchs_tip
    compare(RELEASED, "trunk", "ahead")

    assert client.on_branch?(RELEASED, "trunk")
  end

  def test_finds_a_commit_at_a_branchs_tip
    compare(TAGGED, "trunk", "identical")

    assert client.on_branch?(TAGGED, "trunk")
  end

  def test_finds_a_commit_off_a_branch
    compare(TAGGED, "trunk", "diverged")

    refute client.on_branch?(TAGGED, "trunk")
  end

  private

  def compare(base, head, status)
    fork = { sha: "0" * 40 }
    commit = { sha: base, commit: { message: "feat: read CSV" }, parents: [fork] }
    stand_in.on("GET #{REPO}/compare/#{base}...#{head}?per_page=1",
                { status:, base_commit: commit, merge_base_commit: fork })
  end
end
