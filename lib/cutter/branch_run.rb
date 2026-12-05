# frozen_string_literal: true

require_relative "deprecations"
require_relative "preview_inputs"
require_relative "settings"
require_relative "step_env"
require_relative "trigger"
require_relative "unusable_settings"

module Cutter
  class BranchRun
    def initialize(env, step, desk, err)
      @env = env
      @step = step
      @desk = desk
      @err = err
    end

    def release(github, checkouts)
      settings = Settings.read(@env, github)
      case settings
      when UnusableSettings then stop(settings.problem)
      else preview(settings, github, checkouts)
      end
    end

    private

    def preview(settings, github, checkouts)
      Deprecations.new(settings).announce(@step)
      notice = Trigger.new(@env).notice(settings.packages)
      return pass(notice) if notice

      PreviewInputs.new(StepEnv.new(@env, settings), github).report(@step, @err, checkouts).settle(@desk)
    end

    def pass(message)
      @step.pass(message)
      0
    end

    def stop(message)
      @step.stop(message)
      1
    end
  end
end
