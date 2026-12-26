# frozen_string_literal: true

module Cutter
  module BuildCop
    class Attempt
      # The conclusions of a run that GitHub shows as red. Any other, such as
      # canceled or skipped, is neither a pass nor a failure.
      FAILED = %w[failure timed_out].freeze

      # @dynamic number
      attr_reader :number

      def initialize(number, conclusion)
        @number = number
        @conclusion = conclusion
      end

      def passed? = @conclusion == "success"

      def failed? = FAILED.include?(@conclusion)

      def counted? = passed? || failed?

      def told?
        # GitHub ends a run `skipped` when it skipped each of its jobs, which
        # shows that none of them runs there.
        counted? || @conclusion == "skipped"
      end

      def again? = @number > 1

      def ended? = !@conclusion.to_s.empty?
    end
  end
end
