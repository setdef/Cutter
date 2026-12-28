# frozen_string_literal: true

require_relative "deprecations"
require_relative "late_desk"
require_relative "late_report"
require_relative "missing_trunk"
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
      idle(settings, github) || settle(PreviewInputs.new(StepEnv.new(@env, settings), github), checkouts)
    end

    def idle(settings, github)
      # What ends a run that has nothing to preview.
      missing = MissingTrunk.new(@env, settings.branches.trunk).hold(github)
      return missing.close(@step, @desk) if missing

      Trigger.new(@env).notice(settings)&.then { pass(it) }
    end

    def settle(inputs, checkouts)
      # Whatever the report of late entries asks of GitHub fails before the run
      # releases anything.
      late = LateReport.of(inputs.previews)
      held = inputs.report(@step, @err, checkouts)
      late.tell(@step)
      held.settle(LateDesk.new(@desk, late))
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
