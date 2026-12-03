# frozen_string_literal: true

require "test_helper"
require "cutter/fetch_answer"
require "cutter/git"

class FetchAnswerGuardingTest < Minitest::Test
  URL = "https://github.com/acme/invoice.git/"
  FORBIDDEN = "fatal: unable to access '#{URL}': The requested URL returned error: 403\n".freeze
  OFFLINE = "fatal: unable to access '#{URL}': Could not resolve host\n".freeze

  def test_raises_a_denied_fetch_when_the_fetch_failed_for_want_of_access
    failure = Cutter::GitFailure.new("git fetch failed", stderr: FORBIDDEN)

    error = assert_raises(Cutter::FetchDenied) { Cutter::FetchAnswer.guarding("trunk") { raise failure } }

    assert_equal "GitHub answered 403 to the fetch of trunk", error.message
  end

  def test_lets_any_other_failure_of_git_pass
    failure = Cutter::GitFailure.new("git fetch failed", stderr: OFFLINE)

    assert_same failure, assert_raises(Cutter::GitFailure) { Cutter::FetchAnswer.guarding("trunk") { raise failure } }
  end

  def test_gives_what_the_fetch_gives
    assert_equal :fetched, Cutter::FetchAnswer.guarding("trunk") { :fetched }
  end
end
