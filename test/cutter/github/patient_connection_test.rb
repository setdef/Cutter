# frozen_string_literal: true

require "test_helper"
require "support/limited_test_case"

class GitHubPatientConnectionTest < LimitedTestCase
  def test_waits_as_long_as_github_asks_and_repeats_the_request
    refuse({ "Retry-After" => "7" })

    assert_equal [{ "id" => 5 }, [7], [LINE] * 2], [asked.json, waited, stand_in.requests.map(&:line)]
  end

  def test_waits_for_the_allowance_to_come_back
    refuse({ "X-RateLimit-Remaining" => "0", "X-RateLimit-Reset" => (NOW.to_i + 90).to_s })

    assert_equal [{ "id" => 5 }, [91]], [asked.json, waited]
  end

  def test_waits_longer_each_time_when_github_gives_no_time
    refuse({}, message: "You have exceeded a secondary rate limit", times: 2)

    assert_equal [{ "id" => 5 }, [60, 120]], [asked.json, waited]
  end

  def test_says_that_it_waits
    refuse({ "Retry-After" => "7" })
    asked

    assert_includes log.string, "Cutter: GitHub refused that request for a rate limit, so Cutter waits 7 seconds " \
                                "and repeats it\n"
  end
end
