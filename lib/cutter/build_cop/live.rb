# frozen_string_literal: true

require_relative "starts"

module Cutter
  module BuildCop
    class Live
      def initialize(github, workflows, app)
        @github = github
        @workflows = workflows
        @app = app
        @starts = Starts.new(github)
      end

      def summary = "The build cop took each step below."

      def rerun(run)
        @github.rerun_failed_jobs(run.id)
        nil
      end

      def bisect(trial)
        trial.create(@github)
        trial.start(@starts, "the build cop's next run starts it there again")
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
        @starts.call(@workflows.all, branch, "the revert is on #{branch}, and the next CI run there tests it")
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
        @starts.call([workflow].compact, branch, "the build cop's next run starts it there")
      end
    end
  end
end
