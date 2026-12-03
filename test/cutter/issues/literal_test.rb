# frozen_string_literal: true

require "test_helper"
require "cutter/issues/literal"

class IssuesLiteralTest < Minitest::Test
  def test_puts_a_name_in_code
    assert_equal "` @acme/invoice#12 `", Cutter::Issues::Literal.new("@acme/invoice#12").span
  end

  def test_fences_a_name_with_backticks_in_more_backticks_than_it_holds_in_a_row
    assert_equal "``` a``b` ```", Cutter::Issues::Literal.new("a``b`").span
  end

  def test_puts_lines_in_a_block_of_code
    assert_equal "```text\n@acme\nsee #12\n```", Cutter::Issues::Literal.new("@acme\nsee #12").block
  end

  def test_fences_lines_that_hold_a_fence_in_a_longer_one
    assert_equal "````text\n```\n````", Cutter::Issues::Literal.new("```").block
  end
end
