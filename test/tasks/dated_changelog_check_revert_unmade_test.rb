# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckRevertUnmadeTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")

  def test_finds_a_commit_that_empties_the_dated_sections_and_names_one_that_has_no_parent
    revert = StreamCommit.reverting(0, PLAIN.without_dated_section)

    assert_equal 1, ChangelogRepository.problems_of(PLAIN, revert, trunk: 0).size
  end

  def test_finds_a_revert_that_git_cannot_make_without_a_conflict
    third = EDITED.entry("A third.")
    revert = StreamCommit.reverting(1, PLAIN)

    assert_equal 1, ChangelogRepository.problems_of(PLAIN, EDITED, third, revert, trunk: 2).size
  end

  def test_finds_a_revert_in_a_shallow_clone_that_lacks_the_parent_of_the_commit_it_reverts
    ChangelogRepository.of(PLAIN, EDITED, StreamCommit.reverting(1, PLAIN)) do |repository|
      assert_equal 1, repository.copy.shallow(2).problems.size
    end
  end
end
