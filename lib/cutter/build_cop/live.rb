# frozen_string_literal: true

require "English"
require_relative "later"
require_relative "refused"
require_relative "starts"
require_relative "../github/error"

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

      def rerun_job(job)
        @github.rerun_job(job.id)
        nil
      end

      def bisect(trial)
        trial.start(@github, @starts, "the build cop's next run starts it there again")
      rescue GitHub::Rejected
        yield(GitHub::Error.caught) || raise
      end

      def try(trial)
        trial.attempt(@github)
      rescue GitHub::Rejected
        refused = Refused.app($ERROR_INFO)
        yield
        refused
      rescue GitHub::Error
        Later.new("#{$ERROR_INFO}; a later run of the build cop tries the commit before again")
      end

      def finish(trials)
        trials.each { it.finish(@github) }
        nil
      rescue GitHub::Error
        Later.new("#{$ERROR_INFO}; the build cop's next run stops the tries it no longer needs")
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
