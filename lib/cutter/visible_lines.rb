# frozen_string_literal: true

require_relative "hidden_block"

module Cutter
  class VisibleLines
    include Enumerable

    COMMENT_OF_ONE_LINE = /\A\s*<!--.*-->/

    def initialize(lines)
      @lines = lines
    end

    def each
      # @type var block: HiddenBlock?
      block = nil
      @lines.each do |line|
        if block
          block = nil if block.closed_by?(line)
        elsif !COMMENT_OF_ONE_LINE.match?(line)
          block = HiddenBlock.opened_by(line)
          yield line unless block
        end
      end
    end
  end
end
