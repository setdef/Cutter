# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandWaitsTest < PrepareTestCase
  PREPARED = "3e1d2c4".ljust(40, "0").freeze
  UNDONE = "5a6b7c8".ljust(40, "0").freeze

  def test_makes_the_version_again_once_somebody_pushed_before_or_after_it_was_taken_back
    # Either way, trunk isn't as it was when the version was tried.
    assert_equal(%w[0.4.0 0.4.0], [TIP, UNDONE].map { version_once(it) })
  end

  def test_waits_for_a_version_however_many_commits_came_since
    later = Array.new(150) { format("%040x", it) }
    held(trunk: [RELEASED, PREPARED, *later, TIP], messages: { PREPARED => "chore: release v0.4.0" })
    prepare

    assert_left_alone("v0.4.0 isn't out yet")
  end

  def test_waits_for_an_earlier_version_that_is_neither_tagged_nor_taken_back
    held(trunk: [RELEASED, PREPARED, TIP], messages: { PREPARED => "chore: release v0.4.0" })
    prepare

    assert_left_alone("v0.4.0 isn't out yet")
  end

  private

  def version_once(revert)
    held(trunk: [RELEASED, PREPARED, UNDONE, TIP],
         messages: { PREPARED => "chore: release v0.4.0", revert => "revert: x\n\nThis reverts commit #{PREPARED}." })
    prepare
    outputs.fetch("version")
  end
end
