# frozen_string_literal: true

require_relative "run_jobs"

module Cutter
  module GitHub
    class AttemptJobs < RunJobs
      def initialize(connection, repository, run, attempt)
        @attempt = attempt
        super(connection, repository, run)
      end

      private

      def listing = "attempts/#{@attempt}/jobs?per_page=100"
    end
  end
end
