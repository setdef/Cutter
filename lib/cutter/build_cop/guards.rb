# frozen_string_literal: true

require_relative "branch"
require_relative "guard"
require_relative "per_push_branch"

module Cutter
  module BuildCop
    class Guards
      def initialize(guarded, trials)
        @guarded = guarded
        @trials = trials
      end

      def of(batches, pushes)
        (batches.keys | pushes.keys).select { @guarded.include?(it) }.sort.map do |name|
          Guard.new(branch(PerPushBranch, name, pushes), branch(Branch, name, batches))
        end
      end

      private

      def branch(kind, name, runs) = runs[name]&.then { kind.new(name, it, @trials) }
    end
  end
end
