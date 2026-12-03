# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")

  def test_finds_nothing_in_a_commit_that_adds_an_entry_to_the_unreleased_section
    assert_empty ChangelogRepository.problems_of(PLAIN, PLAIN.pending("- A second fix."))
  end

  def test_finds_nothing_in_a_commit_that_leaves_the_changelog_alone
    assert_empty ChangelogRepository.problems_of(PLAIN, PLAIN)
  end

  def test_finds_a_commit_that_edits_a_line_of_a_dated_section
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, EDITED).size
  end

  def test_says_to_move_the_entry_and_names_the_commit
    assert_match(/\A\h{7} \(docs: edit the changelog\) changes a dated section .*`## \[Unreleased\]`/,
                 ChangelogRepository.problems_of(PLAIN, EDITED).first)
  end

  def test_finds_a_commit_that_moves_an_entry_into_a_dated_section
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, PLAIN.entry("A start.\n- A pending fix.")).size
  end

  def test_finds_a_commit_that_deletes_the_changelog
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, nil).size
  end
end
