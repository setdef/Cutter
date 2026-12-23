# frozen_string_literal: true

require_relative "branch"
require_relative "guard"
require_relative "per_push_branch"
require_relative "runner_wait"

module Cutter
  module BuildCop
    class Guards
      def initialize(guarded, now)
        @guarded = guarded
        @wait = RunnerWait.new(now)
      end

      def of(batches, pushes, trials)
        branch = ->(kind, runs, name) { runs[name]&.then { kind.new(name, it, trials, @wait) } }
        kept(batches.keys | pushes.keys).map do |name|
          Guard.new(branch.call(PerPushBranch, pushes, name), branch.call(Branch, batches, name))
        end
      end

      private

      def kept(names) = names.select { @guarded.include?(it) }.sort
    end
  end
end
