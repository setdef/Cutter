# frozen_string_literal: true

module Cutter
  module BuildCop
    class Apart
      def initialize(before, jobs)
        @before = before
        @jobs = jobs
      end

      def spent? = before.spent?

      def step(finding) = finding.again(self)

      def again = before.again(@jobs)

      def to_s = "#{passed} only before the failure"

      private

      # @dynamic before
      attr_reader :before

      def passed = "#{before.short}, passed #{@jobs} in #{before.run}"
    end
  end
end
