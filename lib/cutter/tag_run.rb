# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_concerns"
require_relative "release_inputs"
require_relative "settings"
require_relative "step_env"
require_relative "tag_stop"
require_relative "unusable_settings"

module Cutter
  class TagRun
    def initialize(env, step, desk, err)
      @env = env
      @step = step
      @desk = desk
      @err = err
    end

    def release(github)
      settings = Settings.read(@env, github)
      case settings
      when UnusableSettings then stop.refused(settings.problem)
      else settle(ReleaseInputs.of_tag(StepEnv.new(@env, settings), github), github)
      end
    rescue GitHub::Error
      stop.waiting($ERROR_INFO)
    end

    private

    def settle(candidate, github)
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      return stop.held(problem) if problem

      candidate.published? ? record(candidate) : publish(candidate, github)
    end

    def publish(candidate, github)
      candidate.publish(github, @err)
      @step.publish(**candidate.tagged.outputs)
      # A release went out, so a run for a branch needs no App for one.
      @desk.settle([], [ReleaseConcerns::APP], 0)
    end

    def record(candidate)
      # A run for a tag whose release a run for a branch published, or a
      # rerun of a run that finished its work, has nothing left to do, which
      # is no failure.
      publication = candidate.publication
      return finished(publication.done) if publication.finished?

      candidate.go_on(@step)
      0
    end

    def finished(done)
      @step.pass(done)
      @desk.settle([], [ReleaseConcerns.key(tag)], 0)
    end

    def stop = TagStop.new(tag, @step, @desk)

    def tag = @env.fetch("GITHUB_REF_NAME")
  end
end
