# frozen_string_literal: true

require "time"
require_relative "build_cop/watch"
require_relative "github/started_runs"

module Cutter
  class ChannelJob
    def self.find(jobs, run, name)
      # A job of a called workflow has the calling job's name before its own.
      ran = jobs.reject { it["conclusion"] == "skipped" }
      json = ran.find { it.fetch("name").split(" / ").last == name }
      new(json, run) if json
    end

    def initialize(json, run)
      @json = json
      @run = run
    end

    def id = @json.fetch("id")

    def due?(since, now) = !since?(since) && !watched?(now)

    def passed?(step) = passed_steps.include?(step)

    private

    def passed_steps = @json.fetch("steps", []).select { it["conclusion"] == "success" }.map { it["name"] }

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
