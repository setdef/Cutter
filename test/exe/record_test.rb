# frozen_string_literal: true

require "test_helper"
require "support/record_run"

class RecordExeTest < Minitest::Test
  def test_passes
    assert_equal 0, RecordRun.with("secret-token").status
  end

  def test_pushes_the_record_commit_to_trunk
    assert_match(/\Achore: record v0\.4\.0 in the changelog </, RecordRun.with("secret-token").log.first)
  end

  def test_writes_the_dated_section_in_trunks_changelog
    assert_match(/\A## \[Unreleased\]\n\n## \[0\.4\.0\] - \d{4}-\d\d-\d\d\n/, RecordRun.with("secret-token").changelog)
  end

  def test_starts_ci_with_the_token_on_standard_input
    assert_equal ["Bearer secret-token"], RecordRun.with("secret-token").authorizations
  end

  def test_never_writes_the_token_it_finds_in_the_environment
    refute_includes RecordRun.with("secret-token").output, "from-environment"
  end

  def test_succeeds_when_no_token_arrives
    assert_equal 0, RecordRun.with("").status
  end

  def test_warns_when_no_token_arrives
    assert_equal "::warning::the record step got no GitHub token on standard input\n", RecordRun.with("").out
  end

  def test_pushes_nothing_when_no_token_arrives
    assert_equal 1, RecordRun.with("").log.size
  end

  def test_asks_github_nothing_when_no_token_arrives
    assert_empty RecordRun.with("").requests
  end
end
