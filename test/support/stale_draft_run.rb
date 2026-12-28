# frozen_string_literal: true

require "support/canned_trouble"
require "support/release_run"

module StaleDraftRun
  def self.run = @run ||= ReleaseRun.against("secret-token", CannedTrouble) { |canned| canned.release_over_draft(7) }
end
