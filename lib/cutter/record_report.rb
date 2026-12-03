# frozen_string_literal: true

require "English"
require_relative "github/error"

module Cutter
  class RecordReport
    def initialize(tag:, workflow:, step:)
      @tag = tag
      @workflow = workflow
      @step = step
    end

    def finish(recording, github) = recording.pushed? ? start(github, recording) : unchanged(recording.branch)

    def stop(message)
      # The release is published whatever the record does, and a later run
      # finishes it, so a failed run would only hand a person routine work,
      # where the warning says what is left.
      @step.warning(message)
      done(message)
    end

    private

    def unchanged(branch)
      done("The changelog on #{branch} already records #{@tag}, so Cutter made no commit and started no workflow " \
           "there.")
    end

    def start(github, recording)
      branch = recording.branch
      github.start_workflow(@workflow, branch)
      done("Recorded #{@tag} on #{branch} in #{recording.commit}, and started #{@workflow} there.")
    rescue GitHub::Error
      # The record commit is on its branch, and the branch's next run of the
      # workflow tests it with the commits after it.
      stop("#{$ERROR_INFO}; #{untested(recording)}")
    end

    def untested(recording)
      branch = recording.branch
      commit = recording.commit[0, 7]
      "#{@tag} is recorded on #{branch} in #{commit}, and #{@workflow} did not start there; the next run of " \
        "#{@workflow} on #{branch} tests #{commit}"
    end

    def done(summary)
      @step.summarize(summary)
      0
    end
  end
end
