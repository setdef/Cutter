# frozen_string_literal: true

require_relative "red_jobs"
require_relative "reruns"
require_relative "reverts"
require_relative "verbatim"
require_relative "workflow_files"

module Cutter
  module BuildCop
    class Failure
      # @dynamic run, guarded
      attr_reader :run, :guarded

      def initialize(guarded, run, github, clones)
        @guarded = guarded
        @run = run
        @github = github
        @clones = clones
      end

      def branch = @guarded.name

      def shown_branch = Verbatim.new(branch).to_s

      def decision
        step = Reruns.new(self).decision
        return @guarded.judge(self) unless step

        # A rerun of jobs that failed starts beside a try of the commit before.
        step.acts? && red_jobs.failed.any? ? @guarded.paired(self, step) : step
      end

      def runner_wait = @guarded.runner_wait

      def red_jobs = @red_jobs ||= RedJobs.of(@run.jobs(@github).red)

      def later = @later ||= @github.commits(@run.commit, branch)

      def workflow_files = WorkflowFiles.new(@github)

      def tried(trial)
        # A try from before the branch went red shows nothing of its failure.
        trial.since(@guarded.runs.red_since(@run)).tried(@github, red_jobs)
      end

      def clone = @clone ||= @clones.of(branch)

      def reverts = @reverts ||= Reverts.new(@clones, branch)

      def since(commit) = @github.commits(commit, @run.commit)

      def several(suspects) = @guarded.several(self, suspects)

      def settle(run) = @guarded.settle(run, @github)

      def before(run) = Failure.new(@guarded, run, @github, @clones)
    end
  end
end
