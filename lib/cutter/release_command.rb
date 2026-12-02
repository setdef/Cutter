# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "packages"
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
      reason = Trigger.new(@env).refusal || @packages.problem
      return stop(reason) if reason

      @env.fetch("GITHUB_REF_TYPE") == "tag" ? release_for(github) : preview_for(github)
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; run the release job again")
    end

    private

    def preview_for(github)
      broken = github.problem
      return stop(broken) if broken

      inputs(github).preview.report(@step)
      0
    end

    def release_for(github)
      candidate = inputs(github).release
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      return stop(problem) if problem

      candidate.published? ? record(candidate) : publish(candidate, github)
    end

    def inputs(github) = ReleaseInputs.new(@env, github, @packages)

    def publish(candidate, github)
      candidate.publish(github, @err)
      @step.publish(**candidate.tagged.outputs)
      0
    end

    def record(candidate)
      @step.unrecorded(**candidate.tagged.outputs)
      0
    end

    def stop(message)
      @step.stop(message)
      1
    end
  end
end
