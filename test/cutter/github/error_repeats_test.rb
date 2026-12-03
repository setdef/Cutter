# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"

class GitHubErrorRepeatsTest < Minitest::Test
  def test_repeats_for_a_status_of_4xx_that_asks_for_no_other_try
    assert_equal([true, true], [403, 422].map { Cutter::GitHub::Error.new("x", status: it).repeats? })
  end

  def test_doesnt_repeat_for_408_429_a_5xx_or_no_answer
    assert_equal([false] * 4, [408, 429, 502, nil].map { Cutter::GitHub::Error.new("x", status: it).repeats? })
  end
end
