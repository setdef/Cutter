# frozen_string_literal: true

module Cutter
  module BuildCop
    class RunList
      def initialize(runs)
        @runs = runs
      end

      def newest = @runs.lazy.map { yield it }.find(&:counted?)

      def newest_red = @runs.find(&:red?)

      def red_since(run)
        # The branch went red with the first run that failed after its last pass.
        [run, *older(run).take_while { !it.passed? }.select(&:red?)].fetch(-1).created
      end

      def tested?(commit) = @runs.any? { it.commit == commit.sha }

      def pass_before(run) = older(run).find(&:passed?)

      def parent_of(run)
        # Each push has a run of its own, and a commit may have several.
        older(run).find { it.commit != run.commit }
      end

      private

      def older(run) = @runs.drop_while { it.id != run.id }.drop(1)
    end
  end
end
