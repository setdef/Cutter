# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "issues/tally"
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

    def run(github, checkouts, commands)
      status = github.problem ? stop(TOKENLESS) : guarded { record(github, checkouts, commands) }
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

    def record(github, checkouts, commands)
      release = @inputs.release(github)
      problem = release.problem(github)
      return @report.left(problem) if problem

      record_each(release.recordings(github, checkouts, commands), github, release.stable(github))
    rescue GitHub::Error
      @report.unrecorded(GitHub::Error.caught)
    end

    def record_each(recordings, github, stable)
      first, *rest = recordings
      return moved(github, stable) unless first

      # A record that stops stops the rest, since trunk's heading is what
      # tells a later run the release is recorded. A workflow that doesn't start
      # stops nothing: the record commit is on its branch already.
      problem = first.problem
      return @report.stopped(first, problem) if problem

      [@report.finish(first, github), record_each(rest, github, stable)].max.to_i
    end

    def moved(github, stable)
      # The release is recorded on every branch, and the move comes after.
      @report.recorded(stable, github)
    end

    def later(error) = stop(error.to_s)

    def failed(error) = @report.left(error.to_s)

    def stop(message) = @report.stop(message)
  end
end
