# frozen_string_literal: true

require_relative "earlier_runs"
require_relative "history"
require_relative "red_jobs"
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

      def red_jobs = @red_jobs ||= RedJobs.of(@run.jobs(@github).red)

      def only(jobs, since = red_jobs.since)
        # A copy keeps what GitHub and git already answered about the branch.
        dup.tap { it.red_jobs = red_jobs.only(jobs, since) }
      end

      def last_passes(pass) = EarlierRuns.new(@guarded, @run, @github).last_passes(red_jobs.failed, pass)

      def history = @history ||= History.new(@run, @github)

      def later = @later ||= @github.commits(@run.commit, branch)

      def workflow_files = WorkflowFiles.new(@github)

      def tried(trial)
        # A try from before the branch went red shows nothing of its failure.
        trial.since(@guarded.runs.red_since(@run)).tried(@github, red_jobs)
      end

      def clone = @clone ||= @clones.of(branch)

      def reverts = @reverts ||= Reverts.new(@clones, branch)

      def since(commit) = @github.commits(commit, @run.commit)

      def settle(run) = @guarded.settle(run, @github)

      def before(run) = Failure.new(@guarded, run, @github, @clones)

      protected

      # @dynamic red_jobs=
      attr_writer :red_jobs
    end
  end
end
