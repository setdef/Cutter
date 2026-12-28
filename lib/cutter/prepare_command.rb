# frozen_string_literal: true

require_relative "branch_failure"
require_relative "hold"
require_relative "issues"
require_relative "late_desk"
require_relative "logged_step"
require_relative "prepare_job"
require_relative "run_commit"
require_relative "settings"
require_relative "step_env"
require_relative "trigger"
require_relative "unusable_settings"

module Cutter
  class PrepareCommand
    TOKENLESS = "prepare got no GitHub token on standard input, so this run releases nothing"

    def initialize(env, out, tracker, date)
      @env = env
      @step = LoggedStep.new(@env, out)
      @desk = Issues.ci_desk(@env, tracker, @step)
      @date = date
    end

    def run(github, checkouts, commands)
      Trigger.new(@env).admit(passed: method(:pass), stopped: method(:stop)) do
        github.problem ? settle(Hold.warning(TOKENLESS)) : read(github, checkouts, commands)
      end
    rescue GitHub::Error, GitFailure
      settle(BranchFailure.from(@env).caught)
    end

    private

    def read(github, checkouts, commands)
      settings = Settings.read(@env, github)
      return stop(settings.problem) if settings.is_a?(UnusableSettings)

      settle(PrepareJob.new(StepEnv.new(@env, settings), github, @date).result(checkouts, commands) { told(it) })
    end

    def told(late)
      late.tell(@step)
      @desk = LateDesk.new(@desk, late)
    end

    def settle(result)
      @step.output(kept: true) if result.keep(@env.fetch("CUTTER_PREPARED"))
      result.tell(@step) { as_it_is }
      result.settle(@desk)
    end

    def pass(message)
      @step.summarize(message)
      as_it_is
      0
    end

    def stop(message)
      @step.error(message)
      pass(message)
      1
    end

    def as_it_is = RunCommit.new(@env.fetch("GITHUB_SHA")).tell(@step)
  end
end
