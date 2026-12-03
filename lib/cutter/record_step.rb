# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "issues/tally"
require_relative "record_again"
require_relative "record_inputs"
require_relative "record_report"
require_relative "stable_branch"

module Cutter
  class RecordStep
    TOKENLESS = "the record step got no GitHub token on standard input"

    def initialize(inputs, step, desk)
      @inputs = inputs
      @tally = Issues::Tally.new(desk)
      @report = RecordReport.new(tag: inputs.tag, workflow: inputs.workflow, step:, tally: @tally)
    end

    def run(github, checkouts, command)
      status = github.problem ? stop(TOKENLESS) : guarded { record(github, checkouts, command) }
      @tally.settle(status)
    end

    private

    def guarded
      yield
    rescue Unfetched
      # A later run fetches again.
      later($ERROR_INFO)
    rescue GitFailure
      failed($ERROR_INFO)
    end

    def record(github, checkouts, command)
      problem = @inputs.problem(github)
      problem ? @report.left(problem) : record_each(@inputs.recordings(github, checkouts, command), github)
    rescue GitHub::Error
      # Before the record commit, so running the job again can put it right.
      stop(RecordAgain.to($ERROR_INFO.to_s))
    end

    def record_each(recordings, github)
      first, *rest = recordings
      return moved(github) unless first

      # A record that stops stops the rest, since trunk's heading is what
      # tells a later run the release is recorded. A workflow that doesn't start
      # stops nothing: the record commit is on its branch already.
      problem = first.problem
      problem ? @report.stopped(first, problem) : [@report.finish(first, github), record_each(rest, github)].max.to_i
    end

    def moved(github)
      # The release is recorded on every branch, and the move comes after.
      @report.recorded(StableBranch.new(github, @inputs.tagged, @inputs.project), github)
    end

    def later(error) = stop(error.to_s)

    def failed(error) = @report.left(error.to_s)

    def stop(message) = @report.stop(message)
  end
end
