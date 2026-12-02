# frozen_string_literal: true

require "test_helper"
require "support/build_cop_watch_run"

class BuildCopWatchExecutableTest < Minitest::Test
  LOOK = "GET #{CannedRelease::REPO}/actions/runs/7".freeze

  def test_starts_the_build_cop_again_once_a_started_run_ends
    assert_equal [0, [LOOK, BuildCopWatchRun::DISPATCH], { "ref" => "trunk" }],
                 BuildCopWatchRun.with("secret-token").started_again
  end

  def test_authorizes_with_the_token_on_standard_input
    assert_equal ["Bearer secret-token"], BuildCopWatchRun.with("secret-token").authorizations
  end

  def test_fails_and_asks_nothing_when_no_token_arrives
    assert_equal [1, "::error::the build cop's watch got no GitHub token on standard input\n", []],
                 BuildCopWatchRun.with("").refused
  end
end
