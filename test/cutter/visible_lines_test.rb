# frozen_string_literal: true

require "test_helper"
require "cutter/visible_lines"

class VisibleLinesTest < Minitest::Test
  LINES = ["- Reads CSV.", "<!--", "- A comment.", "-->", "<!-- One line. -->", "```", "- Code.", "```",
           "- Writes CSV."].freeze

  def test_gives_the_place_of_each_line_outside_a_comment_or_a_fence
    assert_equal [0, 8], Cutter::VisibleLines.new(LINES).indices
  end

  def test_yields_the_lines_at_those_places
    assert_equal ["- Reads CSV.", "- Writes CSV."], Cutter::VisibleLines.new(LINES).to_a
  end
end
