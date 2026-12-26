# frozen_string_literal: true

require "support/fake_ci_attempts"

class TrialStarts
  # What the build cop asks GitHub for to try each commit of `branches`, which
  # gives each commit's `bisect/` branch.

  def initialize(branches)
    @starts = branches.to_h do |commit, branch|
      [commit, [FakeCI::Created.new(branch, commit.sha), FakeCI::Started.new("ci.yml", branch)]]
    end
  end

  def of(commit) = @starts.fetch(commit)
end
