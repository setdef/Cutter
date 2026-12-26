# frozen_string_literal: true

require_relative "held_revert"
require_relative "report"
require_relative "sole"
require_relative "suspects"
require_relative "tidied"

module Cutter
  module BuildCop
    class Batch
      def self.since(pass, failure) = new(failure, failure.since(pass.commit), pass)

      def initialize(failure, commits, pass)
        @failure = failure
        @commits = commits
        @suspects = Suspects.new(failure, commits)
        @pass = pass
      end

      def decision
        revert = @suspects.revert
        revert ? Tidied.of(HeldRevert.new(@failure, revert).decision, tried) : by_size(@suspects.to_a)
      end

      def beside(rerun) = @suspects.revert ? rerun : sole&.beside(rerun) || rerun

      private

      def tried = @failure.guarded.trials.left([@pass.commit, *@commits.map(&:sha)])

      def by_size(suspects)
        suspects.empty? ? Report.new(@failure, none) : sole&.decision || @failure.several(suspects)
      end

      def none
        return "It tested no commit since #{@pass}, which passed." if @commits.empty?

        "The commits it tested since #{@pass}, which passed, undo one another."
      end

      def sole = @suspects.alone&.then { Sole.new(@failure, it, @pass.commit) }
    end
  end
end
