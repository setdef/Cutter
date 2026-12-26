# frozen_string_literal: true

module Cutter
  module BuildCop
    class Apart
      def initialize(before, jobs)
        @before = before
        @jobs = jobs
      end

      def spent? = @before.spent?(@jobs)

      def again = @before.again(@jobs)

      def to_s = "#{@before.short}, passed #{@jobs} in #{@before.run}"
    end
  end
end
