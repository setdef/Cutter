# frozen_string_literal: true

require_relative "batch"
require_relative "red_jobs"
require_relative "report"
require_relative "rerun"
require_relative "runnerless"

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

      def decision = @run.rerun? ? judged : Rerun.new(self)

      def red_jobs = @red_jobs ||= RedJobs.new(@github.red_jobs(@run.id))

      def later = @later ||= @github.commits(@run.commit, branch)

      def changed_files(commit) = @github.changed_files(commit.sha)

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
