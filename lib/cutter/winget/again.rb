# frozen_string_literal: true

require_relative "held"
require_relative "waiting"

module Cutter
  module WinGet
    class Again < Waiting
      def initialize(tag, why, since)
        super()
        @tag = tag
        @why = why
        @since = since
      end

      def carried_out(jobs)
        job = jobs.of(@tag, "winget")
        return Held.new(@tag, ["#{@why}, and GitHub has no run of #{@tag} any more that has a winget job"]) unless job

        # One run of the job for each thing that Microsoft says, so that a job
        # that can't settle it doesn't run forever.
        job.due?(@since, jobs.now) && !jobs.going? ? again(jobs, job) : self
      end

      private

      def again(jobs, job)
        jobs.rerun(job)
        Waiting.new(["#{@why}, so Cutter ran the winget job of #{@tag} again"])
      end
    end
  end
end
