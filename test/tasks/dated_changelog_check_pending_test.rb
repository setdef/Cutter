# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/waiting_edit"

class DatedChangelogCheckPendingTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")

  # The first commit of a repository, which adds its dated section, is a
  # problem of its own, so the tip is a second commit that changes nothing.
  UNCHANGED = [PLAIN, PLAIN].freeze

  def test_finds_an_unstaged_edit_of_a_dated_section
    problems = WaitingEdit.problems(*UNCHANGED) { it.write(EDITED) }

    assert_equal 1, problems.size
    assert_match(/\AThe unstaged edit changes a dated section of CHANGELOG.md\. /, problems.first)
  end

  def test_finds_a_staged_edit_of_a_dated_section_once
    assert_equal(["The staged edit"], edits_found { it.stage(EDITED) })
  end

  def test_finds_a_staged_edit_that_the_file_no_longer_has
    found = edits_found do |copy|
      copy.stage(EDITED)
      copy.write(PLAIN)
    end

    assert_equal ["The staged edit"], found
  end

  def test_finds_an_unstaged_edit_on_top_of_a_staged_entry
    found = edits_found do |copy|
      copy.stage(PLAIN.pending("- A second fix."))
      copy.write(EDITED)
    end

    assert_equal ["The unstaged edit"], found
  end

  def test_finds_nothing_in_an_uncommitted_entry_in_the_unreleased_section
    assert_empty(edits_found { it.write(PLAIN.pending("- A second fix.")) })
  end

  private

  def edits_found(&) = WaitingEdit.problems(*UNCHANGED, &).map { it[/\AThe \w+ edit/] }
end
