# frozen_string_literal: true

require "support/canned_trouble"
require "support/loopback"
require "support/release_run"

# The runs of exe/release for v0.4.0 that fail because GitHub does: each
# happens once for all the tests that read it.
module FailedReleaseRun
  # Returns the run while GitHub answers 500, with a body that holds the
  # token, when the run asks for its jobs.
  def self.answered = @answered ||= ReleaseRun.against("secret-token", CannedTrouble, &:failing_release)

  # Returns the run while nothing listens at GitHub's address.
  def self.unreachable = @unreachable ||= unreachable_run

  def self.unreachable_run
    port = Loopback.tcp_server { |closed| closed }
    out, err, status = ReleaseRun.execute("http://127.0.0.1:#{port}", "secret-token")
    ReleaseRun.new(status.exitstatus, out, err, [])
  end
end
