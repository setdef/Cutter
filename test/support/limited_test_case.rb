# frozen_string_literal: true

require "cutter/github/waits"
require "support/client_test_case"

class LimitedTestCase < ClientTestCase
  # Requests to a GitHub that refuses some for a rate limit. No test waits:
  # each wait is noted, and then GitHub takes the request.
  LINE = "POST #{REPO}/releases".freeze
  NOW = Time.at(1_800_000_000).utc.freeze
  Clock = Data.define(:now)

  def initialize(name)
    super
    @waited = []
    @passes = 1
  end

  private

  attr_reader :waited

  def refuse(headers, message: "API rate limit exceeded", times: 1)
    @passes = times
    stand_in.give(LINE, GitHubStandIn::Answer.new(403, JSON.generate(message:), headers))
  end

  def waits = Cutter::GitHub::Waits.new(clock: Clock.new(NOW), wait: method(:spend))

  def spend(seconds)
    @waited << seconds
    stand_in.on(LINE, { id: 5 }, 201) if @waited.size == @passes
  end

  def asked = connection.patient(waits).request("POST", "#{REPO}/releases", body: { draft: true })
end
