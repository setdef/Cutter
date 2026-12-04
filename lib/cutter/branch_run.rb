# frozen_string_literal: true

require_relative "preview_inputs"
require_relative "settings"
require_relative "step_env"
require_relative "trigger"

module Cutter
  class BranchRun
    def initialize(env, step, desk, err)
      @env = env
      @step = step
      @desk = desk
      @err = err
    end

    def release(github)
      settings = Settings.read(@env, github)
      problem = settings.problem
      problem ? stop(problem) : preview(settings, github)
    end

    private

    def preview(settings, github)
      notice = Trigger.new(@env).notice(settings.packages)
      notice ? pass(notice) : PreviewInputs.new(StepEnv.new(@env, settings), github).report(@step, @err).settle(@desk)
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
