# frozen_string_literal: true

require_relative "guarded"
require_relative "../issues"
require_relative "workflows"
require_relative "idle"
require_relative "live"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Inputs
      DAY = 86_400
      MOST_DAYS = 400
      # A number short enough that Float reads it as a finite one. Float warns
      # when a longer one overflows or underflows, as 1e999 does.
      READABLE = /\A\s*[+-]?(?:\d{1,20}(?:\.\d{0,20})?|\.\d{1,20})(?:e[+-]?\d{1,2})?\s*\z/i

      def initialize(env, now)
        @env = env
        @now = now
      end

      def problem
        return if days&.then { it.positive? && it <= MOST_DAYS }

        "the days input is #{@env.fetch('CUTTER_DAYS')}, and it has to be a number above 0 and at most #{MOST_DAYS}"
      end

      def revert? = @env.fetch("CUTTER_REVERT") == "true"

      def workflows
        per_push = @env.fetch("CUTTER_PER_PUSH_WORKFLOW")
        Workflows.new(@env.fetch("CUTTER_CI_WORKFLOW"), (per_push unless per_push.empty?))
      end

      def hands(github, app) = revert? ? Live.new(github, workflows, app) : Idle.new

      def desk(tracker, step)
        # With `revert: false`, a run changes nothing, and files no issue.
        revert? ? Issues.desk(@env, tracker, step) : Issues::NOBODY
      end

      def branches(github) = workflows.guards(github, since, guarded)

      def since = @now - (days.to_f * DAY)

      def guarded = Guarded.new(@env.fetch("CUTTER_BRANCHES"))

      def quiet
        "No CI run of #{Verbatim.new(workflows.to_s)} on a branch the build cop guards, #{shown('CUTTER_BRANCHES')}, " \
          "began in the last #{shown('CUTTER_DAYS')} days."
      end

      private

      def shown(input) = Verbatim.new(@env.fetch(input))

      def days
        text = @env.fetch("CUTTER_DAYS")
        Float(text, exception: false) if READABLE.match?(text)
      end
    end
  end
end
