# frozen_string_literal: true

require_relative "red_jobs"
require_relative "reruns"
require_relative "reverts"
require_relative "runnerless"
require_relative "verbatim"
require_relative "workflow_files"

module Cutter
  module BuildCop
    class Failure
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

      def workflow_files = WorkflowFiles.new(@github)

      def tried(trial) = trial.tried(@github, red_jobs)

      def clone = @clone ||= @clones.of(branch)

      def reverts = @reverts ||= Reverts.new(@clones, branch)

      def since(commit) = @github.commits(commit, @run.commit)

      def several(suspects) = @branch.several(self, suspects)

      def settle(run) = @branch.settle(run, @github)

      def before(run) = Failure.new(@branch, run, @github, @clones)

      private

      def judged = Runnerless.new(self).decision || @branch.judge(self)
    end
  end
end
