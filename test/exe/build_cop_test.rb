# frozen_string_literal: true

require "test_helper"
require "support/build_cop_run"

class BuildCopExecutableTest < Minitest::Test
  REVERTED = "action=revert\ncommit=CULPRIT\nrun=2\n"

  def test_says_it_would_revert_the_commit_and_changes_nothing_without_revert
    assert_equal [0, REVERTED, [], "feat: writes CSV"], BuildCopRun.with(false).result
  end

  def test_pushes_the_revert_and_starts_ci_with_revert
    assert_equal [0, REVERTED, [CannedBuildCop::DISPATCH], "revert: feat: writes CSV"], BuildCopRun.with(true).result
  end

  def test_authorizes_with_the_token_on_standard_input
    assert_equal ["Bearer secret-token"], BuildCopRun.with(true).requests.map { it.headers["authorization"] }.uniq
  end

  def test_never_writes_the_token
    refute_match(/secret-token|from-environment/, BuildCopRun.with(true).output)
  end

  def test_fails_and_asks_nothing_when_no_token_arrives
    assert_equal [1, "action=none\ncommit=\nrun=\n", [], "feat: writes CSV"], BuildCopRun.with(false, "").result
  end

  def test_says_that_the_token_is_missing
    assert_equal "::error::the build cop got no GitHub token on standard input\n", BuildCopRun.with(false, "").out
  end
end
