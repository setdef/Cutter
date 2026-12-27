# frozen_string_literal: true

require "time"
require_relative "../build_cop/watch"

module Cutter
  module WinGet
    class Job
      # A job of a called workflow has the calling job's name before its own.
      NAME = %r{(?:\A| / )winget\z}

      def self.find(jobs, run)
        json = jobs.find { NAME.match?(it.fetch("name")) && it["conclusion"] != "skipped" }
        new(json, run.fetch("created_at")) if json
      end

      def initialize(json, created)
        @json = json
        @created = Time.iso8601(created)
      end

      def id = @json.fetch("id")

      def due?(since, now)
        # The build cop's watch takes a younger run that goes on for one of its
        # own, and holds a runner until it ends.
        !since?(since) && now - @created > BuildCop::Watch::AGE
      end

      private

      def since?(time)
        # A push may cancel a job that runs again, and then it did nothing.
        conclusion = @json["conclusion"].to_s
        return true if conclusion.empty?

        conclusion != "cancelled" && Time.iso8601(@json.fetch("started_at")) > time
      end
    end
  end
end
