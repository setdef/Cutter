# frozen_string_literal: true

module Cutter
  module CommandLine
    class JobLint
      def initialize(job, jobs, prepare)
        @job = job
        @jobs = jobs
        # The ID of the job that makes Cutter's commit.
        @prepare = prepare
      end

      def problems = [unwaited, *refless, unready].compact

      private

      def id = @job.id

      def unwaited
        last = @jobs.of("release")
        return if !last || @jobs.before(last).include?(id)

        [last.place, "the job #{last.id} doesn't wait for #{id}, so Cutter may find it still running and release " \
                     "nothing: add #{id} to its needs:"]
      end

      def refless
        @job.checkouts.select { it.ref.empty? }.map do |step|
          [step.place, "the job #{id} checks out the commit you push, not Cutter's: " \
                       "add ref: ${{ needs.#{@prepare}.outputs.commit }} under with:"]
        end
      end

      def unready
        # GitHub gives a job nothing of one that it doesn't wait for.
        return if @job.waits_for?(@prepare) || !@job.reads?(@prepare)

        [@job.place, "the job #{id} reads needs.#{@prepare}, which is empty without needs: #{@prepare}"]
      end
    end
  end
end
