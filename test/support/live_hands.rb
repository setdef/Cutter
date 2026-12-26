# frozen_string_literal: true

require "cutter/build_cop/live"
require "cutter/build_cop/workflows"

module LiveHands
  # Takes a test case's decision, as with `revert: true`.

  private

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", nil), :app)

  def taken
    # Returns what the step changed on GitHub.
    decision.take(live)
    github.changes
  end
end
