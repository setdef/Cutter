# frozen_string_literal: true

require "test_helper"
require "support/line_carry_test_case"

class LineCloneCarryTest < LineCarryTestCase
  def test_cherry_picks_the_fix_onto_the_line_with_a_line_that_names_it
    fix = push_fix

    assert_equal [nil], picked
    assert_equal "fix: round half to even\n\n(cherry picked from commit #{fix})\n\n", server.message("release/1.0")
  end

  def test_keeps_the_fixs_author_and_commits_as_github_actions
    push_fix

    picked

    assert_equal "Ada <ada@example.com> | #{BOT}", server.people("release/1.0")
  end

  def test_writes_the_fixs_entry_into_the_lines_changelog_and_brings_its_change
    push_fix

    picked

    assert_equal changelog(SUMS, ROUNDS), server.file("CHANGELOG.md", "release/1.0")
    assert_equal "round = :even\n", server.file("lib/total.rb", "release/1.0")
  end
end
