# frozen_string_literal: true

require_relative "rerun_limit"

module Cutter
  module BuildCop
    class Companions
      def initialize(judge, suspects)
        @judge = judge
        @suspects = suspects
      end

      def halving(span) = @judge.halving(child: child(span))

      private

      def child(span)
        # When the middle passes, the commit after it is to blame if it fails
        # again once the middle has started, so the build cop starts both at once.
        return unless span.last_step?

        RerunLimit.unspent([@judge.tried(@suspects.fetch(span.failed).sha).run]).first
      end
    end
  end
end
