# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubResponseRateLimitTest < ClientTestCase
  TAGS = "GET #{REPO}/tags".freeze

  def test_raises_the_error_for_a_403_that_is_a_rate_limit
    limits = [{ "X-RateLimit-Remaining" => "0" }, { "Retry-After" => "60" }]
    errors = limits.map { |headers| assert_raises(Cutter::GitHub::Error) { limited(headers).rejecting.check } }

    assert_equal [Cutter::GitHub::Error] * 2, errors.map(&:class)
  end

  def test_raises_rejected_for_a_403_that_is_no_rate_limit
    assert_raises(Cutter::GitHub::Rejected) { limited({ "X-RateLimit-Remaining" => "4999" }).rejecting.check }
  end

  private

  def limited(headers)
    stand_in.limit(TAGS, 403, headers)
    connection.request("GET", "#{REPO}/tags")
  end
end
