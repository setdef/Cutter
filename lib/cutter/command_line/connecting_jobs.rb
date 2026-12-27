# frozen_string_literal: true

require_relative "connected_job"
require_relative "refusal"
require_relative "workflow_calls"
require_relative "workflow_file"

module Cutter
  module CommandLine
    class ConnectingJobs
      class Missing < Refusal; end

      # A value that GitHub works out only in a run.
      EXPRESSION = "${{"

      def self.dug(job, keys)
        # A workflow is the project's, so any value may be there.
        keys.reduce(job) { |found, key| found[key] if found.is_a?(Hash) }
      end

      def initialize(root, sought)
        @root = root
        @sought = sought
      end

      def to_a = WorkflowCalls.names(@root).flat_map { called(it) }

      def sole
        found = to_a.uniq(&:to_a)
        raise Missing, none if found.empty?
        raise ConnectedJob.differing(found, @sought) if found.size > 1

        found.fetch(0)
      end

      private

      def called(name)
        jobs = WorkflowFile.new(@root, name, "connect").jobs.values.grep(Hash)
        jobs.select { @sought.in?(it) }
            .map { ConnectedJob.new(name, environment(name, it), it) }
      end

      def environment(name, job)
        stated = @sought.environment_keys.filter_map { ConnectingJobs.dug(job, it) }.first.to_s
        return stated unless stated.include?(EXPRESSION)

        raise Refusal, "the environment that #{name} gives Cutter's #{@sought} is an expression, which GitHub works " \
                       "out only in a run; write its name there"
      end

      def none
        "no workflow in #{WorkflowCalls::FOLDER} calls Cutter's #{@sought}; add the job that does, and run this again"
      end
    end
  end
end
