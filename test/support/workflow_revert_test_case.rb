# frozen_string_literal: true

require "support/build_cop_test_case"
require "cutter/build_cop/live"
require "cutter/build_cop/turn"
require "cutter/build_cop/workflows"

class WorkflowRevertTestCase < BuildCopTestCase
  def initialize(name)
    super
    # The one commit the failed run tested changes a workflow file.
    hold(files: { BROKE.sha => [".github/workflows/ci.yml"] })
    @last = nil
  end

  private

  attr_reader :last

  def refuse = @clones = FakeClones.new(refusals: [FakeClones::WORKFLOWS])

  def taken
    # What the last step taken did, and its problem, if any.
    @last = Cutter::BuildCop::Turn.new([decision]).taken(live).fetch(-1)
    [last.decision.action, last.problems.first&.to_s]
  end

  def pushes = clones.events.grep(Symbol)

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", nil), :app)
end
