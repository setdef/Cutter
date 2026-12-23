# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/waiting_edit"

class DatedChangelogCheckPendingRevertTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")
  LATER = EDITED.pending("- Another.")

  def test_finds_nothing_in_an_uncommitted_revert_of_a_commit_that_edited_a_dated_section
    assert_empty(WaitingEdit.problems(PLAIN, EDITED, LATER, trunk: 2) { it.revert("HEAD~1") })
  end

  def test_finds_an_uncommitted_revert_that_changes_the_dated_sections_further
    problems = WaitingEdit.problems(PLAIN, EDITED, LATER, trunk: 2) do |copy|
      copy.revert("HEAD~1")
      copy.write(LATER.entry("Another."))
    end

    assert_equal 1, problems.size
    assert_match(/\AThe unstaged edit changes /, problems.first)
  end
end
