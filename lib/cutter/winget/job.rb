# frozen_string_literal: true

require "time"
require_relative "../build_cop/watch"
require_relative "../github/started_runs"

module Cutter
  module WinGet
    class Job
      # A job of a called workflow has the calling job's name before its own.
      NAME = %r{(?:\A| / )winget\z}

      def self.find(jobs, run)
        json = jobs.find { NAME.match?(it.fetch("name")) && it["conclusion"] != "skipped" }
        new(json, run) if json
      end

      def initialize(json, run)
        @json = json
        @run = run
      end

      def id = @json.fetch("id")

      def due?(since, now) = !since?(since) && !watched?(now)

      private

      def watched?(now)
        # The build cop's watch takes a younger run that the run's token
        # started, and that goes on, for one of its own, and holds a runner
        # until it ends.
        GitHub::StartedRuns.by_token?(@run) && now - Time.iso8601(@run.fetch("created_at")) <= BuildCop::Watch::AGE
      end

      def since?(time)
        # A push may cancel a job that runs again, and then it did nothing.
        conclusion = @json["conclusion"].to_s
        return true if conclusion.empty?

        conclusion != "cancelled" && Time.iso8601(@json.fetch("started_at")) > time
      end
    end
  end
end
