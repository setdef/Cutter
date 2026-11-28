# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_inputs"
require_relative "step"
require_relative "tag"
require_relative "trigger"

module Cutter
  class ReleaseCommand
    def initialize(env, out, err)
      @env = env
      @err = err
      @step = Step.new(env, out)
    end

    def run(github)
      reason = Trigger.new(@env).refusal
      return stop(reason) if reason

      @env.fetch("GITHUB_REF_TYPE") == "tag" ? release_for(github) : preview_for(github)
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; run the release job again")
    end

    private

    def preview_for(github)
      broken = github.problem
      return stop(broken) if broken

      ReleaseInputs.new(@env, github).preview.report(@step)
      0
    end

    def release_for(github)
      candidate = ReleaseInputs.new(@env, github).release
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      return stop(problem) if problem

      candidate.published? ? record : publish(candidate, github)
    end

    def tag = Tag.new(@env.fetch("GITHUB_REF_NAME"))

    def publish(candidate, github)
      candidate.publish(github, @err)
      @step.publish(commit: @env.fetch("GITHUB_SHA"), version: tag.version, tag:)
      0
    end

    def record
      @step.unrecorded(commit: @env.fetch("GITHUB_SHA"), version: tag.version, tag:)
      0
    end

    def stop(message)
      @step.stop(message)
      1
    end
  end
end
