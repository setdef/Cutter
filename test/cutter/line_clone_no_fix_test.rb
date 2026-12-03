# frozen_string_literal: true

require "test_helper"
require "support/line_clone_test_case"

class LineCloneNoFixTest < LineCloneTestCase
  def test_leaves_out_a_commit_that_adds_a_feature_with_its_fix
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, ROUNDS, RELEASED) }, "feat: export CSV, and round half to even")

    assert_empty clone.fixes(release("1.1.0"))
  end

  def test_leaves_out_fixes_after_the_release
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, RELEASED) }, "feat: export CSV")
    released = release("1.1.0")
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, ROUNDS, RELEASED) }, "fix: round half to even")

    assert_empty clone.fixes(released)
  end
end
