# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/waiting_edit"

class DatedChangelogCheckPendingFileTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")
  UNCHANGED = [PLAIN, PLAIN].freeze

  def test_finds_a_changelog_that_is_deleted_and_not_staged
    assert_equal(["The unstaged edit"], edits_found(&:delete))
  end

  def test_finds_a_staged_deletion_of_the_changelog
    assert_equal(["The staged edit"], edits_found(&:stage_deletion))
  end

  def test_says_why_it_cannot_tell_the_dated_sections_of_an_uncommitted_changelog
    problems = WaitingEdit.problems(*UNCHANGED) { it.write("## [0.1.0] - 2026-01-01\n") }

    assert_match(/\AThe unstaged edit: CHANGELOG.md has no ## \[Unreleased\] heading/, problems.first)
  end

  def test_judges_the_file_alone_while_the_index_holds_a_conflict
    found = edits_found do |copy|
      copy.unmerge
      copy.write(EDITED)
    end

    assert_equal ["The unstaged edit"], found
  end

  private

  def edits_found(&) = WaitingEdit.problems(*UNCHANGED, &).map { it[/\AThe \w+ edit/] }
end
