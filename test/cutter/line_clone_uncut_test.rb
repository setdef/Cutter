# frozen_string_literal: true

require "test_helper"
require "cutter/tag"
require "cutter/tagged"
require "cutter/uncut_line"
require "support/line_carry_test_case"

class LineCloneUncutTest < LineCarryTestCase
  def setup
    super
    # The line's branch was never cut, so its newest tag is all it has.
    server.delete("release/1.0")
  end

  def test_lists_the_fixes_released_since_the_lines_newest_tag
    fix = push_fix

    assert_equal [fix], uncut.fixes(release("1.1.0")).map(&:sha)
  end

  def test_cuts_the_branch_from_the_tag_with_the_fixes_it_carried
    fix = push_fix

    picked

    assert_equal ["fix: round half to even", "feat: sum the lines"], server.subjects("release/1.0")
    assert_equal "fix: round half to even\n\n(cherry picked from commit #{fix})\n\n", server.message("release/1.0")
  end

  private

  def uncut
    tagged = Cutter::Tagged.new(Cutter::Tag.new("v1.0.0"), trunk.shas.last)
    clones.of(Cutter::UncutLine.new("release/1.0", tagged, Cutter::Version::STABLE), "CHANGELOG.md")
  end

  def picked
    line = uncut
    line.fixes(release("1.1.0")).map { line.carry(it) }.tap { line.push }
  end
end
