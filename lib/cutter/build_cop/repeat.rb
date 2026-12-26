# frozen_string_literal: true

require_relative "rerun"
require_relative "../series"

module Cutter
  module BuildCop
    class Repeat < Rerun
      def initialize(failure, runs, why)
        super(failure)
        @runs = runs
        @why = why
      end

      def summary
        said("#{@why}, so the failure may have ended. The build cop runs the failed jobs again, to see whether they " \
             "still fail.")
      end

      def take(hands) = @runs.filter_map { hands.rerun(it) }.first

      private

      # @dynamic runs, why
      attr_reader :runs, :why
    end
  end
end
