# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "record_again"
require_relative "record_inputs"

module Cutter
  class RecordStep
    def initialize(inputs, step)
      @inputs = inputs
      @step = step
    end

    def run(github, checkout, command)
      return stop("the record step got no GitHub token on standard input") if github.problem

      record(github, checkout, command)
    rescue GitFailure
      stop($ERROR_INFO.to_s)
    end

    private

    def record(github, checkout, command)
      recording = @inputs.recording(github, checkout, command)
      problem = recording.problem
      problem ? stop(problem) : finish(recording, github)
    rescue GitHub::Error
      # Before the record commit, so running the job again can put it right.
      stop(RecordAgain.to($ERROR_INFO.to_s))
    end

    def finish(recording, github) = recording.pushed? ? start(github, recording) : unchanged(recording.branch)

    def unchanged(branch)
      done("The changelog on #{branch} already records #{@inputs.tag}, so Cutter made no commit and started no " \
           "workflow there.")
    end

    def start(github, recording)
      branch = recording.branch
      workflow = @inputs.workflow
      github.start_workflow(workflow, branch)
      done("Recorded #{@inputs.tag} on #{branch} in #{recording.commit}, and started #{workflow} there.")
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; #{unstarted(recording)}")
    end

    def done(summary)
      @step.summarize(summary)
      0
    end

    def unstarted(recording)
      "#{@inputs.tag} is recorded on #{recording.branch} in #{recording.commit[0, 7]}, and #{@inputs.workflow} " \
        "did not start there"
    end

    def stop(message)
      @step.error(message)
      @step.summarize(message)
      1
    end
  end
end
