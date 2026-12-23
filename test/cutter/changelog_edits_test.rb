# frozen_string_literal: true

require "test_helper"
require "support/edited_trunk"

class ChangelogEditsTest < Minitest::Test
  def test_gives_a_commit_that_changes_the_changelog_and_other_documentation
    pages = ["README.md", "docs/how-to/export.md", "invoice/doc/total.markdown", "receipt/CHANGELOG.md"]

    assert_equal ["1"], EditedTrunk.new([["CHANGELOG.md", *pages]]).edits
  end

  def test_leaves_out_a_commit_that_changes_code_too
    assert_empty EditedTrunk.new([["CHANGELOG.md", "lib/invoice.rb"]]).edits
  end

  def test_leaves_out_a_commit_that_changes_markdown_outside_the_documentation
    assert_empty EditedTrunk.new([["CHANGELOG.md", "templates/invoice.md"]]).edits
  end

  def test_leaves_out_a_commit_that_leaves_the_changelog_alone
    assert_empty EditedTrunk.new([["README.md"]]).edits
  end

  def test_takes_the_changelog_for_documentation_whatever_its_name
    assert_equal ["1"], EditedTrunk.new([["NEWS"]]).edits("NEWS")
  end

  def test_leaves_out_a_commit_whose_files_github_may_not_list_in_full
    assert_empty EditedTrunk.documented(1).list(3000).edits
  end

  def test_gives_the_commits_oldest_first
    assert_equal %w[1 2], EditedTrunk.documented(2).edits
  end

  def test_takes_a_merge_as_one_commit_with_the_code_it_brings
    assert_empty EditedTrunk.documented(2).merge(0, ["CHANGELOG.md", "lib/invoice.rb"]).edits
  end

  def test_gives_every_one_of_a_hundred_commits
    assert_equal 100, EditedTrunk.documented(100).edits.size
  end

  def test_gives_none_of_more_commits_than_it_asks_about
    assert_empty EditedTrunk.documented(101).edits
  end
end
