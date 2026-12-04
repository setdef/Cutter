# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "record_again"
require_relative "release_concerns"
require_relative "stable_move"

module Cutter
  class RecordReport
    def initialize(tag:, workflow:, step:, tally:)
      @tag = tag
      @workflow = workflow
      @step = step
      @tally = tally
    end

    def left(message)
      # No later run does this work by itself, so a person hears of it.
      @tally.left(ReleaseConcerns.release(@tag, message))
      stop(message)
    end

    def unrecorded(error)
      # GitHub failed before the record commit. A 4xx that asking again
      # doesn't change is the answer a later run gets too, which no run puts
      # right by itself; any other failure a later run may not meet again.
      message = error.to_s
      error.repeats? ? left(message) : stop(RecordAgain.to(message))
    end

    def recorded(stable, github)
      @tally.gone(ReleaseConcerns.key(@tag))
      StableMove.new(stable, github, @step, @tally).run
    end

    def stopped(recording, problem) = recording.later? ? stop(problem) : left(problem)

    def finish(recording, github)
      return unchanged(recording.branch) unless recording.pushed?

      recording.doubt.each { @step.note("#{it}.", it) }
      start(github, recording)
    end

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
