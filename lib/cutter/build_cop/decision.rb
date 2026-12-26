# frozen_string_literal: true

module Cutter
  module BuildCop
    class Decision
      def initialize(failure)
        @failure = failure
      end

      def commit = ""

      def run = failure.run.id.to_s

      def branch = failure.branch

      def acts? = true

      def stops? = false

      def pending? = false

      def beside(_step) = self

      def take(_hands) = nil

      private

      # @dynamic failure
      attr_reader :failure

      def said(step) = "**#{failure.shown_branch}**: #{failure.run} #{failure.red_jobs.outcome}. #{step}"
    end
  end
end
