# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubResponseRateLimitStatusTest < ClientTestCase
  HEADERS = { "X-RateLimit-Remaining" => "0" }.freeze

  def test_raises_the_limited_error_for_a_429_that_is_a_rate_limit
    assert_equal [Cutter::GitHub::Limited], raised(429)
  end

  def test_raises_no_limited_error_for_a_status_that_is_neither_403_nor_429_whatever_the_headers
    # GitHub's docs give a rate limit as a 403 or a 429, and the last request that a quota allows has no
    # requests remaining and may be refused for its own sake.
    assert_equal [Cutter::GitHub::Error] * 3, raised(404, 422, 503)
  end

  def test_raises_the_limited_error_for_a_403_that_says_so_in_its_body_alone
    body = JSON.generate(message: "You have exceeded a secondary rate limit. Please wait a few minutes.")
    stand_in.give("GET #{REPO}/tags", GitHubStandIn::Answer.new(403, body, {}))

    assert_raises(Cutter::GitHub::Limited) { connection.request("GET", "#{REPO}/tags").rejecting.check }
  end

  private

  def raised(*statuses) = statuses.map { answered(it).class }

  def answered(status)
    stand_in.limit("GET #{REPO}/tags", status, HEADERS)
    assert_raises(Cutter::GitHub::Error) { connection.request("GET", "#{REPO}/tags").check }
  end
end
