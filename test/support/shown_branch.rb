# frozen_string_literal: true

require "cutter/build_cop/branch"
require "support/fake_ci_attempts"

module ShownBranch
  # A branch whose name holds Markdown, as a caller's may, and the name as
  # the summary has to show it. A test case that includes it decides for that
  # branch, whose commits are the case's trunk.
  NAME = "release/_x_<b>"
  SHOWN = "release/\\_x\\_\\<b\\>"

  class OnBranch < FakeCIAttempts
    # The branch's CI as FakeCIAttempts has it, with the commits of NAME.

    private

    def tips = { NAME => held.trunk.last.sha }
  end

  private

  def github = @github ||= OnBranch.new(**@held, jobs:, runs: { NAME => @held.fetch(:runs) })

  def decision
    @decision ||= Cutter::BuildCop::Branch.new(NAME, @held.fetch(:runs), trials, BuildCopClock::WAIT)
                                          .decision(github, clones)
  end
end
