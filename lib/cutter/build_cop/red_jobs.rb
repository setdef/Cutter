# frozen_string_literal: true

require_relative "../series"

module Cutter
  module BuildCop
    class RedJobs
      def initialize(jobs)
        @jobs = jobs
      end

      def runnerless? = @jobs.any? && @jobs.all?(&:runnerless?)

      def ran = @jobs.reject(&:runnerless?).map(&:to_s)

      def shares?(other) = ran.intersect?(other.ran)

      def stranded(names) = RedJobs.new(@jobs.select { it.runnerless? && names.include?(it.to_s) })

      def none? = @jobs.empty?

      def lines = @jobs.map { "- #{it.on_a_line}\n" }.join

      def to_s = Series.new(@jobs.map(&:in_markdown)).to_s
    end
  end
end
