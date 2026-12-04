# frozen_string_literal: true

require_relative "gone_line"
require_relative "retired_line"

module Cutter
  class JudgedLines
    # @dynamic living
    attr_reader :living

    def initialize(tagged, living)
      @tagged = tagged
      @living = living
    end

    def kinds_of(branch) = @living.find { |line, _| line.branch == branch }&.last

    def retired(line)
      # A branch is a line by its tag: one with no tag of its minor version
      # is none, and the reason of a retired line would be wrong for it.
      @tagged.branch?(line.branch) ? RetiredLine.new(line) : GoneLine.new(line)
    end

    def gone(tips, branches)
      # Every line the policy keeps living for neither kind, or that is no
      # line, has an issue to close, which no later run looks at again once
      # its branch is gone, so a line with no branch closes it in silence.
      lines = @tagged.map { it.line(tips, []) } + branches
      lines.uniq(&:branch).reject { living?(it) }.map { left(it, tips) }
    end

    private

    def living?(line) = @living.any? { |kept, _| kept.branch == line.branch }

    def left(line, tips) = tips.key?(line.branch) ? retired(line) : GoneLine.new(line)
  end
end
