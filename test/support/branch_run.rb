# frozen_string_literal: true

require "support/canned_release"
require "support/github_stand_in"
require "support/release_run"

module BranchRun
  # The variables of a push to trunk, in place of those of a push of a tag.
  TRUNK = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze

  # A run gives the same result each time, so each kind of run happens once
  # for all the tests that read it.
  RUNS = Hash.new { |runs, variables| runs[variables] = run(variables) }

  def self.of(variables) = RUNS[variables]

  def self.run(variables) = GitHubStandIn.open { |stand_in| answered(stand_in, variables) }

  def self.answered(stand_in, variables)
    CannedRelease.new(stand_in).history
    out, err, status = ReleaseRun.execute(stand_in.url, "secret-token", variables)
    ReleaseRun.new(status.exitstatus, out, err, stand_in.requests)
  end
end
