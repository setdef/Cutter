# frozen_string_literal: true

require_relative "report"
require_relative "runner_wait"

module Cutter
  module BuildCop
    class Outside < Report
      LOOKS = RunnerWait::LIMITS
      private_constant :LOOKS

      def initialize(failure, why, before, commit: nil)
        super(failure, why, commit:)
        @before = before
      end

      def summary = said("#{why} It runs the failed jobs at #{@before} again, less and less often, #{LOOKS}.")

      def over
        Report.new(failure, "#{why} It runs the failed jobs at #{@before} again only #{LOOKS}.", commit: reported)
      end
    end
  end
end
