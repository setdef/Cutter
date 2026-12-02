# frozen_string_literal: true

require_relative "branch"
require_relative "guarded"
require_relative "idle"
require_relative "live"
require_relative "trials"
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

      def workflow = @env.fetch("CUTTER_CI_WORKFLOW")

      def revert? = @env.fetch("CUTTER_REVERT") == "true"

      def hands(github) = revert? ? Live.new(github, workflow) : Idle.new

      def branches(github)
        guarded = Guarded.new(@env.fetch("CUTTER_BRANCHES"))
        runs = github.runs(workflow, @now - (days.to_f * DAY))
        trials = Trials.new(runs, github)
        runs.filter_map { |name, each| Branch.new(name, each, trials) if guarded.include?(name) }.sort_by(&:name)
      end

      def quiet
        patterns = Verbatim.new(@env.fetch("CUTTER_BRANCHES"))
        "No CI run of #{Verbatim.new(workflow)} on a branch the build cop guards, #{patterns}, began in the " \
          "last #{@env.fetch('CUTTER_DAYS')} days."
      end

      private

      def days
        text = @env.fetch("CUTTER_DAYS")
        Float(text, exception: false) if READABLE.match?(text)
      end
    end
  end
end
