# frozen_string_literal: true

require "English"
require_relative "github/error"

module Cutter
  class RecordStart
    def initialize(recording, workflow)
      @recording = recording
      @workflow = workflow
    end

    def write(step, github)
      github.start_workflow(@workflow, branch)
      step.summarize("#{@recording.made}, and started #{@workflow} there.")
    rescue GitHub::Error
      # The record commit is on its branch, and the branch's next run of the
      # workflow tests it with the commits after it.
      message = "#{$ERROR_INFO}; #{untested}"
      step.note(message, message)
    end

    private

    def branch = @recording.branch

    def untested
      "#{@recording.stands}, and #{@workflow} did not start there; the next run of #{@workflow} on #{branch} tests " \
        "#{@recording.commit[0, 7]}"
    end
  end
end
