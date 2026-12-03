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
      candidate = ReleaseInputs.of_tag(@env, github, @packages)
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
      # A run for a tag whose release a run for a branch published, or a
      # rerun of a run that finished its work, has nothing left to do, which
      # is no failure.
      publication = candidate.publication
      return pass(publication.done) if publication.finished?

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
