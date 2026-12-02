# frozen_string_literal: true

require_relative "../series"

module Cutter
  module BuildCop
    class RedJobs
      def initialize(jobs)
        @jobs = jobs
      end

      def runnerless? = @jobs.any? && @jobs.all?(&:runnerless?)

      def lines = @jobs.map { "- #{it.on_a_line}\n" }.join

      def to_s = Series.new(@jobs.map(&:in_markdown)).to_s
    end
  end
end
