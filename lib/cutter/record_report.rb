# frozen_string_literal: true

require_relative "record_again"
require_relative "record_start"
require_relative "release_concerns"
require_relative "stable_move"
require_relative "stable_report"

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
      StableMove.new(stable, github, StableReport.new(@step, @tally, stable.name)).run
    end

    def stopped(recording, problem) = recording.later? ? stop(problem) : left(problem)

    def finish(recording, github, per_push)
      branch = recording.branch
      return unchanged(branch) unless recording.pushed?

      pushed(recording, github)
      started(per_push.start(branch))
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

    def pushed(recording, github)
      recording.doubt.each { @step.note("#{it}.", it) }
      RecordStart.new(recording, @tag, @workflow).write(@step, github)
    end

    def started(starts)
      starts.each do |start|
        start.tell(@step)
        @tally.take(start)
      end
      0
    end

    def done(summary)
      @step.summarize(summary)
      0
    end
  end
end
