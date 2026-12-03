# frozen_string_literal: true

module Cutter
  class LineOutcome
    def initialize(line, summary, concern = nil)
      @line = line
      @summary = summary
      @concern = concern
    end

    # @dynamic concern
    attr_reader :concern

    def key = "carry #{@line}"

    def cleared = key

    def write(step) = step.summarize(summary)

    private

    # @dynamic summary
    attr_reader :summary
  end

  module Unsettled
    def cleared = nil
  end

  class LineUnsettled < LineOutcome
    include Unsettled
  end

  class LineNotice < LineOutcome
    def write(step) = step.notice(summary)
  end

  class UnsettledNotice < LineNotice
    include Unsettled
  end

  class LineWarning < LineOutcome
    include Unsettled

    def write(step) = step.note(summary, summary)
  end
end
