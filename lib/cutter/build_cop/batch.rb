# frozen_string_literal: true

require_relative "held_revert"
require_relative "report"
require_relative "sole"
require_relative "tested"
require_relative "suspects"
require_relative "tidied"

module Cutter
  module BuildCop
    class Batch
      def self.since(run, failure, how = "which passed")
        new(failure, Tested.new(run, failure.since(run.commit), how))
      end

      def initialize(failure, tested)
        @failure = failure
        @tested = tested
        @suspects = Suspects.new(failure, tested.commits)
      end

      def only(jobs) = Batch.new(@failure.only(jobs), @tested)

      def reverted? = @suspects.revert ? true : false

      def decision
        revert = @suspects.revert
        revert ? Tidied.of(HeldRevert.new(@failure, revert).decision, tried) : by_size(@suspects.to_a)
      end

      def beside(rerun) = @suspects.revert ? rerun : sole&.beside(rerun) || rerun

      private

      # @dynamic failure
      attr_reader :failure

      def tried = @failure.guarded.trials.left(@tested.shas)

      def by_size(suspects)
        suspects.empty? ? Report.new(@failure, @tested.unbroken) : sole&.decision || several(suspects)
      end

      def several(suspects) = @failure.guarded.several(@failure, suspects)

      def sole = @suspects.alone&.then { Sole.new(@failure, it, @tested.start) }
    end
  end
end
