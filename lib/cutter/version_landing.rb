# frozen_string_literal: true

require_relative "branch_commit"
require_relative "hold"
require_relative "push_answer"
require_relative "version_change"
require_relative "version_start"

module Cutter
  class VersionLanding
    # What happens after a stop that a later run may not meet again.
    LATER = "a later run writes them"

    def initialize(github, said)
      @said = said
      @start = VersionStart.new(github, said)
    end

    def hold(result, checkout, token)
      tip = checkout.tip
      return landed(tip, token) if result == BranchCommit::PUSHED
      return changed if result == VersionChange::UNCHANGED
      # A tip that a run already tests gets what any later change gets.
      return @start.on_untested(tip) || changed if result == VersionChange::STATED

      token.problem || left(result) || @said.stopped(result.to_s)
    end

    private

    def changed
      @said.left("a later commit on #{@said.branch} changed them", :notice, "that commit's run decides")
    end

    def left(result)
      why, level, next_step = reasons[result]
      @said.left(why, level, next_step) if why && level && next_step
    end

    def reasons
      { PushAnswer::RACED => ["#{@said.branch} moved under every try to write them", :notice, LATER],
        PushAnswer::FAILED => ["git push failed", :warning, LATER] }
    end

    def landed(commit, token)
      # GitHub starts the workflows that run on a push for a push made with
      # the App's token, and none for one made with the run's.
      return @start.on_pushed(commit) unless token.app?

      Hold.notice("#{@said.wrote(commit[0, 7].to_s)}, where the push starts your workflows")
    end
  end
end
