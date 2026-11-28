# frozen_string_literal: true

require_relative "../series"

module Cutter
  module BuildCop
    class RedJobs
      def initialize(jobs)
        @jobs = jobs
      end

      def runnerless? = @jobs.any? && @jobs.all?(&:runnerless?)

      def lines = @jobs.map { "- #{it}\n" }.join

      def to_s = Series.new(@jobs.map(&:to_s)).to_s
    end
  end
end
