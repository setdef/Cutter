# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class GitHistoryRevertedTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")

  def test_names_the_tree_that_reverting_a_commit_leaves
    assert_equal PLAIN.to_s, ChangelogRepository.reverted_text_of(PLAIN, EDITED, commit: 1, onto: 1)
  end

  def test_names_no_tree_when_reverting_the_commit_conflicts
    assert_nil ChangelogRepository.reverted_text_of(PLAIN, EDITED, EDITED.entry("A third."), commit: 1, onto: 2)
  end

  def test_names_no_tree_for_a_commit_the_repository_lacks
    assert_nil ChangelogRepository.reverted_text_of(PLAIN, commit: "0" * 40, onto: 0)
  end

  def test_names_no_tree_for_a_commit_that_the_commit_to_revert_on_lacks
    assert_nil ChangelogRepository.reverted_text_of(PLAIN, EDITED, commit: Stray.new(1), onto: 1)
  end

  def test_names_no_tree_for_a_commit_with_no_parent
    assert_nil ChangelogRepository.reverted_text_of(PLAIN, EDITED, commit: 0, onto: 1)
  end
end
