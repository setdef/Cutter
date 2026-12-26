# frozen_string_literal: true

require_relative "branch"
require_relative "clear"
require_relative "pushed"

module Cutter
  module BuildCop
    class PerPushBranch < Branch
      # What the summary calls a run of the per-push workflow.
      LABEL = "per-push run"
      QUIET = Quiet::PerPush
      UNTESTED = Untested::PerPush

      def judge(failure)
        run = failure.run
        # The run of the commit before, as each push has a run of its own.
        parent = older(run).find { it.commit != run.commit }
        return alone(failure, "no per-push run came before it on #{shown}") unless parent

        Pushed.new(failure, parent, self).decision
      end

      def several(failure, suspects) = alone(failure, "it tested #{suspects.size} commits, pushed together")

      def alone(failure, why)
        Clear.new(name, "#{failure.run} failed, and #{why}, so the build cop can't judge its commit alone, and " \
                        "leaves it to the CI workflow's runs.")
      end
    end
  end
end
