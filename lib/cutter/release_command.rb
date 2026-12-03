# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "issues"
require_relative "packages"
require_relative "preview_inputs"
require_relative "release_inputs"
require_relative "step"
require_relative "tag_run"
require_relative "trigger"

module Cutter
  class ReleaseCommand
    def initialize(env, out, err, tracker)
      @env = env
      @err = err
      @step = Step.new(env, out)
      @desk = Issues.desk(env, tracker, @step)
    end

    def run(github)
      settle(Trigger.new(@env, packages), github)
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; run the release job again")
    end

    private

    def settle(trigger, github)
      reason = trigger.refusal
      return stop(reason) if reason

      notice = trigger.notice
      notice ? pass(notice) : proceed(github)
    end

    def proceed(github)
      @env.fetch("GITHUB_REF_TYPE") == "tag" ? release_for(github) : preview_for(github)
    end

    def preview_for(github)
      broken = github.problem
      return stop(broken) if broken

      PreviewInputs.new(@env, github, packages).report(@step, @err).settle(@desk)
    end

    def release_for(github)
      TagRun.new(@env, @step, @desk, @err).release(ReleaseInputs.of_tag(@env, github, packages), github)
    end

    def packages = Packages.from(@env)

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
