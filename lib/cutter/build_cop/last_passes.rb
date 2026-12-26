# frozen_string_literal: true

require_relative "last_pass"
require_relative "listing"
require_relative "passes"

module Cutter
  module BuildCop
    class LastPasses
      include Enumerable

      # How many runs it looks at. Each costs a request in every run of the
      # build cop while the branch is red, and GitHub allows a repository's runs
      # 1,000 an hour, the caller's own among them.
      LOOKED = 50

      # @dynamic unseen
      attr_reader :unseen

      def initialize(runs, github, jobs)
        @runs = runs
        @github = github
        @unseen = jobs
      end

      def each
        # It ends at the run that shows the last of the jobs, since the next
        # may cost a request.
        @runs.take(LOOKED).find do |run|
          jobs = run.jobs(@github)
          [passed(jobs), lacking(jobs)].each { yield [run, it] if it.jobs.any? }
          @unseen.none?
        end
      end

      private

      def passed(jobs) = LastPass.new(seen(Passes.new(jobs.passed).among(@unseen)))

      def lacking(jobs)
        # A commit that came later added the jobs that weren't there.
        LastPass::None.new(seen(Listing.new(jobs).lacking(@unseen)))
      end

      def seen(jobs)
        @unseen = @unseen.beyond(jobs.names)
        jobs
      end
    end
  end
end
