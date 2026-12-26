# frozen_string_literal: true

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
          jobs = seen_in(run)
          yield [run, jobs] if jobs.any?
          @unseen.names.empty?
        end
      end

      private

      def seen_in(run)
        passed = Passes.new(run.jobs(@github).passed).among(@unseen)
        @unseen = @unseen.beyond(passed.names)
        passed
      end
    end
  end
end
