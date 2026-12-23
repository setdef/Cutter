# frozen_string_literal: true

require_relative "days"
require_relative "file_settings"
require_relative "guarded"
require_relative "guards"
require_relative "../issues"
require_relative "../settings"
require_relative "../unusable_settings"
require_relative "workflows"
require_relative "idle"
require_relative "input_settings"
require_relative "live"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Inputs
      DAY = 86_400

      def initialize(env, now, settings = InputSettings.new(env))
        @env = env
        @now = now
        @settings = settings
      end

      def reading(github)
        settings = FileSettings.of(Settings.file(@env, github)) || InputSettings.read(@env)
        settings.is_a?(UnusableSettings) ? settings : Inputs.new(@env, @now, settings)
      end

      def revert? = @env.fetch("CUTTER_REVERT") == "true"

      def workflows
        per_push = @settings.per_push_workflow
        Workflows.new(@env.fetch("CUTTER_CI_WORKFLOW"), (per_push unless per_push.empty?))
      end

      def hands(github, app) = revert? ? Live.new(github, workflows, app) : Idle.new

      def desk(tracker, step)
        # With `revert: false`, a run changes nothing, and files no issue.
        revert? ? Issues.desk(@env, tracker, step) : Issues::NOBODY
      end

      def branches(github) = workflows.guards(github, since, Guards.new(guarded, @now))

      def since = @now - (@settings.days.to_f * DAY)

      def guarded = Guarded.new(@settings.branches)

      def quiet
        "No CI run of #{Verbatim.new(workflows.to_s)} on a branch the build cop guards, " \
          "#{Verbatim.new(@settings.branches)}, began in the last #{Verbatim.new(@settings.days_text)} days."
      end
    end
  end
end
