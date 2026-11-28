# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_inputs"
require_relative "step"
require_relative "tag"

module Cutter
  class ReleaseCommand
    def initialize(env, out)
      @env = env
      @step = Step.new(env, out)
    end

    def run(github)
      return skip unless @env.fetch("GITHUB_REF_TYPE") == "tag"

      release_for(github)
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; run the release job again")
    end

    private

    def release_for(github)
      candidate = ReleaseInputs.new(@env, github).release
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      problem ? stop(problem) : publish(candidate, github)
    end

    def tag = Tag.new(@env.fetch("GITHUB_REF_NAME"))

    def publish(candidate, github)
      candidate.publish(github)
      commit = @env.fetch("GITHUB_SHA")
      @step.output(commit:, version: tag.version, tag:, published: true)
      @step.summarize("Published the release #{tag} of #{commit}.")
      0
    end

    def skip
      @step.output(published: false)
      0
    end

    def stop(message)
      @step.error(message)
      @step.output(published: false)
      @step.summarize(message)
      1
    end
  end
end
