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
      @step.error(message)
      @step.summarize(message)
      1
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
      stop("#{$ERROR_INFO}; #{unstarted(recording)}")
    end

    def unstarted(recording)
      "#{@tag} is recorded on #{recording.branch} in #{recording.commit[0, 7]}, and #{@workflow} did not start there"
    end

    def done(summary)
      @step.summarize(summary)
      0
    end
  end
end
