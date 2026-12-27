# frozen_string_literal: true

require "test_helper"
require "support/limited_test_case"

class GitHubPatientConnectionStopTest < LimitedTestCase
  def test_gives_up_on_a_limit_that_lasts_longer_than_the_job
    refuse({ "X-RateLimit-Remaining" => "0", "X-RateLimit-Reset" => (NOW.to_i + 1800).to_s })

    assert_raises(Cutter::GitHub::Limited) { asked.json }
    assert_empty waited
  end

  def test_waits_no_longer_than_its_limit_in_all
    refuse({ "Retry-After" => "200" }, times: 9)

    assert_raises(Cutter::GitHub::Limited) { asked.json }
    assert_equal [200], waited
  end

  def test_repeats_no_request_that_github_refused_for_another_cause
    refuse({}, message: "Resource not accessible by integration")

    assert_raises(Cutter::GitHub::Error) { asked.json }
    assert_empty waited
  end
end
