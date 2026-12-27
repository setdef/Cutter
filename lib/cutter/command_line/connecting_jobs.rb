# frozen_string_literal: true

require_relative "connected_job"
require_relative "refusal"
require_relative "workflow_calls"
require_relative "workflow_file"

module Cutter
  module CommandLine
    class ConnectingJobs
      # A value that GitHub works out only in a run.
      EXPRESSION = "${{"

      def initialize(root, workflow)
        @root = root
        @workflow = workflow
        # GitHub reads an owner's and a repository's name in any case.
        @uses = %r{\A(?i:setdef/cutter)/\.github/workflows/#{Regexp.escape(workflow)}@\S+\z}
      end

      def sole
        found = WorkflowCalls.names(@root).flat_map { called(it) }.uniq(&:to_a)
        raise Refusal, none if found.empty?
        raise ConnectedJob.differing(found, @workflow) if found.size > 1

        found.fetch(0)
      end

      private

      def called(name)
        jobs = WorkflowFile.new(@root, name, "connect").jobs.values.grep(Hash)
        jobs.select { @uses.match?(it["uses"].to_s) }.map { ConnectedJob.new(name, environment(name, it["with"])) }
      end

      def environment(name, given)
        stated = given.is_a?(Hash) ? given["environment"].to_s : ""
        return stated unless stated.include?(EXPRESSION)

        raise Refusal, "the environment that #{name} gives #{@workflow} is an expression, which GitHub works out " \
                       "only in a run; write its name there"
      end

      def none
        "no workflow in #{WorkflowCalls::FOLDER} calls Cutter's #{@workflow}; add the job that does, and run this again"
      end
    end
  end
end
