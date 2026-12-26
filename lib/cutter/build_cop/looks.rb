# frozen_string_literal: true

require_relative "look"
require_relative "restart"

module Cutter
  module BuildCop
    class Looks
      def initialize(trial, run, fault)
        @trial = trial
        @run = run
        @fault = fault
      end

      def decision(failure)
        wait = failure.guarded.runner_wait
        return look(failure) if wait.due?(lasted, ended)

        yield wait.over?(lasted)
      end

      class Anew < Looks
        private

        def lasted
          # Each look is another run, and the first of them shows since when the
          # failure lasts.
          trial.tries
        end

        def ended = run.created

        def look(failure) = Restart.new(placed(failure), trial)
      end

      private

      # @dynamic trial, run
      attr_reader :trial, :run

      def lasted = @run

      def ended = @fault.ended

      def look(failure) = Look.new(placed(failure))

      def placed(failure) = failure.before(@run.placed(@trial.branch.place))
    end
  end
end
