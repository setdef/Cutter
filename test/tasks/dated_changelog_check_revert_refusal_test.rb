# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckRevertRefusalTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")

  def test_finds_a_revert_that_changes_the_dated_sections_in_another_way_than_the_commit_did
    revert = StreamCommit.reverting(1, PLAIN.entry("Another."))

    assert_equal 1, ChangelogRepository.problems_of(PLAIN, EDITED, revert, trunk: 1).size
  end

  def test_finds_a_commit_that_names_one_that_left_the_dated_sections_alone
    revert = StreamCommit.reverting(1, EDITED)

    assert_equal 1, ChangelogRepository.problems_of(PLAIN, PLAIN.pending("- A second fix."), revert, trunk: 1).size
  end

  def test_finds_a_change_back_that_names_no_commit
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, EDITED, PLAIN, trunk: 1).size
  end

  def test_finds_a_commit_that_only_mentions_the_commit_it_undoes
    undoing = StreamCommit.reverting(1, PLAIN).with(naming: "Undoes %s.")

    assert_equal 1, ChangelogRepository.problems_of(PLAIN, EDITED, undoing, trunk: 1).size
  end
end
