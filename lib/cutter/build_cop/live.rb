# frozen_string_literal: true

module Cutter
  module BuildCop
    class Live
      def initialize(github, workflow)
        @github = github
        @workflow = workflow
      end

      def summary = "The build cop took each step below."

      def rerun(run)
        @github.rerun_failed_jobs(run.id)
        nil
      end

      def bisect(trial)
        branch = trial.branch
        @github.create_branch(branch, trial.commit) unless trial.branched?
        @github.start_workflow(@workflow, branch)
        nil
      end

      def delete(branches)
        branches.each { @github.delete_branch(it) }
        nil
      end

      def revert(clone)
        problem = clone.push
        return problem if problem

        # GitHub starts no workflow for a push made with the run's token.
        @github.start_workflow(@workflow, clone.branch)
        nil
      end
    end
  end
end
