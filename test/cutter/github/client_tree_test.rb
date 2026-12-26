# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientTreeTest < ClientTestCase
  TAGGED = "2" * 40
  ENTRIES = [{ path: "Cargo.toml", mode: "100644", type: "blob", sha: "a" * 40 },
             { path: "crates", mode: "040000", type: "tree", sha: "b" * 40 },
             { path: "crates/cli/Cargo.toml", mode: "100755", type: "blob", sha: "c" * 40 },
             { path: "vendor/lib", mode: "160000", type: "commit", sha: "d" * 40 }].freeze

  def test_lists_every_file_of_the_commits_tree_at_any_depth
    tree(ENTRIES)

    assert_equal ["Cargo.toml", "crates/cli/Cargo.toml"], client.tree(TAGGED)
  end

  def test_lists_no_symbolic_link
    # Cutter writes no file through one, so it finds none to write.
    tree([*ENTRIES, { path: "docs/README.md", mode: "120000", type: "blob", sha: "e" * 40 }])

    assert_equal ["Cargo.toml", "crates/cli/Cargo.toml"], client.tree(TAGGED)
  end

  def test_gives_each_entry_of_the_commits_tree_by_its_path
    tree(ENTRIES)

    assert_equal(ENTRIES.to_h { [it[:path], it.values_at(:mode, :type, :sha)] },
                 tree_listing.entries(TAGGED).to_h.transform_values(&:key))
  end

  def test_asks_for_the_whole_tree_in_one_request
    tree([])
    client.tree(TAGGED)

    assert_equal ["GET #{REPO}/git/trees/#{TAGGED}?recursive=1"], stand_in.requests.map(&:line)
  end

  def test_lists_nothing_of_a_tree_github_cut_short
    tree(ENTRIES.take(1), "truncated" => true)

    assert_nil client.tree(TAGGED)
  end

  private

  def tree_listing = Cutter::GitHub::TreeListing.new(connection, "repos/acme/invoice")

  def tree(entries, listing = {})
    stand_in.on("GET #{REPO}/git/trees/#{TAGGED}?recursive=1",
                { "sha" => TAGGED, "tree" => entries, "truncated" => false }.merge(listing))
  end
end
