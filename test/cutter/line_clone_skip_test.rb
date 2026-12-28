# frozen_string_literal: true

require "test_helper"
require "support/line_carry_test_case"

class LineCloneSkipTest < LineCarryTestCase
  def test_skips_a_fix_whose_cherry_pick_conflicts_and_carries_the_next
    server.push_onto("release/1.0", { "lib/total.rb" => "round = :down\n" }, "fix: round down")
    push_fix
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, "#{ROUNDS}- `invoice due` counts weekends.\n", RELEASED),
                 "lib/due.rb" => "weekends = true\n" }, "fix: count weekends")

    assert_equal ["its cherry-pick conflicts in lib/total.rb", nil], picked
  end

  def test_skips_a_fix_whose_change_the_line_has
    server.push_onto("release/1.0", { "lib/total.rb" => "round = :even\n" }, "fix: round half to even")
    push_fix

    assert_equal ["release/1.0 has its change already"], picked.map(&:to_s)
  end

  def test_stops_on_a_cherry_pick_that_fails_with_no_conflict
    line = clone
    line.fixes(release("1.1.0"))

    assert_raises(Cutter::GitFailure) { line.carry(Cutter::Fix.new("f" * 40, Cutter::Changes.new([]))) }
  end
end
