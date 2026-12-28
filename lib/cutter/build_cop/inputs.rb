# frozen_string_literal: true

require_relative "../file_settings"
require_relative "../issues"
require_relative "../named_trunk"
require_relative "../settings"
require_relative "../unusable_settings"
require_relative "guarded"
require_relative "guards"
require_relative "live"
require_relative "verbatim"
require_relative "workflows"

module Cutter
  module BuildCop
    class Inputs
      # How many days back the build cop reads runs.
      DAYS = 3
      DAY = 86_400

      def initialize(env, now, settings = FileSettings.new({}))
        @env = env
        @now = now
        @settings = settings
      end

      def reading(github)
        settings = Settings.file(@env, github)
        return settings if settings.is_a?(UnusableSettings)

        # A branch that was renamed still has its red runs, and a revert would
        # push it back into being.
        missing = NamedTrunk.new(github, settings.branches.trunk).missing("the build cop reverts nothing")
        missing ? UnusableSettings.new(missing) : Inputs.new(@env, @now, settings)
      end

      def workflows
        per_push = @settings.per_push_workflow
        Workflows.new(@env.fetch("CUTTER_WORKFLOW"), (per_push unless per_push.empty?))
      end

      def hands(github, app) = Live.new(github, workflows, app)

      def desk(tracker, step) = Issues.desk(@env, tracker, step)

      def branches(github) = workflows.guards(github, since, Guards.new(guarded, @now))

      def since = @now - (DAYS * DAY)

      def guarded = Guarded.new(Guarded.default(@settings.branches))

      def quiet
        "No run of #{Verbatim.new(workflows.to_s)} on #{Verbatim.new(guarded.to_s)} began in the last #{DAYS} days."
      end
    end
  end
end
