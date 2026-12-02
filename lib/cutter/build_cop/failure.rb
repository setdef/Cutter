# frozen_string_literal: true

require_relative "batch"
require_relative "red_jobs"
require_relative "report"
require_relative "reruns"
require_relative "runnerless"

module Cutter
  module BuildCop
    class Failure
      # Matches the path of a workflow file, which GitHub refuses a push made
      # with the run's token to change.
      WORKFLOWS = %r{\A\.github/workflows/}

      # @dynamic run
      attr_reader :run

      def initialize(branch, run, github, clones)
        @branch = branch
        @run = run
        @github = github
        @clones = clones
      end

      def branch = @branch.name

      def decision = Reruns.new(self).decision || judged

      def red_jobs = @red_jobs ||= RedJobs.new(@run.red_jobs(@github))

      def later = @later ||= @github.commits(@run.commit, branch)

      def workflow_file(commit) = @github.changed_files(commit.sha).find { WORKFLOWS.match?(it) }

      def trials = @branch.trials

      def failing(trial) = trial.failing(@github, red_jobs)

      def clone = @clones.of(branch)

      private

      def judged = Runnerless.new(self).decision || batch

      def batch
        pass = @branch.pass_before(@run)
        return Report.new(self, unbased) unless pass

        Batch.new(self, @github.commits(pass.commit, @run.commit), pass).decision
      end

      def unbased
        "No earlier CI run on #{branch} passed among the runs the build cop read, so it can't tell which commits " \
          "this run tested."
      end
    end
  end
end
