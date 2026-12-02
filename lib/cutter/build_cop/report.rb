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

      def summary = said("#{@why} #{failure.shown_branch} stays red until a person fixes it.")

      def acts? = false

      def stops? = true
    end
  end
end
