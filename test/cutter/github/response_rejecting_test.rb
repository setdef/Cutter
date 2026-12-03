# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubResponseRejectingTest < ClientTestCase
  TAGS = "GET #{REPO}/tags".freeze

  def test_raises_rejected_with_the_message_and_status_for_a_4xx_status
    error = assert_raises(Cutter::GitHub::Rejected) { answered(404).rejecting.check }

    assert_equal ["GitHub answered 404 to #{TAGS}", 404], [error.message, error.status]
  end

  def test_raises_rejected_from_json_too
    assert_equal 422, assert_raises(Cutter::GitHub::Rejected) { answered(422).rejecting.json }.status
  end

  def test_raises_the_error_for_a_4xx_status_when_not_asked
    assert_instance_of Cutter::GitHub::Error, assert_raises(Cutter::GitHub::Error) { answered(404).check }
  end

  def test_raises_the_error_for_a_5xx_status_and_for_the_statuses_that_ask_for_another_try
    errors = [502, 408, 429].map { |status| assert_raises(Cutter::GitHub::Error) { answered(status).rejecting.check } }

    assert_equal [Cutter::GitHub::Error] * 3, errors.map(&:class)
  end

  private

  def answered(status)
    stand_in.on(TAGS, { message: "Refused" }, status)
    connection.request("GET", "#{REPO}/tags")
  end
end
