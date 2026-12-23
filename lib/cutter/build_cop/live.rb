# frozen_string_literal: true

require "English"
require_relative "declined"
require_relative "later"
require_relative "../github/error"

module Cutter
  module BuildCop
    class Live
      def initialize(github, workflows, app)
        @github = github
        @workflows = workflows
        @app = app
      end

      def summary = "The build cop took each step below."

      def rerun(run)
        @github.rerun_failed_jobs(run.id)
        nil
      end

      def bisect(trial)
        branch = trial.branch
        trial.create(@github) unless trial.branched?
        # A trial is of the CI workflow, the first, whose failed jobs it
        # judges the commit by.
        started([@workflows.batched], branch, "the build cop's next run starts it there again")
      end

      def delete(branches)
        branches.each { @github.delete_branch(it) }
        nil
      end

      def revert(clone)
        problem = clone.push
        return problem if problem

        # GitHub starts no workflow for a push made with the run's token, and
        # the next push's run of the per-push workflow needs its parent's.
        branch = clone.branch
        started(@workflows.all, branch, "the revert is on #{branch}, and the next CI run there tests it")
      end

      def revert_with_app(clone)
        # GitHub starts the workflows that run on a push for a push made with
        # an App's token, and sends `workflow_run` when they end.
        clone.push_with(@app)
      end

      def start_ci(branch) = start_missing(@workflows.batched, branch)

      def start_per_push(branch) = start_missing(@workflows.per_push, branch)

      private

      def start_missing(workflow, branch)
        started([workflow].compact, branch, "the build cop's next run starts it there")
      end

      def started(workflows, branch, later)
        # What a refusal leaves: the branch is there, and a run of CI on it is
        # all that is missing. A later run starts it, unless GitHub refuses
        # the caller's setup in every run, as it does a workflow with no
        # `workflow_dispatch` trigger.
        declined = workflows.filter_map { decline(it, branch) }
        Declined.problem(declined, later) unless declined.empty?
      end

      def decline(workflow, branch)
        @github.start_workflow(workflow, branch)
        nil
      rescue GitHub::Error
        Declined.new(workflow, branch, $ERROR_INFO.to_s, rejected: $ERROR_INFO.is_a?(GitHub::Rejected))
      end
    end
  end
end
