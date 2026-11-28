# frozen_string_literal: true

require "support/canned_trouble"
require "support/release_run"

# The run of exe/release for v0.4.0 while an earlier run's draft release,
# number 7, is on GitHub. It happens once for all the tests that read it.
module StaleDraftRun
  def self.run = @run ||= ReleaseRun.against("secret-token", CannedTrouble) { |canned| canned.release_over_draft(7) }
end
