# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientUnansweredTest < ClientTestCase
  PUBLISH = "PATCH #{REPO}/releases/5".freeze

  def initialize(name)
    super
    @connection = Cutter::GitHub::Connection.new(stand_in.url, "secret-token", log,
                                                 timeouts: { open_timeout: 1, read_timeout: 0.1, write_timeout: 1 })
  end

  def test_deletes_nothing_when_publishing_it_gets_no_answer
    unanswered

    refute_includes stand_in.requests.map(&:line), "DELETE #{REPO}/releases/5"
  end

  def test_says_the_release_may_be_published_when_publishing_it_gets_no_answer
    assert_equal "PATCH #{REPO}/releases/5 failed with Net::ReadTimeout; the release v0.4.0 may be published",
                 unanswered.message
  end

  def test_carries_no_status_when_publishing_it_gets_no_answer
    assert_nil unanswered.status
  end

  private

  def unanswered
    assert_raises(Cutter::GitHub::Error) { publish("invoice.gem", "gem") { stand_in.stall(PUBLISH, 0.5) } }
  end
end
