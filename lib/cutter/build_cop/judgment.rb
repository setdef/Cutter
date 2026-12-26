# frozen_string_literal: true

require_relative "reruns"

module Cutter
  module BuildCop
    class Judgment
      def initialize(failure)
        @failure = failure
      end

      def decision
        # A flaky job passes when it runs again, so nothing else runs until the
        # failed jobs have failed twice.
        Reruns.new(@failure).decision || @failure.guarded.judge(@failure)
      end
    end
  end
end
