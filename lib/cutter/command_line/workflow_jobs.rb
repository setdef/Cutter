# frozen_string_literal: true

require_relative "workflow_job"

module Cutter
  module CommandLine
    class WorkflowJobs
      include Enumerable

      def initialize(jobs)
        @jobs = jobs.to_h { |id, given| [id, WorkflowJob.new(id, given)] }
      end

      def each(&) = @jobs.each_value(&)

      def of(kind) = find { it.kind == kind }

      def before(job, seen = [])
        # The ID of every job that has to end before this one starts.
        job.needs.reduce(seen) do |found, id|
          needed = @jobs[id]
          !needed || found.include?(id) ? found : before(needed, [*found, id])
        end
      end
    end
  end
end
