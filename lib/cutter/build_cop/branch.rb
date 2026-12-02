# frozen_string_literal: true

require_relative "clear"
require_relative "failure"

module Cutter
  module BuildCop
    class Branch
      # @dynamic name, trials
      attr_reader :name, :trials

      def initialize(name, runs, trials)
        @name = name
        @runs = runs
        @trials = trials
      end

      def decision(github, clones)
        # A run GitHub canceled, as it does a waiting run that a newer push
        # replaced, neither passed nor failed, so its commits belong to the
        # next run that did.
        run = @runs.lazy.map { it.settled(github) }.find(&:counted?)
        return Clear.new(@name, quiet(run)) unless run&.failed?

        Failure.new(self, run, github, clones).decision
      end

      def pass_before(run) = @runs.drop_while { it.id != run.id }.find(&:passed?)

      private

      def quiet(run)
        return "no CI run on #{@name} passed or failed among the runs the build cop read." unless run

        "#{@name} is green: #{run} passed on #{run.commit[0, 7]}, so there is nothing to do."
      end
    end
  end
end
