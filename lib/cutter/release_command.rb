# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "issues"
require_relative "issues/tally"
require_relative "logged_step"
require_relative "release_job"
require_relative "release_report"
require_relative "release_run"
require_relative "settings"
require_relative "step_env"
require_relative "trigger"
require_relative "unusable_settings"

module Cutter
  class ReleaseCommand
    def initialize(env, out, err, tracker)
      @env = env
      step = LoggedStep.new(env, out)
      @report = ReleaseReport.new(step, Issues::Tally.new(Issues.ci_desk(env, tracker, step)), err)
    end

    def run(github, checkouts)
      Trigger.new(@env).admit(passed: method(:idle), stopped: method(:stop)) { read(github, checkouts) }
    rescue ReleaseRun::Faulty
      fail_for("commit", $ERROR_INFO.to_s)
    rescue GitHub::Error, GitFailure
      fail_for("github", "#{$ERROR_INFO}; #{next_try}")
    end

    private

    def read(github, checkouts)
      problem = github.problem
      return fail_for("github", problem) if problem

      settings = Settings.read(@env, github)
      return stop(settings.problem) if settings.is_a?(UnusableSettings)

      ReleaseJob.new(StepEnv.new(@env, settings), github, @report).work(checkouts)
    end

    def next_try
      # The build cop follows the runs of branches alone.
      @env.fetch("GITHUB_REF_TYPE") == "tag" ? "run the release job again" : "the build cop runs this job again"
    end

    def idle(message)
      @report.nothing(message)
      0
    end

    def stop(message)
      @report.stopped(message)
      1
    end

    def fail_for(cause, message)
      @report.failed(cause, message)
      1
    end
  end
end
