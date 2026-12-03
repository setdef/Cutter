# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubResponseRateLimitTest < ClientTestCase
  TAGS = "GET #{REPO}/tags".freeze
  LIMITS = [{ "X-RateLimit-Remaining" => "0" }, { "Retry-After" => "60" }].freeze

  def test_raises_the_limited_error_for_a_403_that_is_a_rate_limit
    errors = LIMITS.map { |headers| assert_raises(Cutter::GitHub::Error) { limited(headers).rejecting.check } }

    assert_equal [Cutter::GitHub::Limited] * 2, errors.map(&:class)
  end

  def test_raises_the_limited_error_when_the_request_didnt_ask_for_rejected
    errors = LIMITS.map { |headers| assert_raises(Cutter::GitHub::Error) { limited(headers).check } }

    assert_equal([[Cutter::GitHub::Limited, 403, false]] * 2, errors.map { [it.class, it.status, it.repeats?] })
  end

  def test_raises_rejected_for_a_403_that_is_no_rate_limit
    assert_raises(Cutter::GitHub::Rejected) { limited({ "X-RateLimit-Remaining" => "4999" }).rejecting.check }
  end

  def test_raises_an_error_that_repeats_for_a_403_that_is_no_rate_limit_when_the_request_didnt_ask_for_rejected
    error = assert_raises(Cutter::GitHub::Error) { limited({ "X-RateLimit-Remaining" => "4999" }).check }

    assert_equal [Cutter::GitHub::Error, true], [error.class, error.repeats?]
  end

  private

  def limited(headers)
    stand_in.limit(TAGS, 403, headers)
    connection.request("GET", "#{REPO}/tags")
  end
end
