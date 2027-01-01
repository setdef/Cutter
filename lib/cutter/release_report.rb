# frozen_string_literal: true

require_relative "published_outputs"
require_relative "quiet_stable_report"
require_relative "release_concerns"
require_relative "stable_report"

module Cutter
  class ReleaseReport
    def initialize(step, tally, log)
      @step = step
      @tally = tally
      @log = log
    end

    # @dynamic log
    attr_reader :log

    def said(text) = @step.summarize(text)

    def started(starts) = starts.each { it.tell(@step) }

    def published(released)
      outputs = PublishedOutputs.new(released)
      outputs.said.each { said(it) }
      @step.output(**outputs.to_h)
    end

    def nothing(message)
      published([])
      said(message)
    end

    def failed(cause, message)
      @step.output(failure: cause)
      stopped(message)
    end

    def stopped(message)
      @step.error(message)
      nothing(message)
    end

    def held(hold)
      hold.tell(@step) { nil }
      @tally.take(hold)
    end

    def out(tag, branch) = [ReleaseConcerns.key(tag), ReleaseConcerns.unpassed_key(branch)].each { @tally.gone(it) }

    def left(tag, message)
      @step.note(message, message)
      @tally.left(ReleaseConcerns.release(tag, message))
    end

    def of_stable(name) = StableReport.new(@step, @tally, name)

    def of_lagging(name) = QuietStableReport.new(@step, @tally, name)

    def unlooked(name, error)
      message = "#{error}; a later run of the release job looks at #{name} again"
      @step.note(message, message)
    end

    def settle = @tally.settle(0)
  end
end
