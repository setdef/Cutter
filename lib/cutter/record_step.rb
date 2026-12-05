# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "issues/tally"
require_relative "record_again"
require_relative "record_inputs"
require_relative "record_report"
require_relative "release_recording"
require_relative "unusable_settings"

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
      return @report.left(release.problem) if release.is_a?(UnusableSettings)

      ReleaseRecording.new(release, @report, github).take(checkouts, commands)
    rescue GitHub::Error
      @report.unrecorded(GitHub::Error.caught)
    end

    def later(error) = stop(RecordAgain.to(error.to_s))

    def failed(error) = @report.left(error.to_s)

    def stop(message) = @report.stop(message)
  end
end
