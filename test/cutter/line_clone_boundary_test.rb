# frozen_string_literal: true

require "test_helper"
require "support/line_carry_test_case"

class LineCloneBoundaryTest < LineCarryTestCase
  def test_carries_a_fix_made_right_after_the_commit_the_line_began_at
    server.cut("release/1.0", tip)
    push_fix

    assert_equal [nil], picked
    assert_equal "round = :even\n", server.file("lib/total.rb", "release/1.0")
  end
end
