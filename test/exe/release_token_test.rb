# frozen_string_literal: true

require "test_helper"
require "support/release_run"

class ReleaseTokenTest < Minitest::Test
  MISSING = "the release step got no GitHub token on standard input; run the release job again"

  def test_authorizes_with_the_token_on_standard_input
    assert_equal ["Bearer secret-token"], ReleaseRun.of("tag").requests.map { it.headers["authorization"] }.uniq
  end

  def test_never_writes_the_token_it_finds_in_the_environment
    refute_includes ReleaseRun.of("tag").output, "from-environment"
  end

  def test_fails_when_no_token_arrives
    assert_equal 1, ReleaseRun.of("tag", "").status
  end

  def test_says_that_the_token_is_missing
    assert_equal "::error::#{MISSING}\n", LogLines.annotations(ReleaseRun.of("tag", "").out)
  end

  def test_asks_github_nothing
    assert_empty ReleaseRun.of("tag", "").requests
  end
end
