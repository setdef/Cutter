# frozen_string_literal: true

module Cutter
  class HiddenBlock
    COMMENT_OF_ONE_LINE = /\A\s*<!--.*-->/
    COMMENT_OPEN = /\A\s*<!--/
    COMMENT_CLOSE = /-->/
    # A fence of three or more backticks, with none in its info string, or
    # of three or more tildes.
    FENCE_OPEN = /\A\s*(?<marks>`{3,}(?=[^`]*\z)|~{3,})/

    def self.opened_by(line)
      return if COMMENT_OF_ONE_LINE.match?(line)
      return new(COMMENT_CLOSE) if COMMENT_OPEN.match?(line)

      marks = FENCE_OPEN.match(line)&.[](:marks)
      new(/\A\s*#{Regexp.escape(marks.chr)}{#{marks.size},}\s*\z/) if marks
    end

    def initialize(closer)
      @closer = closer
    end

    def closed_by?(line) = @closer.match?(line)
  end
end
