# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientTreeTest < ClientTestCase
  TAGGED = "2" * 40

  def test_lists_every_file_of_the_commits_tree_at_any_depth
    tree([{ path: "Cargo.toml", type: "blob" }, { path: "crates", type: "tree" },
          { path: "crates/cli/Cargo.toml", type: "blob" }, { path: "vendor/lib", type: "commit" }])

    assert_equal ["Cargo.toml", "crates/cli/Cargo.toml"], client.tree(TAGGED)
  end

  def test_asks_for_the_whole_tree_in_one_request
    tree([])
    client.tree(TAGGED)

    assert_equal ["GET #{REPO}/git/trees/#{TAGGED}?recursive=1"], stand_in.requests.map(&:line)
  end

  def test_lists_nothing_of_a_tree_github_cut_short
    tree([{ path: "Cargo.toml", type: "blob" }], "truncated" => true)

    assert_nil client.tree(TAGGED)
  end

  private

  def tree(entries, listing = {})
    stand_in.on("GET #{REPO}/git/trees/#{TAGGED}?recursive=1",
                { "sha" => TAGGED, "tree" => entries, "truncated" => false }.merge(listing))
  end
end
