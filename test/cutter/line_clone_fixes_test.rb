# frozen_string_literal: true

require "test_helper"
require "support/line_clone_test_case"

class LineCloneFixesTest < LineCloneTestCase
  def test_lists_the_fixes_trunk_has_released_since_the_line_began_oldest_first
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, RELEASED) }, "feat: export CSV")
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, ROUNDS, RELEASED), "lib/total.rb" => "round = :even\n" },
               "fix: round half to even")
    rounds = tip
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, "#{ROUNDS}- `invoice due` counts weekends.\n", RELEASED) },
               "fix: count weekends")

    assert_equal [[rounds, ["`invoice total` rounds half to even."]], [tip, ["`invoice due` counts weekends."]]],
                 listed(release("1.1.0"))
  end

  def test_lists_a_fix_right_after_the_commit_the_line_began_at
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, RELEASED) }, "feat: export CSV")
    server.cut("release/1.0", tip)
    server.push_onto("release/1.0", { "README.md" => "# Invoice\n" }, "docs: describe the gem")
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, ROUNDS, RELEASED) }, "fix: round half to even")

    assert_equal [[tip, ["`invoice total` rounds half to even."]]], listed(release("1.1.0"))
  end

  private

  def listed(released) = clone.fixes(released).map { [it.sha, it.changes.map(&:text)] }
end
