# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_concerns"
require_relative "release_inputs"

module Cutter
  class TagRun
    def initialize(env, step, desk, err)
      @env = env
      @step = step
      @desk = desk
      @err = err
    end

    def release(github, packages)
      settle(ReleaseInputs.of_tag(@env, github, packages), github)
    rescue GitHub::Error
      waiting($ERROR_INFO)
    end

    private

    def settle(candidate, github)
      problem = candidate.problem(github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      return held(problem) if problem

      candidate.published? ? record(candidate) : publish(candidate, github)
    end

    def held(problem)
      @step.stop(problem)
      @desk.settle([ReleaseConcerns.release(tag, problem)], [], 1)
    end

    def waiting(error)
      # No later run finishes the release of a tag that a run for it left, so
      # a person hears of it whatever GitHub's error was.
      message = "#{error}; run the release job again"
      @step.stop(message)
      @desk.settle([ReleaseConcerns.waiting(tag, message)], [], 1)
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

    def tag = @env.fetch("GITHUB_REF_NAME")
  end
end
