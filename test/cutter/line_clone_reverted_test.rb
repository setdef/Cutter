# frozen_string_literal: true

require "test_helper"
require "support/line_clone_test_case"

class LineCloneRevertedTest < LineCloneTestCase
  DUE = "### Fixed\n\n- `invoice due` counts weekends.\n"

  def test_leaves_out_a_fix_that_trunk_reverted_after_it
    revert_fix(1)
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, DUE, RELEASED) }, "fix: count weekends")

    assert_equal [[tip, ["`invoice due` counts weekends."]]], listed(release("1.1.0"))
  end

  def test_lists_a_fix_that_trunk_reverted_and_then_applied_again
    revert_fix(2)

    assert_equal [[tip, ["`invoice total` rounds half to even."]]], listed(release("1.1.0"))
  end

  private

  def revert_fix(times)
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, RELEASED) }, "feat: export CSV")
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, ROUNDS, RELEASED) }, "fix: round half to even")
    times.times { trunk.revert(tip) }
  end

  def listed(released) = clone.fixes(released).map { [it.sha, it.changes.map(&:text)] }
end
