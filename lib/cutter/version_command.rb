# frozen_string_literal: true

require_relative "input_settings"
require_relative "step"
require_relative "step_env"
require_relative "trigger"
require_relative "version_names"
require_relative "version_record"

module Cutter
  class VersionCommand
    def initialize(env, out)
      @env = StepEnv.new(env, InputSettings.new(env))
      @step = Step.new(env, out)
    end

    def run(github)
      trigger = Trigger.new(@env, @env.settings.packages)
      reason = trigger.refusal
      return stop(reason) if reason

      VersionRecord.from(@env).write(VersionNames.new(@env, @step).tags(trigger.notice, github))
      0
    end

    private

    def stop(message)
      @step.error(message)
      @step.summarize(message)
      1
    end
  end
end
