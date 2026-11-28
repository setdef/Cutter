# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubClientUnansweredTest < ClientTestCase
  PUBLISH = "PATCH #{REPO}/releases/5".freeze

  # A client that waits only a tenth of a second for an answer.
  def initialize(name)
    super
    connection = Cutter::GitHub::Connection.new(stand_in.url, "secret-token", log,
                                                timeouts: { open_timeout: 1, read_timeout: 0.1, write_timeout: 1 })
    @client = Cutter::GitHub::Client.new(connection, "acme/invoice", "7")
  end

  def test_deletes_nothing_when_publishing_it_gets_no_answer
    unanswered

    refute_includes stand_in.requests.map(&:line), "DELETE #{REPO}/releases/5"
  end

  def test_says_the_release_may_be_published_when_publishing_it_gets_no_answer
    assert_equal "PATCH #{REPO}/releases/5 failed with Net::ReadTimeout; the release v0.4.0 may be published",
                 unanswered.message
  end

  private

  # Publishes v0.4.0 while GitHub is slower to answer the publishing than
  # the client waits, and returns the error it raises.
  def unanswered
    assert_raises(Cutter::GitHub::Error) { publish("invoice.gem", "gem") { stand_in.stall(PUBLISH, 0.5) } }
  end
end
