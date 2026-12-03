# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "packages"
require_relative "preview_inputs"
require_relative "release_inputs"
require_relative "step"
require_relative "trigger"

module Cutter
  class ReleaseCommand
    def initialize(env, out, err)
      @env = env
      @err = err
      @step = Step.new(env, out)
      @packages = Packages.from(env)
    end

    def run(github)
      settle(Trigger.new(@env, @packages), github)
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

      PreviewInputs.new(@env, github, @packages).report(@step, @err)
      0
    end

    def release_for(github)
      name = @env.fetch("GITHUB_REF_NAME")
      project = @packages.of_tag(name)
      candidate = ReleaseInputs.new(@env, github, project).release(project.tag(name))
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      return stop(problem) if problem

      candidate.published? ? record(candidate) : publish(candidate, github)
    end

    def publish(candidate, github)
      candidate.publish(github, @err)
      @step.publish(**candidate.tagged.outputs)
      0
    end

    def record(candidate)
      candidate.go_on(@step)
      0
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
