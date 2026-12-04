# frozen_string_literal: true

require "test_helper"
require "support/canned_release"
require "support/failed_release_run"

class ReleaseGitHubErrorTest < Minitest::Test
  def test_fails_when_github_answers_with_a_status_it_didnt_expect
    assert_equal 1, FailedReleaseRun.answered.status
  end

  def test_says_the_request_and_the_status_as_one_error_annotation
    assert_equal "::error::GitHub answered 500 to #{CannedRelease::JOBS}; " \
                 "run the release job again\n", LogLines.annotations(FailedReleaseRun.answered.out)
  end

  def test_writes_no_stack_trace_and_never_the_token_or_the_body
    written = FailedReleaseRun.answered.output.lines.reject { it.start_with?("Cutter: ") }.join

    refute_match(/secret-token|\.rb:\d+/, written)
  end

  def test_fails_when_nothing_listens_at_githubs_address
    assert_equal 1, FailedReleaseRun.unreachable.status
  end

  def test_says_the_request_and_the_errors_class_when_nothing_listens
    request = "GET #{CannedRelease::REPO}/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}"

    assert_equal "::error::#{request} failed with Errno::ECONNREFUSED; run the release job again\n",
                 LogLines.annotations(FailedReleaseRun.unreachable.out)
  end
end
