# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "record_again"
require_relative "record_inputs"
require_relative "record_report"
require_relative "stable_move"

module Cutter
  class RecordStep
    def initialize(inputs, step)
      @inputs = inputs
      @step = step
      @report = RecordReport.new(tag: inputs.tag, workflow: inputs.workflow, step:)
    end

    def run(github, checkouts, command)
      return stop("the record step got no GitHub token on standard input") if github.problem

      record(github, checkouts, command)
    rescue GitFailure
      stop($ERROR_INFO.to_s)
    end

    private

    def record(github, checkouts, command)
      problem = @inputs.problem(github)
      problem ? stop(problem) : record_each(@inputs.recordings(github, checkouts, command), github)
    rescue GitHub::Error
      # Before the record commit, so running the job again can put it right.
      stop(RecordAgain.to($ERROR_INFO.to_s))
    end

    def record_each(recordings, github)
      first, *rest = recordings
      # The move comes once the release is recorded on every branch.
      return StableMove.new(StableBranch.new(github, @inputs.tagged, @inputs.project), github, @step).run unless first

      # A record that stops stops the rest, since trunk's heading is what
      # tells a later run the release is recorded. A workflow that doesn't start
      # stops nothing: the record commit is on its branch already.
      problem = first.problem
      problem ? stop(problem) : [@report.finish(first, github), record_each(rest, github)].max.to_i
    end

    def stop(message) = @report.stop(message)
  end
end
