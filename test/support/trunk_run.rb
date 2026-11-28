# frozen_string_literal: true

require "support/canned_release"
require "support/github_stand_in"
require "support/release_run"

# The run of exe/release for a push to trunk, at the commit v0.4.0 points at:
# it happens once for all the tests that read it.
module TrunkRun
  # The variables of a push to trunk, in place of those of a push of a tag.
  VARIABLES = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze

  def self.run = @run ||= GitHubStandIn.open { |stand_in| answered(stand_in) }

  def self.answered(stand_in)
    CannedRelease.new(stand_in).history
    out, err, status = ReleaseRun.execute(stand_in.url, "secret-token", VARIABLES)
    ReleaseRun.new(status.exitstatus, out, err, stand_in.requests)
  end
end
