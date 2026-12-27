# frozen_string_literal: true

require_relative "../prose"
require_relative "refusal"

module Cutter
  module CommandLine
    class ConnectedJob
      def self.differing(jobs, sought)
        Refusal.new("#{jobs.size} jobs that differ in their workflow, environment, inputs, or secrets call Cutter's " \
                    "#{sought}, in #{Prose.list(jobs.map(&:place).uniq)}; keep one of them, and run this again")
      end

      def initialize(file, environment, job)
        @file = file
        @environment = environment
        @job = job
      end

      # @dynamic environment
      attr_reader :environment

      def excused? = @job.key?("continue-on-error")

      def given(section, key)
        # A workflow is the project's, so any value may be there.
        @job[section].then { it.is_a?(Hash) ? it[key].to_s : "" }
      end

      def workflow = File.basename(@file)

      def place = @file

      def to_a = [@file, @environment, @job["secrets"], @job["with"]]
    end
  end
end
