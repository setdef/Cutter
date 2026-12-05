# frozen_string_literal: true

require "test_helper"
require "cutter/branch_commit"
require "support/raised_pins_test_case"

class RaisedPinsPushTest < RaisedPinsTestCase
  BOT = "<github-actions[bot]> <41898282+github-actions[bot]@users.noreply.github.com>"

  def test_pushes_the_raised_pins_in_a_commit_of_the_bot
    result = pinned(pin).tried

    assert_equal [Cutter::BranchCommit::PUSHED, raised, ["docs: raise the pins to v0.3.0 #{BOT}"]],
                 [result, trunk.file("README.md"), trunk.log.first(1)]
  end

  def test_pushes_nothing_when_no_pin_is_lower_than_the_release
    assert_equal RaisedPins::UNCHANGED, pinned(raised).tried
    refute_includes trunk.log.join, "github-actions"
  end
end
