# frozen_string_literal: true

require_relative "decision"

module Cutter
  module BuildCop
    class Report < Decision
      def initialize(failure, why, commit: nil)
        super(failure)
        @why = why
        @reported = commit
      end

      def action = "report"

      def commit = @reported&.sha.to_s

      def summary = said("#{why} #{failure.shown_branch} stays red until a person fixes it.")

      def beside(step)
        # The branch stays red only while no other step of the run acts on
        # GitHub to put it right.
        step&.acts? && !step.stops? ? PutRight.new(failure, why, commit: @reported) : self
      end

      def acts? = false

      def stops? = true

      class PutRight < Report
        def summary = said(why)

        def stops? = false
      end

      private

      # @dynamic why, reported
      attr_reader :why, :reported
    end
  end
end
