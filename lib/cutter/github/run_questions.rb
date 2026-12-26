# frozen_string_literal: true

require_relative "../job"
require_relative "run_jobs"
require_relative "seen_runs"

module Cutter
  module GitHub
    module RunQuestions
      def jobs = run_jobs(@run_id)

      def run_jobs(run) = RunJobs.new(connection, repository, run).all.map { JobAnswer.new(it).job }

      def runs_of(workflow, commit) = SeenRuns.new(connection, repository, workflow).of(commit)
    end
  end
end
