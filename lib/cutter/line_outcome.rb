# frozen_string_literal: true

module Cutter
  class LineOutcome
    def initialize(line, summary)
      @line = line
      @summary = summary
    end

    def concern = nil

    def key = "carry #{@line}"

    def write(step) = step.summarize(summary)

    private

    # @dynamic summary
    attr_reader :summary
  end

  class LineNotice < LineOutcome
    def write(step) = step.notice(summary)
  end

  class LineWarning < LineOutcome
    def initialize(line, summary, concern = nil)
      super(line, summary)
      @concern = concern
    end

    # @dynamic concern
    attr_reader :concern

    def write(step) = step.note(summary, summary)
  end
end
