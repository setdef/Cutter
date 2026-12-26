# frozen_string_literal: true

require_relative "reruns"

module Cutter
  module BuildCop
    class Companions
      def initialize(judge, suspects)
        @judge = judge
        @suspects = suspects
      end

      def halving(span) = @judge.halving(child: child(span), before: parent(span.earlier))

      private

      def child(span)
        # When the middle passes, the commit after it is to blame if it fails
        # while the middle runs, so the build cop runs both at once.
        return unless span.last_step?

        run = @judge.tried(@suspects.fetch(span.failed).sha).run
        run unless run && Reruns.spent?(run)
      end

      def parent(span)
        # When the middle fails and no commit is left before it, it is to blame
        # if its parent passes beside it.
        @judge.idle(span.before(@suspects)) if span.narrow?
      end
    end
  end
end
