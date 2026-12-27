# frozen_string_literal: true

require "test_helper"
require "cutter/github/allowance"

class GitHubAllowanceSaidTest < Minitest::Test
  def test_says_what_is_left_and_until_when
    assert_equal "41 more requests until 08:00 UTC", Cutter::GitHub::Allowance.new(41, 1_800_000_000).to_s
  end

  def test_says_what_is_left_when_github_gives_no_time
    assert_equal "41 more requests", Cutter::GitHub::Allowance.new(41).to_s
  end
end
