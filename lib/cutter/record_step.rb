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

      problem = recording_problem(github, checkout, command)
      problem ? stop(problem) : start(github, checkout.tip)
    rescue GitFailure
      stop($ERROR_INFO.to_s)
    end

    private

    def recording_problem(github, checkout, command)
      @inputs.recording(github, checkout, command).problem
    rescue GitHub::Error
      # Before the record commit, so running the job again can put it right.
      RecordAgain.to($ERROR_INFO.to_s)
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
