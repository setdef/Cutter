# frozen_string_literal: true

require "cutter/build_cop/attempt"

module CanceledReruns
  # The attempts of the run `run` before its latest, the one numbered `last`:
  # the second failed, and GitHub canceled each after it.
  def self.of(run, last)
    (2...last).to_h { [[run, it], Cutter::BuildCop::Attempt.new(it, it == 2 ? "failure" : "cancelled")] }
  end
end
