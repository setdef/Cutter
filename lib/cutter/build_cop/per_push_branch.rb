# frozen_string_literal: true

require_relative "branch"
require_relative "clear"
require_relative "pushed"
require_relative "verbatim"

module Cutter
  module BuildCop
    class PerPushBranch < Branch
      # What the summary calls a run of the per-push workflow.
      LABEL = "per-push run"
      QUIET = Quiet::PerPush
      UNTESTED = Untested::PerPush

      def judge(failure)
        pushed = pushed(failure)
        pushed ? pushed.decision : alone(failure, "no per-push run came before it on #{Verbatim.new(name)}")
      end

      def paired(failure, rerun) = pushed(failure)&.beside(rerun) || rerun

      def several(failure, suspects) = alone(failure, "it tested #{suspects.size} commits, pushed together")

      def alone(failure, why)
        Clear.new(name, "#{failure.run} failed, and #{why}, so the build cop can't judge its commit alone, and " \
                        "leaves it to the CI workflow's runs.")
      end

      private

      def pushed(failure) = runs.parent_of(failure.run)&.then { Pushed.new(failure, it, self) }
    end
  end
end
