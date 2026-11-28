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
      problem ? stop(problem) : finish(recording, github, checkout.tip)
    rescue GitHub::Error
      # Before the record commit, so running the job again can put it right.
      stop(RecordAgain.to($ERROR_INFO.to_s))
    end

    def finish(recording, github, commit) = recording.pushed? ? start(github, commit) : unchanged

    def unchanged
      @step.summarize("Trunk already records #{@inputs.tag}, so Cutter made no commit and started no workflow.")
      0
    end

    def start(github, commit)
      workflow = @inputs.workflow
      github.start_workflow(workflow, RecordInputs::BRANCH)
      @step.summarize("Recorded #{@inputs.tag} on trunk in #{commit}, and started #{workflow} there.")
      0
    rescue GitHub::Error
      stop("#{$ERROR_INFO}; #{unstarted(commit)}")
    end

    def unstarted(commit)
      "#{@inputs.tag} is recorded on trunk in #{commit[0, 7]}, and #{@inputs.workflow} did not start there"
    end

    def stop(message)
      @step.error(message)
      @step.summarize(message)
      1
    end
  end
end
