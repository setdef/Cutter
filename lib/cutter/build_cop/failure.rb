# frozen_string_literal: true

require_relative "red_jobs"
require_relative "reruns"
require_relative "reverts"
require_relative "runnerless"
require_relative "verbatim"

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

      def shown_branch = Verbatim.new(branch).to_s

      def decision = Reruns.new(self).decision || judged

      def red_jobs = @red_jobs ||= RedJobs.new(@run.red_jobs(@github))

      def later = @later ||= @github.commits(@run.commit, branch)

      def workflow_file(commit) = @github.changed_files(commit.sha).find { WORKFLOWS.match?(it) }

      def tried(trial) = trial.tried(@github, red_jobs)

      def clone = @clone ||= @clones.of(branch)

      def reverts = @reverts ||= Reverts.new(self)

      def since(commit) = @github.commits(commit, @run.commit)

      def several(suspects) = @branch.several(self, suspects)

      def settle(run) = @branch.settle(run, @github)

      def before(run) = Failure.new(@branch, run, @github, @clones)

      private

      def judged = Runnerless.new(self).decision || @branch.judge(self)
    end
  end
end
