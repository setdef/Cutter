# frozen_string_literal: true

require_relative "branch"
require_relative "guarded"
require_relative "idle"
require_relative "live"

module Cutter
  module BuildCop
    class Inputs
      DAY = 86_400
      MOST_DAYS = 400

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
        runs.filter_map { |name, each| Branch.new(name, each) if guarded.include?(name) }.sort_by(&:name)
      end

      def quiet
        "No CI run of #{workflow} on a branch the build cop guards, #{@env.fetch('CUTTER_BRANCHES')}, began in the " \
          "last #{@env.fetch('CUTTER_DAYS')} days."
      end

      private

      def days = Float(@env.fetch("CUTTER_DAYS"), exception: false)
    end
  end
end
