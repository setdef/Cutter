# frozen_string_literal: true

require "test_helper"
require "support/backports_test_case"

class TaggedLineTest < BackportsTestCase
  TIP = "f" * 40

  def test_is_the_line_at_its_branchs_tip_when_the_branch_exists
    line = patched.line({ "release/2.2" => TIP }, [:fixed])

    assert_equal [TIP, "refs/heads/release/2.2"], [line.tip, line.ref]
  end

  def test_is_the_line_at_its_newest_tag_when_its_branch_is_missing
    line = patched.line({}, [:fixed])

    assert_equal [TAGS.fetch("v2.2.1"), "refs/tags/v2.2.1"], [line.tip, line.ref]
  end

  private

  def patched = lines.find { it.branch == "release/2.2" } || flunk
end
