# frozen_string_literal: true

module Cutter
  module BuildCop
    class Live
      def initialize(github, workflows)
        @github = github
        @workflows = workflows
      end

      def summary = "The build cop took each step below."

      def rerun(run)
        @github.rerun_failed_jobs(run.id)
        nil
      end

      def bisect(trial)
        branch = trial.branch
        @github.create_branch(branch, trial.commit) unless trial.branched?
        # A trial is of the CI workflow, the first, whose failed jobs it
        # judges the commit by.
        @github.start_workflow(@workflows.batched, branch)
        nil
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
        @workflows.all.each { @github.start_workflow(it, clone.branch) }
        nil
      end
    end
  end
end
