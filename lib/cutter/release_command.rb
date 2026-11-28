# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_inputs"
require_relative "step"
require_relative "tag"

module Cutter
  class ReleaseCommand
    # The events whose runs Cutter looks at.
    EVENTS = %w[push workflow_dispatch].freeze

    def initialize(env, out, err)
      @env = env
      @err = err
      @step = Step.new(env, out)
    end

    def run(github)
      reason = refusal
      return stop(reason) if reason

      @env.fetch("GITHUB_REF_TYPE") == "tag" ? release_for(github) : preview_for(github)
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; run the release job again")
    end

    private

    def refusal
      event = @env.fetch("GITHUB_EVENT_NAME")
      return "this workflow runs for a branch or a tag, not for #{event}" unless EVENTS.include?(event)

      branch = @env.fetch("GITHUB_REF_NAME")
      return if @env.fetch("GITHUB_REF_TYPE") == "tag" || branch == "trunk"

      "this workflow runs for trunk or a tag, not for the branch #{branch}"
    end

    def preview_for(github)
      broken = github.problem
      return stop(broken) if broken

      ReleaseInputs.new(@env, github).preview.report(@step)
      0
    end

    def release_for(github)
      candidate = ReleaseInputs.new(@env, github).release
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      problem ? stop(problem) : publish(candidate, github)
    end

    def tag = Tag.new(@env.fetch("GITHUB_REF_NAME"))

    def publish(candidate, github)
      candidate.publish(github, @err)
      @step.publish(commit: @env.fetch("GITHUB_SHA"), version: tag.version, tag:)
      0
    end

    def stop(message)
      @step.stop(message)
      1
    end
  end
end
