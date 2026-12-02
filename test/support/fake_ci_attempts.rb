# frozen_string_literal: true

require "support/fake_ci"

class FakeCIAttempts < FakeCI
  # FakeCI that also holds the attempts of runs, by the run's ID and the
  # attempt's number, and records each question about one.

  def initialize(attempts: {}, **held)
    super(**held)
    @attempts = attempts
  end

  def attempt(run, number)
    requests << :attempt
    @attempts.fetch([run, number])
  end
end
