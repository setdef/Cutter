# frozen_string_literal: true

require "support/canned_trouble"
require "support/loopback"
require "support/release_run"

module FailedReleaseRun
  def self.answered = @answered ||= ReleaseRun.against("secret-token", CannedTrouble, &:failing_release)

  def self.unreachable = @unreachable ||= unreachable_run

  def self.unreachable_run
    port = Loopback.tcp_server { |closed| closed }
    out, err, status = ReleaseRun.execute("http://127.0.0.1:#{port}", "secret-token")
    ReleaseRun.new(status.exitstatus, out, err, [])
  end
end
